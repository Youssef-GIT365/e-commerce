import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/features/auth/data/repositories_impl/firebase_auth_repository_impl.dart';
import 'package:ecommerce_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:ecommerce_app/features/auth/presentation/manager/auth_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthDi {
  static void setup() {
    if (!getIt.isRegistered<AuthRepository>()) {
      getIt.registerLazySingleton<AuthRepository>(
        () => FirebaseAuthRepositoryImpl(
          getIt<FirebaseAuth>(),
          getIt<FirebaseFirestore>(),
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
