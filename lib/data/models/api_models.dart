import 'package:gkmi_synergio_apps/data/services/encryption_service.dart';

/// API Models for Authentication and User Data

// Error Response Model
class ErrorResponse {
  final String error;
  final String reason;
  final String? details;
  final int? loginAttempts;
  final String? blockedUntil;
  final String? remainingTime;

  ErrorResponse({
    required this.error,
    required this.reason,
    this.details,
    this.loginAttempts,
    this.blockedUntil,
    this.remainingTime,
  });

  factory ErrorResponse.fromJson(Map<String, dynamic> json) {
    return ErrorResponse(
      error: json['error'] as String? ?? 'Unknown Error',
      reason: json['reason'] as String? ?? 'An unknown error occurred',
      details: json['details'] as String?,
      loginAttempts: json['login_attempts'] as int?,
      blockedUntil: json['blocked_until'] as String?,
      remainingTime: json['remaining_time'] as String?,
    );
  }
}

// Auth Models
class LoginRequest {
  final String username;
  final String password;

  LoginRequest({required this.username, required this.password});

  /// Convert to JSON with AES-256-GCM encrypted credentials
  Map<String, dynamic> toJson() {
    final encryptionService = EncryptionService();
    return {
      'username': encryptionService.encryptWithGcm(username),
      'password': encryptionService.encryptWithGcm(password),
    };
  }
}

class LoginResponse {
  final String accessToken;
  final String refreshToken;
  final String userId;
  final String username;
  final String password;
  final String fullName;
  final LoginUserRole? role;

  LoginResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.username,
    required this.password,
    required this.fullName,
    this.role,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    try {
      // Backend wraps auth payload under "data" key; fall back to root if absent
      final payload = (json['data'] as Map<String, dynamic>?) ?? json;

      final accessToken = payload['access_token'];
      final refreshToken = payload['refresh_token'];
      final userId = payload['user_id'];
      final username = payload['username'] ?? payload['user_name'];
      final userData = payload['user_data'] as Map<String, dynamic>?;
      final roleData = payload['role'] as Map<String, dynamic>?;

      if (accessToken == null || refreshToken == null || userId == null) {
        throw FormatException(
            'Invalid login response payload: Missing required fields');
      }

      return LoginResponse(
        accessToken: accessToken as String,
        refreshToken: refreshToken as String,
        userId: userId.toString(),
        username: (username ?? '').toString(),
        password: '', // Will be set by the API service during login
        fullName:
            userData?['full_name'] as String? ?? (username ?? '').toString(),
        role: roleData != null ? LoginUserRole.fromJson(roleData) : null,
      );
    } catch (e) {
      throw FormatException('Failed to parse login response: $e');
    }
  }
}

class LoginUserRole {
  final int id;
  final String role;
  final String? description;
  final int sequenceOrder;

  LoginUserRole({
    required this.id,
    required this.role,
    this.description,
    required this.sequenceOrder,
  });

  factory LoginUserRole.fromJson(Map<String, dynamic> json) {
    return LoginUserRole(
      id: json['id'] as int,
      role: json['role'] as String,
      description: json['description'] as String?,
      sequenceOrder: (json['sequence_order'] as num?)?.toInt() ?? 0,
    );
  }
}

class RegisterRequest {
  final String username;
  final String password;

  RegisterRequest({required this.username, required this.password});

  Map<String, dynamic> toJson() => {
        'username': username,
        'password': password,
      };
}

class RegisterResponse {
  final String userId;

  RegisterResponse({required this.userId});

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      userId: json['user_id'] as String,
    );
  }
}

class RegisterWithDataRequest {
  final String username;
  final String password;
  final String name;
  final String phone;
  final String email;
  final String gender;
  final String identityNumber;
  final int maritalStatusId;
  final int familyPositionId;
  final int jobId;
  final int educationLevelId;

  RegisterWithDataRequest({
    required this.username,
    required this.password,
    required this.name,
    required this.phone,
    required this.email,
    required this.gender,
    required this.identityNumber,
    required this.maritalStatusId,
    required this.familyPositionId,
    required this.jobId,
    required this.educationLevelId,
  });

