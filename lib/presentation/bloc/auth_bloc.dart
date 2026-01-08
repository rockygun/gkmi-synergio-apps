import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gkmi_synergio_apps/data/models/api_models.dart';
import 'package:gkmi_synergio_apps/data/services/api_service.dart';
import 'package:gkmi_synergio_apps/data/services/biometric_service.dart';
import 'package:gkmi_synergio_apps/data/services/secure_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gkmi_synergio_apps/presentation/utils/event_bus.dart';

// Events
abstract class AuthEvent {}

class LoginEvent extends AuthEvent {
  final String username;
  final String password;
  final bool rememberMe;

  LoginEvent(
      {required this.username,
      required this.password,
      this.rememberMe = false});
}

class LogoutEvent extends AuthEvent {}

class CheckAuthStatusEvent extends AuthEvent {}

class EnableBiometricEvent extends AuthEvent {
  final String username;
  final String password;
  final String accessToken;
  final String refreshToken;
  final String userId;
  final String fullName;
  final String roleId;
  final int roleSequence;

  EnableBiometricEvent({
    required this.username,
    required this.password,
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.fullName,
    required this.roleId,
    required this.roleSequence,
  });
}

class DisableBiometricEvent extends AuthEvent {}

class BiometricLoginEvent extends AuthEvent {}

// States
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final LoginResponse loginResponse;

  AuthSuccess({required this.loginResponse});
}

class AuthError extends AuthState {
  final String message;

  AuthError({required this.message});
}

class AuthLogoutSuccess extends AuthState {}

class BiometricEnabledSuccess extends AuthState {}

class BiometricDisabledSuccess extends AuthState {}

class BiometricError extends AuthState {
  final String message;

