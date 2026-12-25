import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/network/api_constants.dart';
import 'package:ecommerce_app/core/network/api_interface.dart';
import 'package:ecommerce_app/core/network/api_logs_interceptors.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';

class DioApiClient implements ApiInterface {
  final String? Function() _tokenProvider;
  final Future<void> Function()? _onUnauthorized;
  final Dio _dio;
  bool _handlingUnauthorized = false;

  static Dio _createDefaultDio() => Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseURL,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 15),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

  DioApiClient.secure(SecureSessionManager sessionManager, {Dio? dio})
      : _tokenProvider = (() => sessionManager.token),
        _onUnauthorized = sessionManager.handleUnauthorized,
        _dio = dio ?? _createDefaultDio() {
    _setupInterceptors();
  }

  DioApiClient.custom({
    required String? Function() tokenProvider,
    Future<void> Function()? onUnauthorized,
    Dio? dio,
  })  : _tokenProvider = tokenProvider,
        _onUnauthorized = onUnauthorized,
        _dio = dio ?? _createDefaultDio() {
    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.addAll([
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          final token = _tokenProvider();
          if (token != null && token.isNotEmpty) {
            options.headers['token'] = token;
          }
          return handler.next(options);
        },
        onResponse: (Response response, ResponseInterceptorHandler handler) {
          return handler.next(response);
        },
        onError: (DioException error, ErrorInterceptorHandler handler) async {
          final statusCode = error.response?.statusCode;
          final sentToken = error.requestOptions.headers['token'];
          final hadToken = sentToken is String && sentToken.isNotEmpty;

          if (statusCode == 401 &&
              hadToken &&
              _onUnauthorized != null &&
              !_handlingUnauthorized) {
            _handlingUnauthorized = true;
            try {
              await _onUnauthorized.call();
            } finally {
              _handlingUnauthorized = false;
            }
          }
          return handler.next(error);
        },
      ),
      ApiLogsInterceptor(),
    ]);
  }

  static String extractErrorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final errors = data['errors'];
        if (errors is Map<String, dynamic> && errors['msg'] != null) {
          return errors['msg'].toString();
        }
        if (data['message'] != null && data['message'].toString().isNotEmpty) {
          return data['message'].toString();
        }
      }
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Connection timed out. Please try again.';
        case DioExceptionType.connectionError:
          return 'No internet connection. Please check your network.';
        default:
          return error.message ?? 'Something went wrong. Please try again.';
      }
    }
    return 'Something went wrong. Please try again.';
  }

  @override
  Future<dynamic> delete(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dio.delete(
      endpoint,
      queryParameters: queryParameters,
    );
  }

  @override
  Future<dynamic> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dio.get(
      endpoint,
      queryParameters: queryParameters,
    );
  }

  @override
  Future<dynamic> patch(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? body,
  }) async {
    return await _dio.patch(
      endpoint,
      queryParameters: queryParameters,
      data: body,
    );
  }

  @override
  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? body,
  }) async {
    return await _dio.post(
      endpoint,
      queryParameters: queryParameters,
      data: body,
    );
  }

  @override
  Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? body,
  }) async {
    return await _dio.put(
      endpoint,
      queryParameters: queryParameters,
      data: body,
    );
  }
}