  Map<String, dynamic> toJson() => {
        'username': username,
        'password': password,
        'name': name,
        'phone_number': phone,
        'email': email,
        'gender': gender,
        'identity_number': identityNumber,
        'marital_status_id': maritalStatusId,
        'family_position_id': familyPositionId,
        'job_id': jobId,
        'education_level_id': educationLevelId,
      };
}

class RegisterWithDataResponse {
  final String userId;
  final String accessToken;

  RegisterWithDataResponse({
    required this.userId,
    required this.accessToken,
  });

  factory RegisterWithDataResponse.fromJson(Map<String, dynamic> json) {
    return RegisterWithDataResponse(
      userId: (json['user_data_id'] ?? json['user_id']).toString(),
      accessToken: json['access_token'] as String,
    );
  }
}

// User Data Models
class UserData {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String gender;
  final String identityNumber;
  final String? job;
  final String? educationLevel;
  final String? maritalStatus;
  final String? familyPosition;

  UserData({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.gender,
    required this.identityNumber,
    this.job,
    this.educationLevel,
    this.maritalStatus,
    this.familyPosition,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      gender: json['gender'] as String? ?? '',
      identityNumber: json['identity'] as String? ??
          json['identity_number'] as String? ??
          '',
      job: json['job'] as String?,
      educationLevel:
          json['education'] as String? ?? json['education_level'] as String?,
      maritalStatus: json['marital_status'] as String?,
      familyPosition: json['family_position'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'gender': gender,
        'identity_number': identityNumber,
        'job': job,
        'education_level': educationLevel,
        'marital_status': maritalStatus,
        'family_position': familyPosition,
      };
}

// Image Upload Models
class ImageUploadResponse {
  final String fileId;
  final String tempPath;

  ImageUploadResponse({
    required this.fileId,
    required this.tempPath,
  });

  factory ImageUploadResponse.fromJson(Map<String, dynamic> json) {
    return ImageUploadResponse(
      fileId: (json['file_id'] as String?) ?? '',
      tempPath: (json['temp_path'] as String?) ?? '',
    );
  }
}

class ImageFinalizeRequest {
  final List<String> fileIds;

  ImageFinalizeRequest({required this.fileIds});

  Map<String, dynamic> toJson() => {
        'file_ids': fileIds,
      };
}

class ImageFinalizeResponse {
  final List<String> s3Urls;

  ImageFinalizeResponse({required this.s3Urls});

  factory ImageFinalizeResponse.fromJson(Map<String, dynamic> json) {
    return ImageFinalizeResponse(
      s3Urls: List<String>.from(json['s3_urls'] as List),
    );
  }
}

// Duplicate Field Check Models
class CheckDuplicateFieldsRequest {
  final String? phoneNumber;
  final String? email;
  final String? identityNumber;

  CheckDuplicateFieldsRequest({
    this.phoneNumber,
    this.email,
    this.identityNumber,
  });

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    if (phoneNumber != null) data['phone_number'] = phoneNumber;
    if (email != null) data['email'] = email;
    if (identityNumber != null) data['identity_number'] = identityNumber;
    return data;
  }
}

class CheckDuplicateFieldsResponse {
  final bool phoneNumberExists;
  final bool emailExists;
  final bool identityNumberExists;
  final String message;

  CheckDuplicateFieldsResponse({
    required this.phoneNumberExists,
    required this.emailExists,
    required this.identityNumberExists,
    required this.message,
  });

  factory CheckDuplicateFieldsResponse.fromJson(Map<String, dynamic> json) {
    return CheckDuplicateFieldsResponse(
      phoneNumberExists: json['phone_number_exists'] as bool? ?? false,
      emailExists: json['email_exists'] as bool? ?? false,
      identityNumberExists: json['identity_number_exists'] as bool? ?? false,
      message: json['message'] as String? ?? 'Data existence check completed',
    );
  }

  /// Check if any field already exists
  bool get hasDuplicates =>
      phoneNumberExists || emailExists || identityNumberExists;

  /// Get list of duplicate fields
  List<String> get duplicateFields {
    final fields = <String>[];
    if (phoneNumberExists) fields.add('phone_number');
    if (emailExists) fields.add('email');
    if (identityNumberExists) fields.add('identity_number');
    return fields;
  }
}
