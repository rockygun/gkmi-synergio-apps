# Biometric Authentication Feature

## Overview
This document describes the biometric authentication implementation for secure login using fingerprint or Face ID.

## Architecture

### Services

1. **BiometricService** (`lib/data/services/biometric_service.dart`)
   - Wraps `local_auth` package functionality
   - Checks device biometric capability
   - Authenticates user with biometric prompt
   - Provides user-friendly biometric type names in Indonesian

2. **SecureStorageService** (`lib/data/services/secure_storage_service.dart`)
   - Uses `flutter_secure_storage` for encrypted credential storage
   - Stores user tokens and profile data securely
   - Enables/disables biometric login
   - Updates tokens after refresh

### State Management

**AuthBloc Events:**
- `EnableBiometricEvent` - Authenticates and stores credentials securely
- `DisableBiometricEvent` - Removes stored credentials
- `BiometricLoginEvent` - Authenticates and logs in using stored credentials

**AuthBloc States:**
- `BiometricEnabledSuccess` - Biometric successfully enabled
- `BiometricDisabledSuccess` - Biometric successfully disabled
- `BiometricError` - Error during biometric operations

## User Flow

### First Time Setup

1. User logs in with username/password
2. Goes to Profile page
3. Sees "Login Biometrik" toggle (only if device supports biometrics)
4. Enables toggle
5. System prompts for biometric authentication
6. Credentials stored securely in encrypted storage

### Subsequent Logins

**Option 1: Automatic (on app startup)**
1. App shows splash screen
2. Checks if biometric is enabled
3. If enabled, triggers biometric prompt after splash
4. User authenticates with fingerprint/Face ID
5. Redirects to HomePage

**Option 2: Manual (from login page)**
1. User sees "Login dengan Biometrik" button (only if previously enabled)
2. Taps button
3. Authenticates with biometric
4. Redirects to HomePage

## Security Features

- **No Biometric Data Storage**: Biometric data stays in device secure hardware
- **Encrypted Credentials**: Tokens stored using `flutter_secure_storage` with platform encryption
- **Token Validation**: Checks JWT expiration before use
- **Automatic Refresh**: Refreshes expired access tokens using refresh token
- **Fallback Cleanup**: Clears biometric credentials if refresh fails
- **Session Sync**: Updates both secure storage and SharedPreferences on login

## Platform Requirements

### Android
Permissions in `AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.USE_BIOMETRIC" />
<uses-permission android:name="android.permission.USE_FINGERPRINT" />
```

### iOS
Permission in `Info.plist`:
```xml
<key>NSFaceIDUsageDescription</key>
<string>The app needs access to Face ID for biometric authentication to login securely.</string>
```

## Files Modified

1. `pubspec.yaml` - Added `local_auth` and `flutter_secure_storage`
2. `lib/data/services/biometric_service.dart` - New service
3. `lib/data/services/secure_storage_service.dart` - New service
4. `lib/presentation/bloc/auth_bloc.dart` - Added biometric events and handlers
5. `lib/service_locator.dart` - Registered new services
6. `lib/presentation/pages/home_page.dart` - Added biometric toggle in profile
7. `lib/main.dart` - Added biometric check on startup
8. `lib/presentation/pages/login_page.dart` - Added biometric login button
9. `android/app/src/main/AndroidManifest.xml` - Added biometric permissions
10. `ios/Runner/Info.plist` - Added Face ID usage description

## Testing Checklist

- [ ] Enable biometric on profile page (device must have enrolled biometrics)
- [ ] Verify biometric prompt appears with correct localized text
- [ ] Login with biometric from login page button
- [ ] Close app and reopen - should auto-prompt for biometric
- [ ] Disable biometric from profile page
- [ ] Verify button disappears from login page after disable
- [ ] Test with fingerprint sensor (Android)
- [ ] Test with Face ID (iOS)
- [ ] Test session expiry with biometric enabled
- [ ] Verify logout clears biometric credentials

## Error Handling

- Device doesn't support biometrics → Toggle hidden
- No biometrics enrolled → Authentication fails gracefully
- Biometric authentication cancelled → Returns to login/current screen
- Token expired → Attempts refresh, clears biometric on failure
- Network error during refresh → Shows error, requires manual login

## Localization

All biometric messages are in Indonesian (Bahasa Indonesia):
- "Autentikasi Biometrik" - Biometric Authentication
- "Login Biometrik" - Biometric Login
- "Sidik Jari" - Fingerprint
- "Face ID" - Face ID (kept in English for iOS consistency)
