# GKMI Synergio App - Development Guide

## Getting Started

### 1. Environment Setup

```bash
# Check Flutter installation
flutter doctor

# Get all dependencies
flutter pub get
```

### 2. Project Structure Overview

#### `/lib` - Main application code
- **config/** - App configuration (theme, localization, typography)
- **data/** - Data layer (API models, services)
- **presentation/** - UI layer (BLoCs, pages, widgets)

#### `/android` - Android-specific configuration
- `AndroidManifest.xml` - App permissions and orientation settings
- Build configuration for APK/AAB generation

#### `/ios` - iOS-specific configuration
- `Info.plist` - App permissions and orientation settings
- Build configuration for IPA generation

#### `/pubspec.yaml` - Project dependencies and assets

## Key Configurations

### 1. Orientation Lock (Portrait Mode Only)

**Android** (`android/app/src/main/AndroidManifest.xml`):
```xml
android:screenOrientation="portrait"
```

**iOS** (`ios/Runner/Info.plist`):
```xml
<key>UISupportedInterfaceOrientations</key>
<array>
    <string>UIInterfaceOrientationPortrait</string>
    <string>UIInterfaceOrientationPortraitUpsideDown</string>
</array>
```

### 2. Language & Locale

All translations are in `lib/config/localization.dart`. The app defaults to Indonesian (id_ID).

To add a new translation:
```dart
static const Map<String, String> id = {
    'new_key': 'nilai bahasa indonesia',
};
```

### 3. Theme & Colors

**Theme colors** are defined in `lib/config/theme.dart` and `lib/config/theme_colors.dart`.

Green-based color scheme for GKMI branding:
- Primary: `#1B5E20` (Dark Green)
- Primary Light: `#4CAF50` (Light Green)

### 4. Typography

Font sizes are responsive in `lib/config/text_styles.dart`:
- Automatically scales based on device height
- Respects system accessibility settings
- Uses Poppins font family

## BLoC Architecture

### Authentication Flow

1. **AuthBloc** - Handles login logic
   - Events: `LoginEvent`, `LogoutEvent`, `CheckAuthStatusEvent`
   - States: `AuthInitial`, `AuthLoading`, `AuthSuccess`, `AuthError`

```dart
// Usage in UI
context.read<AuthBloc>().add(
  LoginEvent(username: 'user', password: 'pass')
);
```

### Registration Flow

1. **RegistrationBloc** - Handles multi-step registration
   - **Step 1**: KTP upload via `UploadKtpEvent`
   - **Step 2**: User data via `SaveUserDataEvent`
   - **Step 3**: Credentials via `RegisterWithCredentialsEvent`

## API Integration

The `ApiService` (`lib/data/services/api_service.dart`) handles all API communication.

### Base Configuration
```dart
static const String baseUrl = 'http://localhost:8080/api';
```

### Making API Calls

```dart
// Example: Login
final response = await apiService.login(
  username: 'username',
  password: 'password',
);
```

### Error Handling

Custom exceptions are used for different error types:
- `NetworkException` - Connection issues
- `TimeoutException` - Request timeout
- `UnauthorizedException` - 401 errors
- `ServerException` - 500 errors
- `BadResponseException` - Other HTTP errors
- `GenericException` - Unknown errors

## Adding New Features

### 1. Add Translation Key

In `lib/config/localization.dart`:
```dart
'feature_label': 'Label Bahasa Indonesia',
```

### 2. Create New Page/Screen

```dart
class MyPage extends StatefulWidget {
  const MyPage({Key? key}) : super(key: key);

  @override
  State<MyPage> createState() => _MyPageState();
}

class _MyPageState extends State<MyPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalization.get('page_title'))),
      body: // Your content
    );
  }
}
```

### 3. Create Custom BLoC (if needed)

```dart
abstract class MyEvent {}
class MyActionEvent extends MyEvent {}

abstract class MyState {}
class MyInitial extends MyState {}
class MyLoading extends MyState {}
class MySuccess extends MyState {}
class MyError extends MyState {
  final String message;
  MyError({required this.message});
}

class MyBloc extends Bloc<MyEvent, MyState> {
  MyBloc() : super(MyInitial()) {
    on<MyActionEvent>(_onMyAction);
  }

  Future<void> _onMyAction(MyActionEvent event, Emitter<MyState> emit) async {
    emit(MyLoading());
    try {
      // Do work
      emit(MySuccess());
    } catch(e) {
      emit(MyError(message: e.toString()));
    }
  }
}
```

### 4. Use Custom Widgets

The app provides several reusable widgets in `lib/presentation/widgets/common_widgets.dart`:

- `AppHeader` - Page header with optional back button
- `ProgressIndicatorStep` - Multi-step progress bar
- `CustomTextField` - Styled text input
- `DropdownField` - Styled dropdown
- `ImagePickerButton` - Image selection UI
- `LoadingWidget` - Loading indicator
- `ErrorWidget` - Error display

## Testing

### Running Tests

```bash
flutter test
```

### Writing Tests

Tests should be placed in the `test/` directory:

```dart
void main() {
  group('AuthBloc', () {
    late AuthBloc authBloc;

    setUp(() {
      authBloc = AuthBloc(apiService: MockApiService());
    });

    test('emits [AuthLoading, AuthSuccess] when login succeeds', () {
      expect(
        authBloc.stream,
        emitsInOrder([AuthLoading(), isA<AuthSuccess>()]),
      );

      authBloc.add(LoginEvent(username: 'user', password: 'pass'));
    });
  });
}
```

## Building for Production

### Android Build

**Debug APK:**
```bash
flutter build apk --debug
```

**Release APK:**
```bash
flutter build apk --release
```

**App Bundle (for Google Play):**
```bash
flutter build appbundle --release
```

### iOS Build

**Development Build:**
```bash
flutter build ios
```

**Release Build:**
```bash
flutter build ios --release
```

## Common Issues & Solutions

### Issue: App crashes on startup
- **Solution**: Run `flutter clean && flutter pub get`

### Issue: Image picker doesn't work
- **Solution**: Check Android/iOS permissions in manifest files

### Issue: API calls fail
- **Solution**: Ensure API base URL is correct and server is running

### Issue: Keyboard overlaps input fields
- **Solution**: Already handled with `android:windowSoftInputMode="adjustResize"`

## Performance Optimization

1. **Image Caching**: Use `CachedNetworkImage` for remote images
2. **BLoC Optimization**: Use `close()` in dispose for BLoCs
3. **Widget Optimization**: Use `const` constructors
4. **List Optimization**: Use `ListView.builder()` for long lists

## Code Style & Conventions

### File Naming
- Dart files: `snake_case` (e.g., `login_page.dart`)
- Classes: `PascalCase` (e.g., `LoginPage`)
- Constants: `camelCase` (e.g., `apiTimeout`)

### Import Organization
```dart
// Dart imports first
import 'dart:async';

// Flutter imports
import 'package:flutter/material.dart';

// Package imports
import 'package:flutter_bloc/flutter_bloc.dart';

// Relative imports
import 'relative/path.dart';
```

### Documentation

```dart
/// User authentication state class.
/// 
/// This class represents successful authentication state with login response data.
class AuthSuccess extends AuthState {
  final LoginResponse loginResponse;
  
  AuthSuccess({required this.loginResponse});
}
```

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [BLoC Library](https://bloclibrary.dev)
- [Dio HTTP Client](https://github.com/flutterchina/dio)
- [Flutter Best Practices](https://flutter.dev/docs/testing/best-practices)

## Version Control

Use semantic versioning in `pubspec.yaml`:
```yaml
version: 1.0.0+1
# major.minor.patch+buildNumber
```

## Contact & Support

For development questions, refer to the project documentation or contact the development team.
