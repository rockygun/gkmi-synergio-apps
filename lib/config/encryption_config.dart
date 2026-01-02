/// Encryption configuration and constants
class EncryptionConfig {
  /// AES-256 key (32 bytes) - Base64 encoded
  /// Original key: 12345678901234567890123456789012
  static const String aesKeyBase64 = 'MTIzNDU2Nzg5MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTI=';

  /// AES-256-GCM nonce size in bytes
  static const int nonceSize = 12;
}
