import 'package:dio/dio.dart';

final class ApiError implements Exception {
  const ApiError({
    required this.code,
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
    this.isNetworkError = false,
  });

  final String code;
  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;
  final bool isNetworkError;

  factory ApiError.fromDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    if (data is Map<String, dynamic> && data['error'] is Map<String, dynamic>) {
      final errMap = data['error'] as Map<String, dynamic>;
      final rawFields = errMap['fields'];
      final parsedFields = <String, List<String>>{};

      if (rawFields is Map<String, dynamic>) {
        for (final entry in rawFields.entries) {
          final val = entry.value;
          if (val is List) {
            parsedFields[entry.key] = [for (final item in val) item.toString()];
          } else if (val != null) {
            parsedFields[entry.key] = [val.toString()];
          }
        }
      }

      return ApiError(
        code: (errMap['code'] as String?) ?? 'api_error',
        message: (errMap['message'] as String?) ?? 'Request failed.',
        statusCode: statusCode,
        fieldErrors: parsedFields,
      );
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.connectionError) {
      return const ApiError(
        code: 'network_error',
        message: 'Unable to reach the server. Please check your internet connection.',
        isNetworkError: true,
      );
    }

    return ApiError(
      code: 'unexpected_error',
      message: error.message ?? 'An unexpected error occurred.',
      statusCode: statusCode,
    );
  }

  @override
  String toString() => 'ApiError($code, status=$statusCode): $message';
}