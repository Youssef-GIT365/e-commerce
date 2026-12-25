import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/network/api_interface.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/features/auth/data/data_source/auth_data_sources.dart';
import 'package:ecommerce_app/features/auth/data/data_source/remote_auth_data_source.dart';
import 'package:ecommerce_app/features/auth/data/repositories_impl/auth_repository_impl.dart';
import 'package:ecommerce_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:ecommerce_app/features/auth/presentation/manager/auth_bloc.dart';

class AuthDi {
  static void setup() {
    if (!getIt.isRegistered<AuthDataSources>()) {
      getIt.registerLazySingleton<AuthDataSources>(
        () => RemoteAuthDataSource(getIt<ApiInterface>()),
      );
    }

    if (!getIt.isRegistered<AuthRepository>()) {
      getIt.registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(
          getIt<AuthDataSources>(),
          getIt<SecureSessionManager>(),
        ),
      );
    }

    if (!getIt.isRegistered<AuthBloc>()) {
      getIt.registerFactory<AuthBloc>(
        () => AuthBloc(authRepository: getIt<AuthRepository>()),
      );
    }
  }
}
