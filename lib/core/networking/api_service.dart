import 'package:dio/dio.dart';

import 'api_constants.dart';

/// Thin Dio wrapper — reserved for optional future sync.
///
/// When sync ships, expand methods here
/// (or switch to Retrofit + `api_service.g.dart` codegen).
class ApiService {
  ApiService(this._dio);

  final Dio _dio;

  Future<Response<dynamic>> health() {
    return _dio.get<dynamic>(ApiConstants.health);
  }
}
