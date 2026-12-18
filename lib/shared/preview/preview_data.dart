import 'package:deliverzler/core/widgets/app_status_badge.dart';

/// Phase 3 UI-only preview models.
///
/// Separated from domain/data layers so production repositories in Phases 4–7
/// remain completely clean.
class PreviewOrder {
  const PreviewOrder({
    required this.id,
    required this.trackingCode,
    required this.customerName,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.parcelSummary,
    required this.weightKg,
    required this.deliveryOption,
    required this.estimatedPrice,
    required this.status,
    required this.createdAtLabel,
    this.riderName,
    this.etaLabel,
  });

  final String id;
  final String trackingCode;
  final String customerName;
  final String pickupAddress;
  final String destinationAddress;
  final String parcelSummary;
  final double weightKg;
  final String deliveryOption;
  final double estimatedPrice;
  final AppStatusType status;
  final String createdAtLabel;
  final String? riderName;
  final String? etaLabel;
}

class PreviewAddress {
  const PreviewAddress({
    required this.id,
    required this.label,
    required this.street,
    required this.city,
    required this.contactName,
    required this.contactPhone,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String street;
  final String city;
  final String contactName;
  final String contactPhone;
  final bool isDefault;
}

class PreviewRider {
  const PreviewRider({
    required this.id,
    required this.name,
    required this.vehicle,
    required this.isOnline,
    required this.isApproved,
    required this.completedCount,
    required this.rating,
    required this.zone,
  });

  final String id;
  final String name;
  final String vehicle;
  final bool isOnline;
  final bool isApproved;
  final int completedCount;
  final double rating;
  final String zone;
}

class PreviewCustomer {
  const PreviewCustomer({
    required this.id,
    required this.name,
    required this.email,
    required this.orderCount,
    required this.joinedLabel,
  });

  final String id;
  final String name;
  final String email;
  final int orderCount;
  final String joinedLabel;
}

class PreviewNotificationItem {
  const PreviewNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.isUnread,
  });

  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final bool isUnread;
}

class PreviewPayment {
  const PreviewPayment({
    required this.id,
    required this.orderCode,
    required this.amount,
    required this.method,
    required this.statusLabel,
    required this.dateLabel,
  });

  final String id;
  final String orderCode;
  final double amount;
  final String method;
  final String statusLabel;
  final String dateLabel;
}

class PreviewAnalyticsPoint {
  const PreviewAnalyticsPoint({required this.label, required this.deliveries});

  final String label;
  final int deliveries;
}

abstract final class PreviewData {
  static const String customerName = 'Alex Morgan';
  static const String customerEmail = 'alex.morgan@example.com';
  static const String riderName = 'Jordan Blake';
  static const String riderEmail = 'jordan.blake@deliverzler.app';

  static const List<PreviewOrder> orders = [
    PreviewOrder(
      id: 'ord-101',
      trackingCode: 'DLV-2026-1042',
      customerName: 'Alex Morgan',
      pickupAddress: '245 Market St, Suite 400',
      destinationAddress: '880 Harrison St, Apt 12B',
      parcelSummary: 'Electronics — Medium Box',
      weightKg: 2.4,
      deliveryOption: 'Express (Same Day)',
      estimatedPrice: 18.50,
      status: AppStatusType.inTransit,
      createdAtLabel: 'Today, 10:15 AM',
      riderName: 'Jordan Blake',
      etaLabel: '18 mins away',
    ),
    PreviewOrder(
      id: 'ord-102',
      trackingCode: 'DLV-2026-1039',
      customerName: 'Samira Chen',
      pickupAddress: '110 Pine Ave, Warehouse B',
      destinationAddress: '412 Oak Blvd',
      parcelSummary: 'Apparel — Soft Pack',
      weightKg: 1.1,
      deliveryOption: 'Standard (Next Day)',
      estimatedPrice: 11.00,
      status: AppStatusType.pending,
      createdAtLabel: 'Today, 09:40 AM',
    ),
    PreviewOrder(
      id: 'ord-103',
      trackingCode: 'DLV-2026-1028',
      customerName: 'Alex Morgan',
      pickupAddress: '500 Howard St',
      destinationAddress: '1900 Mission St',
      parcelSummary: 'Documents — Sealed Envelope',
      weightKg: 0.4,
      deliveryOption: 'Priority (2-Hour)',
      estimatedPrice: 14.00,
      status: AppStatusType.delivered,
      createdAtLabel: 'Yesterday',
      riderName: 'Elena Ortiz',
    ),
    PreviewOrder(
      id: 'ord-104',
      trackingCode: 'DLV-2026-1017',
      customerName: 'Liam Patel',
      pickupAddress: '740 Folsom St',
      destinationAddress: '320 Valencia St',
      parcelSummary: 'Home Goods — Fragile Crate',
      weightKg: 5.8,
      deliveryOption: 'Standard',
      estimatedPrice: 24.75,
      status: AppStatusType.assigned,
      createdAtLabel: 'Yesterday',
      riderName: 'Jordan Blake',
      etaLabel: 'Pickup in 12 mins',
    ),
  ];

