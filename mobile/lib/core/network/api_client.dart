import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import 'api_error.dart';
import 'json_types.dart';

final class ApiClient {
  ApiClient({required AppConfig config})
      : _dio = Dio(
          BaseOptions(
            baseUrl: config.apiBaseUrl,
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 12),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    if (config.enableHttpLogging && kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: false,
          logPrint: (obj) => debugPrint(obj.toString()),
        ),
      );
    }
  }

  final Dio _dio;

  String _localizedPath(String languageCode, String endpoint) {
    final cleanEndpoint = endpoint.startsWith('/') ? endpoint.substring(1) : endpoint;
    final withTrailingSlash = cleanEndpoint.endsWith('/') ? cleanEndpoint : '$cleanEndpoint/';
    return '/$languageCode/api/church/$withTrailingSlash';
  }

  Future<JsonMap> getJson({
    required String languageCode,
    required String endpoint,
    JsonMap? queryParameters,
  }) async {
    try {
      final response = await _dio.get<JsonMap>(
        _localizedPath(languageCode, endpoint),
        queryParameters: queryParameters,
        options: Options(headers: {'Accept-Language': languageCode}),
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<JsonMap> postJson({
    required String languageCode,
    required String endpoint,
    required JsonMap body,
  }) async {
    try {
      final response = await _dio.post<JsonMap>(
        _localizedPath(languageCode, endpoint),
        data: body,
        options: Options(headers: {'Accept-Language': languageCode}),
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}