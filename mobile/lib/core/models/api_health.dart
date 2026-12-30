class ApiHealth {
  final String status;
  final DateTime timestamp;

  const ApiHealth({required this.status, required this.timestamp});

  factory ApiHealth.fromJson(Map<String, dynamic> json) {
    return ApiHealth(
      status: json['status'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
