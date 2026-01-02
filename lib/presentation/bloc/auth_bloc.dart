import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gkmi_synergio_apps/data/models/api_models.dart';
import 'package:gkmi_synergio_apps/data/services/api_service.dart';

// Events
abstract class AuthEvent {}

class LoginEvent extends AuthEvent {
  final String username;
  final String password;

  LoginEvent({required this.username, required this.password});
}

class LogoutEvent extends AuthEvent {}

class CheckAuthStatusEvent extends AuthEvent {}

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

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ApiService apiService;

  AuthBloc({required this.apiService}) : super(AuthInitial()) {
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await apiService.login(
        username: event.username,
        password: event.password,
      );
      // TODO: Store tokens in secure storage
      emit(AuthSuccess(loginResponse: response));
    } on Exception catch (e) {
      emit(AuthError(message: _getErrorMessage(e)));
    }
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    try {
      // TODO: Clear secure storage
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
      // TODO: Check if tokens are stored and valid
      // For now, just set initial state
    } on Exception catch (e) {
      emit(AuthError(message: _getErrorMessage(e)));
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
}
