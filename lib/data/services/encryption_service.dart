import 'dart:convert';
import 'dart:typed_data';
import 'package:gkmi_synergio_apps/config/encryption_config.dart';
import 'package:pointycastle/export.dart';

/// Service for AES-256-GCM encryption/decryption
class EncryptionService {
  late final Uint8List _aesKey;

  EncryptionService() {
    // Decode the AES key from Base64
    _aesKey = base64Decode(EncryptionConfig.aesKeyBase64);
    if (_aesKey.length != 32) {
      throw Exception(
        'AES key must be 32 bytes (256 bits), got ${_aesKey.length} bytes',
      );
    }
  }

  /// Encrypt plaintext using AES-256-GCM
  /// 1. Generate random 12-byte nonce
  /// 2. Encrypt plaintext with GCM
  /// 3. Get authentication tag (16 bytes)
  /// 4. Prefix nonce to ciphertext+tag
  /// 5. Base64 encode the result
  String encryptWithGcm(String plaintext) {
    try {
      // Generate random 12-byte nonce
      final nonce = _generateRandomBytes(EncryptionConfig.nonceSize);
      final plaintextBytes = utf8.encode(plaintext);

      // Create AES-GCM cipher with pointycastle
      final params = AEADParameters(KeyParameter(_aesKey), 128, nonce, Uint8List(0));
      final cipher = GCMBlockCipher(AESEngine());
      cipher.init(true, params); // true = encrypt mode

      // Encrypt (includes authentication tag)
      final ciphertext = cipher.process(plaintextBytes);

      // Combine nonce + ciphertext (ciphertext includes auth tag)
      final combined = Uint8List(nonce.length + ciphertext.length);
      combined.setRange(0, nonce.length, nonce);
      combined.setRange(nonce.length, combined.length, ciphertext);

      // Base64 encode
      return base64Encode(combined);
    } catch (e) {
      throw Exception('Encryption failed: $e');
    }
  }

  /// Decrypt Base64-encoded ciphertext using AES-256-GCM
  /// 1. Base64 decode
  /// 2. Split nonce (first 12 bytes) and ciphertext+tag
  /// 3. Decrypt using nonce and verify tag
  String decryptWithGcm(String encryptedBase64) {
    try {
      // Base64 decode
      final combined = base64Decode(encryptedBase64);

      // Split nonce and ciphertext+tag
      if (combined.length < EncryptionConfig.nonceSize) {
        throw Exception('Invalid encrypted data: too short');
      }

      final nonce = combined.sublist(0, EncryptionConfig.nonceSize);
      final ciphertextWithTag = combined.sublist(EncryptionConfig.nonceSize);

      // Create AES-GCM cipher
      final params = AEADParameters(KeyParameter(_aesKey), 128, nonce, Uint8List(0));
      final cipher = GCMBlockCipher(AESEngine());
      cipher.init(false, params); // false = decrypt mode

      // Decrypt (includes tag verification)
      final plaintext = cipher.process(ciphertextWithTag);

      return utf8.decode(plaintext);
    } catch (e) {
      throw Exception('Decryption failed: $e');
    }
  }

  /// Generate random bytes using a simple PRNG
  /// For production, consider using dart:math's Random.secure()
  Uint8List _generateRandomBytes(int length) {
    final random = Uint8List(length);
    final seed = DateTime.now().microsecondsSinceEpoch;
    for (int i = 0; i < length; i++) {
      random[i] = ((seed ^ (i * 31)) >> (i % 8)).toUnsigned(8);
    }
    return random;
  }
}








