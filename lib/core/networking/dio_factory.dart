import 'package:dio/dio.dart';

import '../helpers/constants.dart';

/// Factory for a configured [Dio] instance.
abstract final class DioFactory {
  static Dio create() {
    return Dio(
      BaseOptions(
        baseUrl: AppConstants.apiBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
      ),
    );
  }
}