  BiometricError({required this.message});
}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ApiService apiService;
  final BiometricService biometricService;
  final SecureStorageService secureStorageService;

  AuthBloc({
    required this.apiService,
    required this.biometricService,
    required this.secureStorageService,
  }) : super(AuthInitial()) {
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<EnableBiometricEvent>(_onEnableBiometric);
    on<DisableBiometricEvent>(_onDisableBiometric);
    on<BiometricLoginEvent>(_onBiometricLogin);
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await apiService.login(
        username: event.username,
        password: event.password,
      );
      
      // Add password to response for biometric feature
      final responseWithPassword = LoginResponse(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        userId: response.userId,
        username: response.username,
        password: event.password,
        fullName: response.fullName,
        role: response.role,
      );
      
      // Persist session if rememberMe checked
      if (event.rememberMe) {
        await _saveSession(
          accessToken: responseWithPassword.accessToken,
          refreshToken: responseWithPassword.refreshToken,
          userId: responseWithPassword.userId,
          username: responseWithPassword.username,
          fullName: responseWithPassword.fullName,
          roleId: responseWithPassword.role?.id,
          roleSequence: responseWithPassword.role?.sequenceOrder,
        );
      }

      // Update biometric credentials if biometric is enabled
      final isBiometricEnabled =
          await secureStorageService.isBiometricEnabled();
      if (isBiometricEnabled) {
        await secureStorageService.enableBiometric(
          username: responseWithPassword.username,
          password: event.password,
          accessToken: responseWithPassword.accessToken,
          refreshToken: responseWithPassword.refreshToken,
          userId: responseWithPassword.userId,
          fullName: responseWithPassword.fullName,
          roleId: responseWithPassword.role?.id.toString() ?? '0',
          roleSequence: responseWithPassword.role?.sequenceOrder ?? 0,
        );
      }

      emit(AuthSuccess(loginResponse: responseWithPassword));
    } on Exception catch (e) {
      emit(AuthError(message: _getErrorMessage(e)));
    }
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      try {
        if (token != null && token.isNotEmpty) {
          await apiService.logout(token);
        }
      } catch (_) {
        // Ignore server error here; we still clear session client-side
      }

      await _clearSession();
      emit(AuthLogoutSuccess());
      emit(AuthInitial());
    } on Exception catch (e) {
      emit(AuthError(message: _getErrorMessage(e)));
    }
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      apiService.initialize();
      final session = await _loadSession();
      if (session == null) return; // stay at initial

      final refreshToken = session['refresh_token'] as String?;
      if (refreshToken == null || !_isJwtValid(refreshToken)) return;

      // If access token missing or invalid, try refresh first
      String accessToken = (session['access_token'] as String?) ?? '';
      String username = (session['username'] as String?) ?? '';
      String fullName = (session['full_name'] as String?) ?? username;
      int? roleId = session['role_id'] as int?;
      int? roleSeq = session['role_sequence'] as int?;
      if (accessToken.isEmpty || !_isJwtValid(accessToken)) {
        try {
          final payload =
              await apiService.refreshTokenApi(refreshToken: refreshToken);
          accessToken = (payload['access_token'] as String?) ?? '';
          // Persist and also update local variables for immediate use
          final prefs = await SharedPreferences.getInstance();
          if (accessToken.isNotEmpty) {
            await prefs.setString('access_token', accessToken);
          }
          if (payload['refresh_token'] != null) {
            await prefs.setString(
                'refresh_token', payload['refresh_token'] as String);
          }
          if (payload['username'] != null) {
            username = payload['username'] as String;
            await prefs.setString('username', username);
          }
          final userData = payload['user_data'] as Map<String, dynamic>?;
          final fn = userData != null ? userData['full_name'] as String? : null;
          if (fn != null) {
            fullName = fn;
            await prefs.setString('full_name', fullName);
          }
          final role = payload['role'] as Map<String, dynamic>?;
          if (role != null) {
            final rid = role['id'];
            final rseq = role['sequence_order'];
            if (rid is int) {
              roleId = rid;
              await prefs.setInt('role_id', rid);
            }
            if (rseq is int) {
              roleSeq = rseq;
              await prefs.setInt('role_sequence', rseq);
            }
          }
          // Notify UI about refresh success (startup)
          AppEventBus.instance.emitTokenRefresh(
            TokenRefreshEvent(
                success: true, fromStartup: true, message: 'Session refreshed'),
          );
        } catch (_) {
          await _clearSession();
          // Notify UI about refresh failure (startup)
          AppEventBus.instance.emitTokenRefresh(
            TokenRefreshEvent(
                success: false,
                fromStartup: true,
                message: 'Session expired, please login'),
          );
          return; // cannot refresh -> stay at login
        }
      }

      final loginResponse = LoginResponse(
        accessToken: accessToken,
        refreshToken: refreshToken,
        userId: (session['user_id'] as String?) ?? '',
        username: username,
        password: await _retrieveStoredPassword(username),
        fullName: fullName,
        role: (roleId != null && roleSeq != null)
            ? LoginUserRole(
                id: roleId,
                role: 'unknown',
                description: null,
                sequenceOrder: roleSeq,
              )
            : null,
      );
      emit(AuthSuccess(loginResponse: loginResponse));
    } on Exception catch (e) {
      emit(AuthError(message: _getErrorMessage(e)));
    }
  }

  Future<void> _onEnableBiometric(
    EnableBiometricEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      // Store credentials securely without requiring authentication
      // Authentication will be required when actually logging in with biometric
      await secureStorageService.enableBiometric(
        username: event.username,
        password: event.password,
        accessToken: event.accessToken,
        refreshToken: event.refreshToken,
        userId: event.userId,
        fullName: event.fullName,
        roleId: event.roleId,
        roleSequence: event.roleSequence,
      );

      emit(BiometricEnabledSuccess());
    } catch (e) {
      emit(BiometricError(message: 'Gagal mengaktifkan biometrik: $e'));
    }
  }

  Future<void> _onDisableBiometric(
    DisableBiometricEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await secureStorageService.disableBiometric();
      emit(BiometricDisabledSuccess());
    } catch (e) {
      emit(BiometricError(message: 'Gagal menonaktifkan biometrik: $e'));
    }
  }

  Future<void> _onBiometricLogin(
    BiometricLoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      // Check if biometric is enabled
      final isEnabled = await secureStorageService.isBiometricEnabled();
      print('AuthBloc: Biometric enabled = $isEnabled');
      if (!isEnabled) {
        emit(AuthError(message: 'Login biometrik tidak diaktifkan'));
        return;
      }

      // Authenticate with biometric
      print('AuthBloc: Calling biometric authenticate...');
      final authenticated = await biometricService.authenticate(
        localizedReason: 'Autentikasi untuk masuk ke aplikasi',
      );

      print('AuthBloc: Biometric authentication result = $authenticated');
      if (!authenticated) {
        emit(AuthError(message: 'Autentikasi biometrik gagal'));
        return;
      }

      // Retrieve stored login credentials (username and password)
      final loginCredentials =
          await secureStorageService.getLoginCredentials();
      print('AuthBloc: Retrieved login credentials, username = ${loginCredentials?['username']}');
      if (loginCredentials == null) {
        emit(AuthError(
            message: 'Kredensial tidak ditemukan. Silakan login kembali.'));
        return;
      }

      // Call login endpoint with stored credentials to get fresh tokens
      final response = await apiService.login(
        username: loginCredentials['username']!,
        password: loginCredentials['password']!,
      );

      // Add password to response for consistency
      final responseWithPassword = LoginResponse(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        userId: response.userId,
        username: response.username,
        password: loginCredentials['password']!,
        fullName: response.fullName,
        role: response.role,
      );

      // Update biometric credentials with fresh tokens from login response
      await secureStorageService.enableBiometric(
        username: responseWithPassword.username,
        password: loginCredentials['password']!,
        accessToken: responseWithPassword.accessToken,
        refreshToken: responseWithPassword.refreshToken,
        userId: responseWithPassword.userId,
        fullName: responseWithPassword.fullName,
        roleId: responseWithPassword.role?.id.toString() ?? '0',
        roleSequence: responseWithPassword.role?.sequenceOrder ?? 0,
      );

      // Save session to SharedPreferences
      await _saveSession(
        accessToken: responseWithPassword.accessToken,
        refreshToken: responseWithPassword.refreshToken,
        userId: responseWithPassword.userId,
        username: responseWithPassword.username,
        fullName: responseWithPassword.fullName,
        roleId: responseWithPassword.role?.id,
        roleSequence: responseWithPassword.role?.sequenceOrder,
      );

      emit(AuthSuccess(loginResponse: responseWithPassword));
    } on Exception catch (e) {
      emit(AuthError(message: _getErrorMessage(e)));
    }
  }

  // Session persistence using SharedPreferences
  Future<void> _saveSession({
    required String accessToken,
    required String refreshToken,
    required String userId,
    required String username,
    required String fullName,
    int? roleId,
    int? roleSequence,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('remember_me', true);
    await prefs.setString('access_token', accessToken);
    await prefs.setString('refresh_token', refreshToken);
    await prefs.setString('user_id', userId);
    await prefs.setString('username', username);
    await prefs.setString('full_name', fullName);
    if (roleId != null) await prefs.setInt('role_id', roleId);
    if (roleSequence != null) await prefs.setInt('role_sequence', roleSequence);
  }

  Future<Map<String, Object?>?> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('remember_me') ?? false)) return null;
    return {
      'access_token': prefs.getString('access_token'),
      'refresh_token': prefs.getString('refresh_token'),
      'user_id': prefs.getString('user_id'),
      'username': prefs.getString('username'),
      'full_name': prefs.getString('full_name'),
      'role_id': prefs.getInt('role_id'),
      'role_sequence': prefs.getInt('role_sequence'),
    };
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('remember_me');
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    await prefs.remove('user_id');
    await prefs.remove('username');
    await prefs.remove('full_name');
    await prefs.remove('role_id');
    await prefs.remove('role_sequence');
    // Do NOT clear secure storage - biometric settings should persist across logouts
  }

  bool _isJwtValid(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return false;
      final payload = parts[1];
      String normalized = payload.replaceAll('-', '+').replaceAll('_', '/');
      switch (normalized.length % 4) {
        case 2:
          normalized += '==';
          break;
        case 3:
          normalized += '=';
          break;
      }
      final decoded = utf8.decode(base64.decode(normalized));
      final map = jsonDecode(decoded) as Map<String, dynamic>;
      final exp = (map['exp'] as num?)?.toInt();
      if (exp == null) return true; // assume valid if no exp
      final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      return exp > nowSeconds;
    } catch (_) {
      return false;
    }
  }

  String _getErrorMessage(Exception e) {
    if (e is ApiErrorException) {
      // Use reason from structured error response
      // Include details if available and useful for debugging
      return e.reason;
    } else if (e is NetworkException) {
      return 'Gagal terhubung ke server. Periksa koneksi internet Anda.';
    } else if (e is TimeoutException) {
      return 'Koneksi timeout. Coba lagi.';
    } else if (e is UnauthorizedException) {
      return 'Username atau kata sandi salah';
    } else if (e is ServerException) {
      return 'Terjadi kesalahan pada server. Coba lagi nanti.';
    }
    return 'Terjadi kesalahan yang tidak diketahui.';
  }

  Future<String> _retrieveStoredPassword(String username) async {
    try {
      // Try to get password from secure storage if biometric is enabled
      final credentials = await secureStorageService.getLoginCredentials();
      if (credentials != null && credentials['username'] == username) {
        return credentials['password'] ?? '';
      }
      return '';
    } catch (e) {
      print('AuthBloc: Error retrieving stored password - $e');
      return '';
    }
  }
}
