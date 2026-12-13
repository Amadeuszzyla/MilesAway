class ApiUser {
  final int id;
  final String name;
  final String username;
  final String email;
  final String? bio;
  final bool isPublic;
  final DateTime createdAt;

  const ApiUser({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.bio,
    required this.isPublic,
    required this.createdAt,
  });

  factory ApiUser.fromJson(Map<String, dynamic> json) {
    return ApiUser(
      id: json['id'] as int,
      name: json['name'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      bio: json['bio'] as String?,
      isPublic: json['is_public'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
