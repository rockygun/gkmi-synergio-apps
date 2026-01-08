import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  /// Check if the device supports biometric authentication
  Future<bool> isDeviceSupported() async {
    try {
      final result = await _auth.isDeviceSupported();
      print('BiometricService: Device supported = $result');
      return result;
    } catch (e) {
      print('BiometricService: Exception in isDeviceSupported - $e');
      return false;
    }
  }

  /// Check if biometric authentication is available (device supports it AND has enrolled biometrics)
  Future<bool> isBiometricAvailable() async {
    try {
      final isSupported = await isDeviceSupported();
      if (!isSupported) {
        print('BiometricService: Device not supported');
        return false;
      }

      final availableBiometrics = await _auth.getAvailableBiometrics();
      print('BiometricService: Available biometrics = $availableBiometrics');
      final result = availableBiometrics.isNotEmpty;
      print('BiometricService: isBiometricAvailable = $result');
      return result;
    } catch (e) {
      print('BiometricService: Exception in isBiometricAvailable - $e');
      return false;
    }
  }

  /// Get the list of available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (e) {
      print('BiometricService: Exception in getAvailableBiometrics - $e');
      return [];
    }
  }

  /// Authenticate using biometrics
  /// Returns true if authentication was successful
  Future<bool> authenticate({
    required String localizedReason,
    bool useErrorDialogs = true,
    bool stickyAuth = true,
  }) async {
    try {
      final isAvailable = await isBiometricAvailable();
      if (!isAvailable) {
        print('BiometricService: Biometric not available');
        return false;
      }

      print('BiometricService: Starting authentication with reason: $localizedReason');
      final result = await _auth.authenticate(
        localizedReason: localizedReason,
        options: AuthenticationOptions(
          useErrorDialogs: useErrorDialogs,
          stickyAuth: stickyAuth,
          biometricOnly: false, // Allow device credentials as fallback
        ),
        authMessages: const <AuthMessages>[
          AndroidAuthMessages(
            signInTitle: 'Autentikasi Biometrik',
            cancelButton: 'Batal',
            biometricHint: 'Gunakan biometrik untuk masuk',
            biometricNotRecognized: 'Biometrik tidak dikenali, coba lagi',
            biometricSuccess: 'Berhasil diautentikasi',
            deviceCredentialsRequiredTitle: 'Autentikasi diperlukan',
            deviceCredentialsSetupDescription: 'Atur keamanan perangkat Anda',
          ),
          IOSAuthMessages(
            cancelButton: 'Batal',
            goToSettingsButton: 'Pengaturan',
            goToSettingsDescription:
                'Silakan aktifkan biometrik di pengaturan perangkat Anda.',
            lockOut:
                'Biometrik dinonaktifkan. Silakan kunci dan buka kunci layar untuk mengaktifkan.',
          ),
        ],
      );
      print('BiometricService: Authentication result = $result');
      return result;
    } catch (e) {
      print('BiometricService: Exception during authentication - $e');
      return false;
    }
  }

  /// Get a user-friendly name for the biometric type
  String getBiometricTypeName(BiometricType type) {
    switch (type) {
      case BiometricType.face:
        return 'Face ID';
      case BiometricType.fingerprint:
        return 'Sidik Jari';
      case BiometricType.iris:
        return 'Iris';
      case BiometricType.strong:
        return 'Biometrik Kuat';
      case BiometricType.weak:
        return 'Biometrik Lemah';
    }
  }

  /// Get a description of available biometrics for the device
  Future<String> getBiometricDescription() async {
    final biometrics = await getAvailableBiometrics();
    if (biometrics.isEmpty) {
      return 'Tidak ada biometrik tersedia';
    }

    final names = biometrics.map((type) => getBiometricTypeName(type)).toList();
    if (names.length == 1) {
      return names.first;
    } else {
      return names.join(' atau ');
    }
  }
}
