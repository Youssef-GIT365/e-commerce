import 'package:dio/dio.dart';
import 'package:ecommerce_app/features/auth/domain/entities/sign_up_request.dart';

abstract class AuthDataSources {
  Future<Response> signIn({required String email, required String password});
  Future<Response> signUp(SignUpRequest data);
  Future<Response> forgotPassword({required String email});
}
