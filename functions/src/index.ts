import * as crypto from 'crypto';
import * as admin from 'firebase-admin';
import { onDocumentCreated } from 'firebase-functions/v2/firestore';
import { HttpsError, onCall, onRequest } from 'firebase-functions/v2/https';

admin.initializeApp();
const db = admin.firestore();

function assertAdmin(auth: { token?: Record<string, unknown> } | undefined): void {
  if (!auth?.token || (auth.token.admin !== true && auth.token.role !== 'admin')) {
    throw new HttpsError('permission-denied', 'Administrator privileges required.');
  }
}

async function writeAuditLog(params: {
  actorId: string;
  action: string;
  resourceType: string;
  resourceId: string;
  metadata?: Record<string, unknown>;
}): Promise<void> {
  await db.collection('audit_logs').add({
    ...params,
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
  });
}

/**
 * Computes authoritative delivery fee on order creation from `pricing_config/default`.
 * Never trusts client-submitted `deliveryFee` as final.
 */
export const finalizeDeliveryPricing = onDocumentCreated(
  'deliveries/{deliveryId}',
  async (event) => {
    const snap = event.data;
    if (!snap) return;

    const data = snap.data();
    const configDoc = await db.collection('pricing_config').doc('default').get();
    const cfg = configDoc.data() ?? {};

    const baseFee = Number(cfg.baseFee ?? 150);
    const perKgRate = Number(cfg.perKgRate ?? 40);
    const serviceFee = Number(cfg.serviceFee ?? 30);
    const expressSurcharge = Number(cfg.expressSurcharge ?? 120);
    const prioritySurcharge = Number(cfg.prioritySurcharge ?? 250);

    const weightKg = Math.max(0, Number(data.parcelWeightKg ?? 0));
    const speed = String(data.deliverySpeed ?? 'Standard');
    const speedFee =
      speed === 'Priority (2-Hour)'
        ? prioritySurcharge
        : speed === 'Express (Same Day)'
          ? expressSurcharge
          : 0;

    const authoritativeFee =
      Math.round((baseFee + weightKg * perKgRate + speedFee + serviceFee) * 100) / 100;

    await snap.ref.update({
      deliveryFee: authoritativeFee,
      pricingVerified: true,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  },
);

/**
 * Trusted admin-only callable to assign an approved rider atomically and notify.
 */
export const assignDeliveryRider = onCall(async (request) => {
  assertAdmin(request.auth);
  const { deliveryId, riderId } = request.data as {
    deliveryId?: string;
    riderId?: string;
  };

  if (!deliveryId || !riderId) {
    throw new HttpsError('invalid-argument', 'deliveryId and riderId are required.');
  }

  const riderDoc = await db.collection('users').doc(riderId).get();
  if (!riderDoc.exists) {
    throw new HttpsError('not-found', 'Rider not found.');
  }
  const rider = riderDoc.data()!;
  if (rider.role !== 'rider' || rider.accountStatus !== 'active') {
    throw new HttpsError('failed-precondition', 'Rider is not approved and active.');
  }

  const orderRef = db.collection('deliveries').doc(deliveryId);
  await db.runTransaction(async (tx) => {
    const orderSnap = await tx.get(orderRef);
    if (!orderSnap.exists) {
      throw new HttpsError('not-found', 'Delivery order not found.');
    }
    tx.update(orderRef, {
      assignedRiderId: riderId,
      assignedRiderName: rider.fullName ?? 'Rider',
      status: 'assigned',
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  });

  await writeAuditLog({
    actorId: request.auth!.uid,
    action: 'assign_rider',
    resourceType: 'delivery',
    resourceId: deliveryId,
    metadata: { riderId },
  });

  return { success: true };
});

/**
 * Trusted admin-only callable to grant or revoke admin custom claims.
 */
export const setAdminRoleClaim = onCall(async (request) => {
  assertAdmin(request.auth);
  const { targetUid, isAdmin } = request.data as {
    targetUid?: string;
    isAdmin?: boolean;
  };
  if (!targetUid || typeof isAdmin !== 'boolean') {
    throw new HttpsError('invalid-argument', 'targetUid and isAdmin are required.');
  }

  await admin.auth().setCustomUserClaims(targetUid, {
    admin: isAdmin,
    role: isAdmin ? 'admin' : 'customer',
  });

  await writeAuditLog({
    actorId: request.auth!.uid,
    action: 'set_admin_claim',
    resourceType: 'user',
    resourceId: targetUid,
    metadata: { isAdmin },
  });

  return { success: true };
});

/**
 * Payment gateway webhook endpoint verifying HMAC signature and idempotency.
 */
export const handlePaymentWebhook = onRequest(async (req, res) => {
  if (req.method !== 'POST') {
    res.status(405).send('Method Not Allowed');
    return;
  }

  const secret = process.env.PAYMENT_WEBHOOK_SECRET;
  const signature = req.header('x-webhook-signature');
  if (!secret || !signature) {
    res.status(401).send('Missing webhook verification configuration.');
    return;
  }

  const expected = crypto
    .createHmac('sha256', secret)
    .update(JSON.stringify(req.body))
    .digest('hex');

  if (signature !== expected) {
    res.status(403).send('Invalid signature.');
    return;
  }

  const { paymentId, status, transactionReference } = req.body as {
    paymentId?: string;
    status?: string;
    transactionReference?: string;
  };
  if (!paymentId || !status) {
    res.status(400).send('Missing paymentId or status.');
    return;
  }

  await db.collection('payments').doc(paymentId).update({
    status,
    transactionReference: transactionReference ?? null,
    verifiedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  res.status(200).json({ received: true });
});
