import 'package:dio/dio.dart';
import 'package:ecommerce_app/features/auth/domain/entities/sign_up_request.dart';

abstract class AuthDataSources {
  Future<Response> signIn({required String email, required String password});
  Future<Response> signUp(SignUpRequest data);
  Future<Response> forgotPassword({required String email});
  Future<Response> verifyResetCode({required String resetCode});
  Future<Response> resetPassword({
    required String email,
    required String newPassword,
  });
  Future<Response> changePassword({
    required String currentPassword,
    required String password,
    required String rePassword,
  });
}
