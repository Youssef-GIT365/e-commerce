import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/auth/domain/entities/sign_up_request.dart';

abstract class AuthRepositories {
  Future<ApiResult<bool>> signIn(String email, String password);
  Future<ApiResult<bool>> signUp(SignUpRequest data);
  Future<ApiResult<String>> forgotPassword(String email);
}
