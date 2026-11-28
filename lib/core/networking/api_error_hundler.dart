import 'package:dio/dio.dart';

import 'api_error_model.dart';

/// Maps [DioException] / unknown errors into user-safe [ApiErrorModel]s.
abstract final class ApiErrorHandler {
  static ApiErrorModel handle(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        return ApiErrorModel.fromJson(data);
      }
      return ApiErrorModel(
        message: error.message ?? 'Network error',
        statusCode: error.response?.statusCode,
      );
    }
    return const ApiErrorModel(message: 'Unexpected error');
  }
}
