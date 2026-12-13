import 'package:dio/dio.dart';

import '../config/api_config.dart';
import 'token_storage.dart';

class ApiClient {
  late final Dio dio;

  ApiClient({Dio? dio, TokenStorage? tokenStorage})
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
            // Jawnie przekazany token ma pierwszeństwo.
            if (options.headers.containsKey('Authorization')) {
              handler.next(options);
              return;
            }

            final token = await tokenStorage.readToken();

            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            } else {
              options.headers.remove('Authorization');
            }

            handler.next(options);
          },
        ),
      );
    }
  }
}
