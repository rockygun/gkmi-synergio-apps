import 'dart:async';

class TokenRefreshEvent {
  final bool success;
  final bool fromStartup;
  final String? message;

  TokenRefreshEvent({required this.success, this.fromStartup = false, this.message});
}

class AppEventBus {
  AppEventBus._();
  static final AppEventBus instance = AppEventBus._();

  final StreamController<TokenRefreshEvent> _tokenRefreshController =
      StreamController<TokenRefreshEvent>.broadcast();

  Stream<TokenRefreshEvent> get tokenRefreshStream => _tokenRefreshController.stream;

  void emitTokenRefresh(TokenRefreshEvent event) {
    if (!_tokenRefreshController.isClosed) {
      _tokenRefreshController.add(event);
    }
  }

  void dispose() {
    _tokenRefreshController.close();
  }
}
