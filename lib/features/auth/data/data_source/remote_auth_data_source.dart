import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/network/api_interface.dart';
import 'package:ecommerce_app/core/network/end_points.dart';
import 'package:ecommerce_app/features/auth/data/data_source/auth_data_sources.dart';
import 'package:ecommerce_app/features/auth/domain/entities/sign_up_request.dart';

class RemoteAuthDataSource implements AuthDataSources {
  final ApiInterface _apiInterface;

  RemoteAuthDataSource(this._apiInterface);

  @override
  Future<Response> signIn(
      {required String email, required String password}) async {
    return await _apiInterface.post(
      EndPoints.signIn,
      body: {
        "email": email.trim(),
        "password": password,
      },
    );
  }

  @override
  Future<Response<dynamic>> signUp(SignUpRequest data) async {
    return await _apiInterface.post(
      EndPoints.signUp,
      body: data.toJson(),
    );
  }

  @override
  Future<Response<dynamic>> forgotPassword({required String email}) async {
    return await _apiInterface.post(
      EndPoints.forgotPasswords,
      body: {
        "email": email.trim(),
      },
    );
  }
}
