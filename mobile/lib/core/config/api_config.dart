class ApiConfig {
  static String get baseUrl {
    const rawUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://10.0.2.2:8000/api/v1/',
    );

    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) {
      return 'http://10.0.2.2:8000/api/v1/';
    }

    return trimmed.endsWith('/') ? trimmed : '$trimmed/';
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static const Map<String, String> defaultHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };
}
