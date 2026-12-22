import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/network/dio_api_client.dart';
import 'package:ecommerce_app/core/service/session_manager.dart';
import 'package:ecommerce_app/features/auth/data/data_source/auth_data_sources.dart';
import 'package:ecommerce_app/features/auth/domain/entities/sign_up_request.dart';
import 'package:ecommerce_app/features/auth/domain/repositories/auth_repositories.dart';

class AuthRepositoriesImp implements AuthRepositories {
  final AuthDataSources _authDataSources;
  final SessionManager _sessionManager;

  AuthRepositoriesImp(this._authDataSources, this._sessionManager);

  @override
  Future<ApiResult<bool>> signIn(String email, String password) async {
    try {
      final response = await _authDataSources.signIn(
        email: email,
        password: password,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final token = data['token']?.toString() ?? '';
          final user = data['user'];
          final name = user is Map<String, dynamic>
              ? user['name']?.toString()
              : null;
          final userEmail = user is Map<String, dynamic>
              ? user['email']?.toString()
              : email;
          if (token.isNotEmpty) {
            await _sessionManager.saveSession(
              token: token,
              name: name,
              email: userEmail,
            );
          }
        }
        return ApiResult.success(data: true);
      } else {
        final msg = response.data is Map<String, dynamic>
            ? response.data["message"]?.toString()
            : null;
        return ApiResult.failure(
          exception: ServerFailure(
            message: msg ?? 'Sign in failed. Please try again.',
            statusCode: '${response.statusCode}',
          ),
        );
      }
    } on DioException catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          message: DioApiClient.extractErrorMessage(e),
          statusCode: '${e.response?.statusCode ?? 0}',
        ),
      );
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          message: 'Unexpected error occurred. Please try again.',
          statusCode: '0',
        ),
      );
    }
  }

  @override
  Future<ApiResult<bool>> signUp(SignUpRequest data) async {
    try {
      final response = await _authDataSources.signUp(data);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = response.data;
        if (body is Map<String, dynamic>) {
          final token = body['token']?.toString() ?? '';
          final user = body['user'];
          final name = user is Map<String, dynamic>
              ? user['name']?.toString()
              : data.name;
          final userEmail = user is Map<String, dynamic>
              ? user['email']?.toString()
              : data.email;
          if (token.isNotEmpty) {
            await _sessionManager.saveSession(
              token: token,
              name: name,
              email: userEmail,
              phone: data.phone,
            );
          }
        }
        return ApiResult.success(data: true);
      } else {
        final msg = response.data is Map<String, dynamic>
            ? response.data["message"]?.toString()
            : null;
        return ApiResult.failure(
          exception: ServerFailure(
            statusCode: response.statusCode.toString(),
            message: msg ?? 'Registration failed. Please try again.',
          ),
        );
      }
    } on DioException catch (error) {
      return ApiResult.failure(
        exception: ServerFailure(
          message: DioApiClient.extractErrorMessage(error),
          statusCode: '${error.response?.statusCode ?? 0}',
        ),
      );
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          message: 'Unexpected error occurred. Please try again.',
          statusCode: '0',
        ),
      );
    }
  }

  @override
  Future<ApiResult<String>> forgotPassword(String email) async {
    try {
      final response = await _authDataSources.forgotPassword(email: email);
      if (response.statusCode == 200) {
        final msg = response.data is Map<String, dynamic>
            ? (response.data['message']?.toString() ??
                'Reset code sent to your email')
            : 'Reset code sent to your email';
        return ApiResult.success(data: msg);
      }
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '${response.statusCode}',
          message: 'Failed to send reset code.',
        ),
      );
    } on DioException catch (error) {
      return ApiResult.failure(
        exception: ServerFailure(
          message: DioApiClient.extractErrorMessage(error),
          statusCode: '${error.response?.statusCode ?? 0}',
        ),
      );
    }
  }
}
