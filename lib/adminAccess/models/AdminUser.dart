class AdminUser {
  final int id;
  final String username;
  final String role;
  final String token;

  AdminUser(
      {required this.id,
      required this.username,
      required this.role,
      required this.token});

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
        id: json['id'],
        username: json['username'],
        role: json['role'],
        token: json['token']);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'username': username, 'role': role, 'token': token};
  }
}
