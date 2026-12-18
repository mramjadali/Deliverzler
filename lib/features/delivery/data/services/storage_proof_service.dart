import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deliverzler/core/constants/app_constants.dart';
import 'package:deliverzler/core/exceptions/app_exceptions.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Validated Proof of Delivery metadata stored in Firestore.
class ProofOfDelivery {
  const ProofOfDelivery({
    required this.deliveryId,
    required this.riderId,
    required this.recipientName,
    required this.imageUrl,
    required this.deliveredAt,
    this.notes,
  });

  final String deliveryId;
  final String riderId;
  final String recipientName;
  final String imageUrl;
  final DateTime deliveredAt;
  final String? notes;

  Map<String, dynamic> toMap() => {
    'deliveryId': deliveryId,
    'riderId': riderId,
    'recipientName': recipientName,
    'imageUrl': imageUrl,
    'deliveredAt': FieldValue.serverTimestamp(),
    if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
  };
}

/// Uploads Proof of Delivery evidence to Firebase Storage with validation.
class StorageProofService {
  StorageProofService(this._storage, this._firestore);

  final FirebaseStorage _storage;
  final FirebaseFirestore _firestore;

  static const Set<String> _allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  void validateImage({required Uint8List bytes, required String fileName}) {
    if (bytes.isEmpty) {
      throw const ServerException('Selected image file is empty.');
    }
    if (bytes.length > AppConstants.maxUploadSizeBytes) {
      throw const ServerException('Image exceeds the 5 MB upload limit.');
    }
    final ext = fileName.split('.').last.toLowerCase();
    if (!_allowedExtensions.contains(ext)) {
      throw const ServerException(
        'Unsupported image format. Use JPG, PNG, or WEBP.',
      );
    }
  }

  Future<String> uploadProofImage({
    required String deliveryId,
    required Uint8List bytes,
    required String fileName,
    void Function(double progress)? onProgress,
  }) async {
    validateImage(bytes: bytes, fileName: fileName);
    final ext = fileName.split('.').last.toLowerCase();
    final ref = _storage.ref(
      'proof_of_delivery/$deliveryId/${DateTime.now().millisecondsSinceEpoch}.$ext',
    );

    final task = ref.putData(bytes);
    if (onProgress != null) {
      task.snapshotEvents.listen((event) {
        if (event.totalBytes > 0) {
          onProgress(event.bytesTransferred / event.totalBytes);
        }
      });
    }

    await task;
    return ref.getDownloadURL();
  }

  Future<void> recordProofMetadata(ProofOfDelivery proof) async {
    await _firestore.collection('deliveries').doc(proof.deliveryId).update({
      'proofOfDeliveryUrl': proof.imageUrl,
      'proofOfDelivery': proof.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
