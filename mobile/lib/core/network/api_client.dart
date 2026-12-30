import 'package:dio/dio.dart';

import '../config/api_config.dart';
import 'token_storage.dart';

class ApiClient {
  late final Dio dio;
  void Function(String? usedToken)? onUnauthorized;

  ApiClient({Dio? dio, TokenStorage? tokenStorage, this.onUnauthorized})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: ApiConfig.baseUrl,
              connectTimeout: ApiConfig.connectTimeout,
              sendTimeout: ApiConfig.sendTimeout,
              receiveTimeout: ApiConfig.receiveTimeout,
              headers: ApiConfig.defaultHeaders,
            ),
          ) {
    if (tokenStorage != null) {
      this.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            if (options.headers.containsKey('Authorization')) {
              handler.next(options);
              return;
            }

            if (options.extra['isPublic'] == true ||
                options.path.endsWith('health')) {
              handler.next(options);
              return;
            }

            try {
              final token = await tokenStorage.readToken();

              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              } else {
                options.headers.remove('Authorization');
              }

              handler.next(options);
            } catch (error) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  error: error,
                  type: DioExceptionType.unknown,
                ),
              );
            }
          },
          onError: (error, handler) async {
            if (error.response?.statusCode == 401) {
              final requestOptions = error.requestOptions;
              final path = requestOptions.path;
              final isHealth = path == 'health' || path.endsWith('/health');
              final isLogout =
                  path == 'auth/logout' || path.endsWith('/auth/logout');

              if (!isHealth && !isLogout) {
                final authHeader =
                    requestOptions.headers['Authorization'] as String?;

                String? usedToken;

                if (authHeader != null && authHeader.startsWith('Bearer ')) {
                  usedToken = authHeader.substring(7);
                }
                onUnauthorized?.call(usedToken);
              }
            }
            handler.next(error);
          },
        ),
      );
    }
  }
}
