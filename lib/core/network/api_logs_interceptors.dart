import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiLogsInterceptor extends InterceptorsWrapper {
  static const String redactedValue = '***REDACTED***';

  static const Set<String> _sensitiveHeaderKeys = {
    'token',
    'authorization',
  };

  static const Set<String> _sensitiveBodyKeys = {
    'password',
    'repassword',
    'currentpassword',
    'newpassword',
  };

  @visibleForTesting
  static Map<String, dynamic> redactHeaders(Map<String, dynamic> headers) {
    return headers.map((key, value) {
      if (_sensitiveHeaderKeys.contains(key.toLowerCase())) {
        return MapEntry(key, redactedValue);
      }
      return MapEntry(key, value);
    });
  }

  @visibleForTesting
  static dynamic redactBody(dynamic body) {
    if (body is Map) {
      return body.map((key, value) {
        final keyStr = key.toString();
        if (_sensitiveBodyKeys.contains(keyStr.toLowerCase())) {
          return MapEntry(key, redactedValue);
        }
        return MapEntry(key, redactBody(value));
      });
    }
    if (body is List) {
      return body.map(redactBody).toList();
    }
    return body;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!kDebugMode) {
      handler.next(options);
      return;
    }

    log(
      "📡 ${options.method} Request: ${options.baseUrl}${options.path}",
      name: "API Logs",
    );

    log(
      "📝 Headers: ${redactHeaders(options.headers)}",
      name: "API Logs",
    );

    if (options.queryParameters.isNotEmpty) {
      log(
        "🔎 Query Parameters: ${options.queryParameters}",
        name: "API Logs",
      );
    }

    if (options.data != null) {
      log(
        "📦 Body: ${redactBody(options.data)}",
        name: "API Logs",
      );
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (!kDebugMode) {
      handler.next(response);
      return;
    }

    log(
      "✅ API Logs Success Response: ${response.requestOptions.path}",
      name: "API Logs",
    );

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (!kDebugMode) {
      handler.next(err);
      return;
    }

    log(
      "❌ API Logs Error [${err.response?.statusCode ?? err.type.name}]: ${err.requestOptions.path} -> ${redactBody(err.response?.data ?? err.message)}",
      name: "API Logs",
    );

    handler.next(err);
  }
}
