import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/auth/domain/repositories/auth_repositories.dart';

class SignInUseCase {

  /// Composition vs Inheritance
  ///

  final AuthRepositories _authRepositories;

  SignInUseCase(this._authRepositories);

  Future<ApiResult<bool>> execute(
    String email,
    String password,
  ) async {
    return await _authRepositories.signIn(email, password);
  }
}
