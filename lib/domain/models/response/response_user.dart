class ResponseUser {
  final bool resp;
  final String message;
  final User user;

  ResponseUser({
    required this.resp,
    required this.message,
    required this.user,
  });

  factory ResponseUser.fromJson(Map<String, dynamic> json) {
    return ResponseUser(
      resp: json['resp'] ?? false, // Fallback to false if resp is null
      message:
          json['message'] ?? '', // Fallback to empty string if message is null
      user: User.fromJson(json['user'] ?? {}),
    );
  }
}

class User {
  final int id;
  final String fullName;
  final String email;
  final bool isVerified;
  final String createdAt;

  User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.isVerified,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0, // Fallback to 0 if id is null
      fullName: json['fullName'] ??
          'Unknown', // Fallback to 'Unknown' if fullName is null
      email: json['email'] ??
          'No Email', // Fallback to 'No Email' if email is null
      isVerified: json['is_verified'] ==
          1, // Assuming is_verified is an integer in the database
      createdAt: json['created_at'] ??
          '', // Fallback to empty string if created_at is null
    );
  }
}
