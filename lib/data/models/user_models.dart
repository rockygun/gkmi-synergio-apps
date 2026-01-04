/// User Management Models

class UserListResponse {
  final int count;
  final List<User> users;

  UserListResponse({
    required this.count,
    required this.users,
  });

  factory UserListResponse.fromJson(Map<String, dynamic> json) {
    return UserListResponse(
      count: json['count'] as int,
      users: (json['users'] as List)
          .map((user) => User.fromJson(user))
          .toList(),
    );
  }
}

class User {
  final int id;
  final String username;
  final bool status;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.username,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      status: json['status'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}
