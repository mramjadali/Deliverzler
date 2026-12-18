import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deliverzler/core/constants/app_constants.dart';
import 'package:deliverzler/core/exceptions/app_exceptions.dart';
import 'package:deliverzler/features/delivery/data/services/storage_proof_service.dart';
import 'package:deliverzler/features/payments/domain/entities/payment_transaction.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFirebaseStorage extends Mock implements FirebaseStorage {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

void main() {
  group('StorageProofService.validateImage', () {
    late StorageProofService service;

    setUp(() {
      service = StorageProofService(
        MockFirebaseStorage(),
        MockFirebaseFirestore(),
      );
    });

    test('accepts valid jpg within 5MB', () {
      final bytes = Uint8List.fromList([1, 2, 3, 4]);
      expect(
        () => service.validateImage(bytes: bytes, fileName: 'proof.jpg'),
        returnsNormally,
      );
    });

    test('rejects unsupported file extension', () {
      final bytes = Uint8List.fromList([1, 2, 3, 4]);
      expect(
        () => service.validateImage(bytes: bytes, fileName: 'malware.exe'),
        throwsA(isA<ServerException>()),
      );
    });

    test('rejects empty or oversized files', () {
      expect(
        () => service.validateImage(bytes: Uint8List(0), fileName: 'empty.jpg'),
        throwsA(isA<ServerException>()),
      );

      final oversized = Uint8List(AppConstants.maxUploadSizeBytes + 1);
      expect(
        () => service.validateImage(bytes: oversized, fileName: 'big.png'),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('PaymentProviderType', () {
    test('distinguishes Cash on Delivery from online gateways', () {
      expect(
        PaymentProviderType.cashOnDelivery.requiresOnlineVerification,
        isFalse,
      );
      expect(PaymentProviderType.safepay.requiresOnlineVerification, isTrue);
      expect(
        PaymentProviderType.payfastPakistan.requiresOnlineVerification,
        isTrue,
      );
      expect(PaymentProviderType.jazzCash.requiresOnlineVerification, isTrue);
      expect(PaymentProviderType.easypaisa.requiresOnlineVerification, isTrue);
    });
  });
}
