import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:gkmi_synergio_apps/config/localization.dart';
import 'package:gkmi_synergio_apps/config/theme.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/auth_bloc.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/registration_bloc.dart';
import 'package:gkmi_synergio_apps/presentation/pages/login_page.dart';
import 'package:gkmi_synergio_apps/service_locator.dart';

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
      child: MaterialApp(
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
        home: const LoginPage(),
      ),
    );
  }
}
