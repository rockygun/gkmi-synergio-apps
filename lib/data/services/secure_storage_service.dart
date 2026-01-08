import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  // Keys for secure storage
  static const String _keyBiometricEnabled = 'biometric_enabled';
  static const String _keyUsername = 'secure_username';
  static const String _keyPassword = 'secure_password';
  static const String _keyAccessToken = 'secure_access_token';
  static const String _keyRefreshToken = 'secure_refresh_token';
  static const String _keyUserId = 'secure_user_id';
  static const String _keyFullName = 'secure_full_name';
  static const String _keyRoleId = 'secure_role_id';
  static const String _keyRoleSequence = 'secure_role_sequence';

  // Check if biometric login is enabled
  Future<bool> isBiometricEnabled() async {
    try {
      final value = await _storage.read(key: _keyBiometricEnabled);
      final result = value == 'true';
      print('SecureStorageService: isBiometricEnabled = $result');
      return result;
    } catch (e) {
      print('SecureStorageService: Error checking biometric status - $e');
      return false;
    }
  }

  // Enable biometric login by storing user credentials securely
  Future<void> enableBiometric({
    required String username,
    required String password,
    required String accessToken,
    required String refreshToken,
    required String userId,
    required String fullName,
    required String roleId,
    required int roleSequence,
  }) async {
    try {
      await _storage.write(key: _keyBiometricEnabled, value: 'true');
      await _storage.write(key: _keyUsername, value: username);
      await _storage.write(key: _keyPassword, value: password);
      await _storage.write(key: _keyAccessToken, value: accessToken);
      await _storage.write(key: _keyRefreshToken, value: refreshToken);
      await _storage.write(key: _keyUserId, value: userId);
      await _storage.write(key: _keyFullName, value: fullName);
      await _storage.write(key: _keyRoleId, value: roleId);
      await _storage.write(
          key: _keyRoleSequence, value: roleSequence.toString());
      print('SecureStorageService: Biometric enabled for user: $username');
    } catch (e) {
      print('SecureStorageService: Error enabling biometric - $e');
      rethrow;
    }
  }

  // Disable biometric login and clear stored credentials
  Future<void> disableBiometric() async {
    await _storage.delete(key: _keyBiometricEnabled);
    await _storage.delete(key: _keyUsername);
    await _storage.delete(key: _keyPassword);
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyRefreshToken);
    await _storage.delete(key: _keyUserId);
    await _storage.delete(key: _keyFullName);
    await _storage.delete(key: _keyRoleId);
    await _storage.delete(key: _keyRoleSequence);
  }

  // Get login credentials for biometric authentication
  Future<Map<String, String>?> getLoginCredentials() async {
    try {
      final enabled = await isBiometricEnabled();
      if (!enabled) {
        print('SecureStorageService: Biometric not enabled');
        return null;
      }

      final username = await _storage.read(key: _keyUsername);
      final password = await _storage.read(key: _keyPassword);

      print('SecureStorageService: Retrieved credentials, username = $username');
      if (username == null || password == null) {
        print('SecureStorageService: Username or password is null');
        await disableBiometric();
        return null;
      }

      return {
        'username': username,
        'password': password,
      };
    } catch (e) {
      print('SecureStorageService: Error getting login credentials - $e');
      return null;
    }
  }

  // Get stored credentials for biometric login
  Future<Map<String, String>?> getStoredCredentials() async {
    try {
      final enabled = await isBiometricEnabled();
      if (!enabled) return null;

      final accessToken = await _storage.read(key: _keyAccessToken);
      final refreshToken = await _storage.read(key: _keyRefreshToken);
      final userId = await _storage.read(key: _keyUserId);
      final username = await _storage.read(key: _keyUsername);
      final fullName = await _storage.read(key: _keyFullName);
      final roleId = await _storage.read(key: _keyRoleId);
      final roleSequence = await _storage.read(key: _keyRoleSequence);

      if (accessToken == null ||
          refreshToken == null ||
          userId == null ||
          username == null ||
          fullName == null ||
          roleId == null ||
          roleSequence == null) {
        // If any credential is missing, disable biometric
        await disableBiometric();
        return null;
      }

      return {
        'access_token': accessToken,
        'refresh_token': refreshToken,
        'user_id': userId,
        'username': username,
        'full_name': fullName,
        'role_id': roleId,
        'role_sequence': roleSequence,
      };
    } catch (e) {
      return null;
    }
  }

  // Update stored tokens (called after token refresh)
  Future<void> updateTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final enabled = await isBiometricEnabled();
    if (enabled) {
      await _storage.write(key: _keyAccessToken, value: accessToken);
      await _storage.write(key: _keyRefreshToken, value: refreshToken);
    }
  }

  // Clear all secure storage (called on logout)
  Future<void> clearAll() async {
    await disableBiometric();
  }
}
