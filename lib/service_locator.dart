import 'package:get_it/get_it.dart';
import 'package:gkmi_synergio_apps/data/services/api_service.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/auth_bloc.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/registration_bloc.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  // API Service
  final apiService = ApiService();
  apiService.initialize();
  getIt.registerSingleton<ApiService>(apiService);

  // BLoCs
  getIt.registerSingleton<AuthBloc>(
    AuthBloc(apiService: getIt<ApiService>()),
  );
  getIt.registerSingleton<RegistrationBloc>(
    RegistrationBloc(apiService: getIt<ApiService>()),
  );
}
