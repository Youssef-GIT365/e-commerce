import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/network/dio_api_client.dart';
import 'package:ecommerce_app/core/service/session_manager.dart';
import 'package:ecommerce_app/features/auth/data/data_source/remote_auth_data_source.dart';
import 'package:ecommerce_app/features/auth/data/repositpries_imp/auth_repositories_imp.dart';
import 'package:ecommerce_app/features/auth/domain/ues_cases/sign_inuse_cases.dart';
import 'package:ecommerce_app/features/auth/domain/ues_cases/sign_up_use_case.dart';
import 'package:ecommerce_app/features/auth/presentation/manager/auth_bloc.dart';

class AuthDi {
  static void setup() {
    getIt
      ..registerLazySingleton(
        () => RemoteAuthDataSource(
          getIt<DioApiClient>(),
        ),
      )
      ..registerLazySingleton(
        () => AuthRepositoriesImp(
          getIt<RemoteAuthDataSource>(),
          getIt<SessionManager>(),
        ),
      )
      ..registerLazySingleton(
        () => SignInUseCase(
          getIt<AuthRepositoriesImp>(),
        ),
      )
      ..registerLazySingleton(
        () => SignUpUseCase(
          getIt<AuthRepositoriesImp>(),
        ),
      )
      ..registerFactory(
        () => AuthBloc(
          signInUseCase: getIt<SignInUseCase>(),
          signUpUseCase: getIt<SignUpUseCase>(),
          authRepositories: getIt<AuthRepositoriesImp>(),
        ),
      );
  }
}
