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
      users:
          (json['users'] as List).map((user) => User.fromJson(user)).toList(),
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

class UserDetailData {
  final int id;
  final int loginCredentialsId;
  final int? jobId;
  final int? educationLevelId;
  final int? maritalStatusId;
  final int? familyPositionId;
  final String fullName;
  final String phoneNumber;
  final String? address;
  final DateTime? dateOfBirth;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserDetailData({
    required this.id,
    required this.loginCredentialsId,
    this.jobId,
    this.educationLevelId,
    this.maritalStatusId,
    this.familyPositionId,
    required this.fullName,
    required this.phoneNumber,
    this.address,
    this.dateOfBirth,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserDetailData.fromJson(Map<String, dynamic> json) {
    return UserDetailData(
      id: json['id'] as int,
      loginCredentialsId: json['login_credentials_id'] as int,
      jobId: json['job_id'] as int?,
      educationLevelId: json['education_level_id'] as int?,
      maritalStatusId: json['marital_status_id'] as int?,
      familyPositionId: json['family_position_id'] as int?,
      fullName: json['full_name'] as String,
      phoneNumber: json['phone_number'] as String,
      address: json['address'] as String?,
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.parse(json['date_of_birth'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

class RoleData {
  final int id;
  final String role;
  final String? description;
  final int sequenceOrder;

  RoleData({
    required this.id,
    required this.role,
    this.description,
    required this.sequenceOrder,
  });

  factory RoleData.fromJson(Map<String, dynamic> json) {
    return RoleData(
      id: json['id'] as int,
      role: json['role'] as String,
      description: json['description'] as String?,
      sequenceOrder: json['sequence_order'] as int,
    );
  }
}

class AssignRoleRequest {
  final int roleId;

  AssignRoleRequest({required this.roleId});

  Map<String, dynamic> toJson() => {
        'role_id': roleId,
      };
}
