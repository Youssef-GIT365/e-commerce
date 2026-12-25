import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/network/api_interface.dart';
import 'package:ecommerce_app/core/network/end_points.dart';
import 'package:ecommerce_app/features/auth/data/data_source/auth_data_sources.dart';
import 'package:ecommerce_app/features/auth/domain/entities/sign_up_request.dart';

class RemoteAuthDataSource implements AuthDataSources {
  final ApiInterface _apiInterface;

  RemoteAuthDataSource(this._apiInterface);

  @override
  Future<Response> signIn({
    required String email,
    required String password,
  }) async {
    return await _apiInterface.post(
      EndPoints.signIn,
      body: {
        'email': email.trim(),
        'password': password,
      },
    );
  }

  @override
  Future<Response> signUp(SignUpRequest data) async {
    return await _apiInterface.post(
      EndPoints.signUp,
      body: data.toJson(),
    );
  }

  @override
  Future<Response> forgotPassword({required String email}) async {
    return await _apiInterface.post(
      EndPoints.forgotPasswords,
      body: {'email': email.trim()},
    );
  }

  @override
  Future<Response> verifyResetCode({required String resetCode}) async {
    return await _apiInterface.post(
      EndPoints.verifyResetCode,
      body: {'resetCode': resetCode.trim()},
    );
  }

  @override
  Future<Response> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    return await _apiInterface.put(
      EndPoints.resetPassword,
      body: {
        'email': email.trim(),
        'newPassword': newPassword,
      },
    );
  }

  @override
  Future<Response> changePassword({
    required String currentPassword,
    required String password,
    required String rePassword,
  }) async {
    return await _apiInterface.put(
      EndPoints.changeMyPassword,
      body: {
        'currentPassword': currentPassword,
        'password': password,
        'rePassword': rePassword,
      },
    );
  }
}
