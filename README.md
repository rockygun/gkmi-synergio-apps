# GKMI Synergio Mobile App

A modern Flutter application for the GKMI Synergio religious community organization. Built with a focus on accessibility for elderly users with friendly design and adjustable text sizing.

## Features

- **User Authentication**: Secure login and registration system
- **Registration Flow**: Multi-step registration with KTP verification
- **Bahasa Indonesia UI**: Complete Indonesian language support
- **Responsive Design**: Adaptive fonts and layouts for all screen sizes
- **Accessibility**: Large, friendly fonts suitable for elderly users
- **State Management**: Built with BLoC pattern for clean architecture
- **API Integration**: Full integration with GKMI Synergio API

## Tech Stack

- **Framework**: Flutter 3.0+
- **State Management**: BLoC (flutter_bloc)
- **API Client**: Dio
- **Local Storage**: Shared Preferences, SQLite
- **Image Handling**: Image Picker, Cached Network Image
- **Font Family**: Poppins (friendly and readable)
- **Color Scheme**: Green-based theme for GKMI branding

## Project Structure

```
lib/
├── config/                 # Configuration files
│   ├── localization.dart   # Indonesian translations
│   ├── text_styles.dart    # Responsive typography
│   └── theme.dart          # App color theme
├── data/
│   ├── models/             # API data models
│   └── services/           # API service
├── presentation/
│   ├── bloc/               # BLoC implementations
│   ├── pages/              # App screens
│   │   ├── login_page.dart
│   │   └── registration/
│   │       ├── ktp_upload_page.dart
│   │       ├── user_data_page.dart
│   │       └── credentials_page.dart
│   └── widgets/            # Reusable widgets
├── main.dart               # App entry point
└── service_locator.dart    # Dependency injection setup
```

## Orientation

The app is configured to **portrait mode only** on both Android and iOS for the best user experience.

### Android Configuration
- Set in `android/app/src/main/AndroidManifest.xml`: `android:screenOrientation="portrait"`

### iOS Configuration
- Set in `ios/Runner/Info.plist`: Only portrait orientation values

## Font Configuration

The app uses the **Poppins** font family in multiple weights:
- **Light (300)**: Secondary information
- **Regular (400)**: Body text
- **Medium (500)**: Body emphasis
- **SemiBold (600)**: Labels
- **Bold (700)**: Headings

All font sizes are **responsive and respect system text scaling** for maximum accessibility.

## Color Scheme

Based on GKMI Synergio branding (green theme):
- **Primary**: `#1B5E20` (Dark Green)
- **Primary Light**: `#4CAF50` (Light Green)
- **Secondary**: `#66BB6A` (Medium Green)
- **Surface**: `#FFFFFF` (White)
- **Background**: `#FAFAFA` (Off-white)

## API Configuration

The app connects to the GKMI Synergio API at `http://localhost:8080/api`

### Key Endpoints:
- **Login**: `POST /auth/login`
- **Register**: `POST /users/register`
- **Register with Data**: `POST /users/register-with-data`
- **Upload Image**: `POST /images/upload-temp`
- **Finalize Images**: `POST /images/finalize`
- **User Data**: `GET/PUT /user-data/:id`

## Registration Flow

The registration process is divided into three steps:

### Step 1: KTP Upload
- User captures or selects KTP (Indonesian ID) photo
- Image is temporarily uploaded to the server
- File ID is stored for later finalization

### Step 2: User Data Entry
- Full name
- Phone number
- Email address
- Gender
- Identity number (16 digits)
- Marital status
- Family position
- Job/Occupation
- Education level

### Step 3: Login Credentials
- Username (8-12 characters, lowercase + digits only)
- Password (8-16 characters, must include uppercase, lowercase, digit, and symbol)
- Confirm password

## Building and Running

### Prerequisites
- Flutter SDK 3.0+
- Dart SDK
- Android SDK (for Android build)
- Xcode (for iOS build)

### Installation

1. Clone the repository
2. Navigate to the project directory
3. Run `flutter pub get` to install dependencies
4. Configure the API base URL in `lib/data/services/api_service.dart` if needed

### Running the App

**Debug Mode:**
```bash
flutter run
```

**Release Mode (Android):**
```bash
flutter build apk
```

**Release Mode (iOS):**
```bash
flutter build ios
```

## Localization

All UI text is in Bahasa Indonesia. To add more languages, extend the `AppLocalization` class in `lib/config/localization.dart`.

## Accessibility Features

1. **Responsive Font Sizing**: Automatically adjusts based on device screen size and system settings
2. **High Contrast Colors**: Clear distinction between primary and secondary colors
3. **Friendly Design**: Rounded corners and generous spacing
4. **Large Touch Targets**: Buttons and interactive elements are sized for easy tapping
5. **Clear Labels**: All form fields have clear, descriptive labels

## State Management

The app uses the BLoC (Business Logic Component) pattern for clean separation of concerns:

- **AuthBloc**: Manages user authentication
- **RegistrationBloc**: Manages the registration flow

Each BLoC handles its own events and states, making the codebase maintainable and testable.

## Security Considerations

- Passwords are validated for strength requirements
- API calls include proper error handling
- Temporary image uploads are managed carefully
- Tokens should be stored securely (implementation needed)

## Future Enhancements

- [ ] Token refresh mechanism
- [ ] Secure token storage (using platform channels or secure_storage package)
- [ ] Offline support with local caching
- [ ] Push notifications
- [ ] User profile management
- [ ] Community features

## License

This project is proprietary to GKMI Synergio.

## Support

For technical issues or questions, please contact the development team.
