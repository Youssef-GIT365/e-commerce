import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/auth/domain/entities/sign_up_request.dart';

abstract class AuthRepository {
  Future<ApiResult<bool>> signIn(String email, String password);
  Future<ApiResult<bool>> signUp(SignUpRequest data);
  Future<ApiResult<String>> forgotPassword(String email);
  Future<ApiResult<bool>> verifyResetCode(String resetCode);
  Future<ApiResult<bool>> resetPassword({
    required String email,
    required String newPassword,
  });
  Future<ApiResult<bool>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String rePassword,
  });
}
