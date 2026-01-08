import 'package:get_it/get_it.dart';
import 'package:gkmi_synergio_apps/data/services/api_service.dart';
import 'package:gkmi_synergio_apps/data/services/biometric_service.dart';
import 'package:gkmi_synergio_apps/data/services/secure_storage_service.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/auth_bloc.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/registration_bloc.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  // Services
  final apiService = ApiService();
  apiService.initialize();
  getIt.registerSingleton<ApiService>(apiService);

  getIt.registerSingleton<BiometricService>(BiometricService());
  getIt.registerSingleton<SecureStorageService>(SecureStorageService());

  // BLoCs
  getIt.registerSingleton<AuthBloc>(
    AuthBloc(
      apiService: getIt<ApiService>(),
      biometricService: getIt<BiometricService>(),
      secureStorageService: getIt<SecureStorageService>(),
    ),
  );
  getIt.registerSingleton<RegistrationBloc>(
    RegistrationBloc(apiService: getIt<ApiService>()),
  );
}
