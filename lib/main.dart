import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:gkmi_synergio_apps/config/localization.dart';
import 'package:gkmi_synergio_apps/config/theme.dart';
import 'package:gkmi_synergio_apps/data/services/biometric_service.dart';
import 'package:gkmi_synergio_apps/data/services/secure_storage_service.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/auth_bloc.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/registration_bloc.dart';
import 'package:gkmi_synergio_apps/presentation/pages/login_page.dart';
import 'package:gkmi_synergio_apps/presentation/pages/home_page.dart';
import 'package:gkmi_synergio_apps/presentation/pages/splash_page.dart';
import 'package:gkmi_synergio_apps/service_locator.dart';
import 'package:gkmi_synergio_apps/presentation/utils/event_bus.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Setup orientation to portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize service locator
  setupServiceLocator();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<AuthBloc>(),
        ),
        BlocProvider(
          create: (_) => getIt<RegistrationBloc>(),
        ),
      ],
      child: GestureDetector(
        onTap: () {
          // Dismiss keyboard when tapping outside text fields
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: MaterialApp(
          scaffoldMessengerKey: scaffoldMessengerKey,
          title: AppLocalization.get('app_title'),
          theme: AppTheme.lightTheme(),
          locale: AppLocalization.defaultLocale,
          supportedLocales: AppLocalization.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          debugShowCheckedModeBanner: false,
          home: const _AuthGate(),
        ),
      ),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate({Key? key}) : super(key: key);

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  bool _dispatched = false;
  bool _splashComplete = false;
  AuthState? _authState;
  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    // Start splash timer (2 seconds) and check for biometric
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _splashComplete = true;
        });
      }
    });
    _checkBiometricLogin();
  }

  Future<void> _checkBiometricLogin() async {
    final secureStorageService = getIt<SecureStorageService>();
    final biometricService = getIt<BiometricService>();
    final prefs = await SharedPreferences.getInstance();

    // Only check biometric if user has NO active session (logged out)
    final hasActiveSession = prefs.getBool('remember_me') ?? false;
    if (hasActiveSession) {
      // Don't auto-trigger if user has an active session
      return;
    }

    // Check if biometric is enabled
    final isEnabled = await secureStorageService.isBiometricEnabled();
    if (!isEnabled) {
      return;
    }

    // Check if biometric is available on device
    final isAvailable = await biometricService.isBiometricAvailable();
    if (!isAvailable) {
      return;
    }

    // Note: We don't auto-trigger biometric login after logout
    // Let the user manually click the "Login dengan Biometrik" button
    // This avoids issues with expired tokens and gives the user more control
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_dispatched) {
      context.read<AuthBloc>().add(CheckAuthStatusEvent());
      _dispatched = true;
      _subscription = AppEventBus.instance.tokenRefreshStream.listen((event) {
        final text = event.success
            ? (event.message ?? 'Session refreshed')
            : (event.message ?? 'Session expired, please login');
        scaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(text)),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        // Store auth state for navigation after splash
        if (state is AuthSuccess ||
            state is AuthInitial ||
            state is AuthError) {
          _authState = state;
        }
      },
      builder: (context, state) {
        // Show splash screen until minimum duration elapsed
        if (!_splashComplete) {
          return const SplashPage();
        }

        // After splash, navigate based on auth state
        if (_authState is AuthSuccess) {
          final authSuccess = _authState as AuthSuccess;
          return HomePage(
            userName: authSuccess.loginResponse.username,
            password: authSuccess.loginResponse.password,
            accessToken: authSuccess.loginResponse.accessToken,
            refreshToken: authSuccess.loginResponse.refreshToken,
            userId: authSuccess.loginResponse.userId,
            fullName: authSuccess.loginResponse.fullName,
            roleId: authSuccess.loginResponse.role?.id,
            roleSequence: authSuccess.loginResponse.role?.sequenceOrder,
          );
        }
        return const LoginPage();
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