  static const List<PreviewAddress> savedAddresses = [
    PreviewAddress(
      id: 'addr-1',
      label: 'Home',
      street: '880 Harrison St, Apt 12B',
      city: 'San Francisco, CA',
      contactName: 'Alex Morgan',
      contactPhone: '+1 (555) 234-8910',
      isDefault: true,
    ),
    PreviewAddress(
      id: 'addr-2',
      label: 'Office',
      street: '245 Market St, Suite 400',
      city: 'San Francisco, CA',
      contactName: 'Alex Morgan',
      contactPhone: '+1 (555) 234-8911',
    ),
    PreviewAddress(
      id: 'addr-3',
      label: 'Warehouse',
      street: '110 Pine Ave, Dock 3',
      city: 'Oakland, CA',
      contactName: 'Receiving Desk',
      contactPhone: '+1 (555) 982-4412',
    ),
  ];

  static const List<PreviewRider> riders = [
    PreviewRider(
      id: 'rid-1',
      name: 'Jordan Blake',
      vehicle: 'Electric Van • EV-402',
      isOnline: true,
      isApproved: true,
      completedCount: 142,
      rating: 4.9,
      zone: 'Downtown & SOMA',
    ),
    PreviewRider(
      id: 'rid-2',
      name: 'Elena Ortiz',
      vehicle: 'Cargo Bike • CB-118',
      isOnline: true,
      isApproved: true,
      completedCount: 98,
      rating: 4.8,
      zone: 'Mission & Castro',
    ),
    PreviewRider(
      id: 'rid-3',
      name: 'Marcus Reed',
      vehicle: 'Compact Sedan • SD-771',
      isOnline: false,
      isApproved: false,
      completedCount: 0,
      rating: 0.0,
      zone: 'East Bay',
    ),
  ];

  static const List<PreviewCustomer> customers = [
    PreviewCustomer(
      id: 'cus-1',
      name: 'Alex Morgan',
      email: 'alex.morgan@example.com',
      orderCount: 14,
      joinedLabel: 'Jan 2026',
    ),
    PreviewCustomer(
      id: 'cus-2',
      name: 'Samira Chen',
      email: 'samira.chen@example.com',
      orderCount: 8,
      joinedLabel: 'Feb 2026',
    ),
    PreviewCustomer(
      id: 'cus-3',
      name: 'Liam Patel',
      email: 'liam.patel@example.com',
      orderCount: 5,
      joinedLabel: 'Mar 2026',
    ),
  ];

  static const List<PreviewNotificationItem> notifications = [
    PreviewNotificationItem(
      id: 'not-1',
      title: 'Rider En Route',
      body: 'Jordan Blake is on the way for order DLV-2026-1042.',
      timeLabel: '5m ago',
      isUnread: true,
    ),
    PreviewNotificationItem(
      id: 'not-2',
      title: 'Parcel Delivered',
      body: 'Order DLV-2026-1028 was delivered and signed.',
      timeLabel: 'Yesterday',
      isUnread: false,
    ),
  ];

  static const List<PreviewPayment> payments = [
    PreviewPayment(
      id: 'pay-1',
      orderCode: 'DLV-2026-1042',
      amount: 18.50,
      method: 'Card •••• 4242',
      statusLabel: 'Authorized',
      dateLabel: 'Today, 10:15 AM',
    ),
    PreviewPayment(
      id: 'pay-2',
      orderCode: 'DLV-2026-1028',
      amount: 14.00,
      method: 'Card •••• 4242',
      statusLabel: 'Settled',
      dateLabel: 'Yesterday',
    ),
  ];

  static const List<PreviewAnalyticsPoint> weeklyVolume = [
    PreviewAnalyticsPoint(label: 'Mon', deliveries: 34),
    PreviewAnalyticsPoint(label: 'Tue', deliveries: 48),
    PreviewAnalyticsPoint(label: 'Wed', deliveries: 42),
    PreviewAnalyticsPoint(label: 'Thu', deliveries: 61),
    PreviewAnalyticsPoint(label: 'Fri', deliveries: 75),
    PreviewAnalyticsPoint(label: 'Sat', deliveries: 53),
    PreviewAnalyticsPoint(label: 'Sun', deliveries: 29),
  ];
}
