import 'package:dio/dio.dart';

import '../models/api_health.dart';
import '../models/api_user.dart';
import 'api_client.dart';
import 'api_exception.dart';

class ApiService {
  final ApiClient _apiClient;

  ApiService(this._apiClient);

  Future<ApiHealth> checkHealth() async {
    try {
      final response = await _apiClient.dio.get<Map<String, dynamic>>('health');

      return ApiHealth.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on FormatException {
      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'Nieprawidłowa odpowiedź serwera.',
      );
    } on TypeError {
      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'Nieprawidłowy format danych z serwera.',
      );
    }
  }

  Future<ApiUser> getCurrentUser({String? token}) async {
    try {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        'me',
        options: token == null
            ? null
            : Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final data = response.data!['data'] as Map<String, dynamic>;

      return ApiUser.fromJson(data);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on FormatException {
      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'Nieprawidłowa odpowiedź serwera.',
      );
    } on TypeError {
      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'Nieprawidłowy format danych z serwera.',
      );
    }
  }

  Future<void> logout({String? token}) async {
    try {
      await _apiClient.dio.post<void>(
        'auth/logout',
        options: token == null
            ? null
            : Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
