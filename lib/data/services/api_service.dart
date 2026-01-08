import 'package:dio/dio.dart';
import 'package:gkmi_synergio_apps/data/models/api_models.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'package:gkmi_synergio_apps/presentation/utils/event_bus.dart';

class ApiService {
  final Dio _dio;
  // Use emulator host mapping so Android emulator can reach local backend
  static const String baseUrl = 'http://192.168.1.9:8080/api';

  ApiService({Dio? dio}) : _dio = dio ?? Dio();

  /// Initialize Dio with base configuration
  void initialize() {
    _dio.options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      contentType: 'application/json',
    );

    // Basic request/response logging for debugging API calls
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: print,
      ),
    );

    // Add interceptor for token management
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Attach access token if available and not already provided
          try {
            final prefs = await SharedPreferences.getInstance();
            final token = prefs.getString('access_token');
            if (token != null && (options.headers['Authorization'] == null)) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          } catch (_) {
            // ignore
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          // Refresh access token on 401 once
          if (error.response?.statusCode == 401 && !_isRefreshing && !_isRefreshEndpoint(error.requestOptions.path)) {
            try {
              final newToken = await _refreshAccessToken();
              if (newToken != null) {
                final opts = error.requestOptions;
                opts.headers['Authorization'] = 'Bearer $newToken';
                // retry original request
                final cloneResponse = await _dio.fetch(opts);
                return handler.resolve(cloneResponse);
              }
            } catch (_) {
              // fallthrough
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  bool _isRefreshEndpoint(String path) => path.contains('/auth/refresh');

  bool _isRefreshing = false;
  Future<String?>? _refreshFuture;

  Future<String?> _refreshAccessToken() async {
    if (_refreshFuture != null) return _refreshFuture;
    final completer = Completer<String?>();
    _refreshFuture = completer.future;
    _isRefreshing = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString('refresh_token');
      if (refreshToken == null) {
        completer.complete(null);
        return completer.future;
      }
      final payload = await refreshTokenApi(refreshToken: refreshToken);
      final newAccess = payload['access_token'] as String?;
      final newRefresh = payload['refresh_token'] as String?;
      if (newAccess != null) {
        await prefs.setString('access_token', newAccess);
      }
      if (newRefresh != null) {
        await prefs.setString('refresh_token', newRefresh);
      }
      // Also persist user info if provided
      final userId = payload['user_id'];
      if (userId != null) {
        await prefs.setString('user_id', userId.toString());
      }
      final username = payload['username'] as String?;
      if (username != null) {
        await prefs.setString('username', username);
      }
      final userData = payload['user_data'] as Map<String, dynamic>?;
      final fullName = userData != null ? userData['full_name'] as String? : null;
      if (fullName != null) {
        await prefs.setString('full_name', fullName);
      }
      final role = payload['role'] as Map<String, dynamic>?;
      if (role != null) {
        final roleId = role['id'];
        final roleSeq = role['sequence_order'];
        if (roleId is int) await prefs.setInt('role_id', roleId);
        if (roleSeq is int) await prefs.setInt('role_sequence', roleSeq);
      }
      completer.complete(newAccess);
      // Notify UI about refresh success (runtime)
      AppEventBus.instance.emitTokenRefresh(
        TokenRefreshEvent(success: true, fromStartup: false, message: 'Session refreshed'),
      );
    } on Exception {
      completer.complete(null);
      // Clear stored tokens if refresh failed
      await _clearStoredTokens();
      // Notify UI about refresh failure (runtime)
      AppEventBus.instance.emitTokenRefresh(
        TokenRefreshEvent(success: false, fromStartup: false, message: 'Session expired, please login'),
      );
    } finally {
      _isRefreshing = false;
      _refreshFuture = null;
    }
    return completer.future;
  }

  Future<void> _clearStoredTokens() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('remember_me');
      await prefs.remove('access_token');
      await prefs.remove('refresh_token');
      await prefs.remove('user_id');
      await prefs.remove('username');
      await prefs.remove('full_name');
      await prefs.remove('role_id');
      await prefs.remove('role_sequence');
    } catch (_) {}
  }

  /// Call refresh token endpoint and return the payload data
  Future<Map<String, dynamic>> refreshTokenApi({required String refreshToken}) async {
    try {
      final response = await _dio.post(
        '/auth/refresh',
        data: {
          'refresh_token': refreshToken,
        },
      );
      final data = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};
      // Accept either root or data-wrapped payloads
      final payload = (data['data'] as Map<String, dynamic>?) ?? data;
      if (payload['access_token'] == null) {
        throw const FormatException('Invalid refresh response');
      }
      return payload;
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Login with username and password
  Future<LoginResponse> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: LoginRequest(username: username, password: password).toJson(),
      );
      return LoginResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Register user with basic credentials only
  Future<RegisterResponse> register({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/users/register',
        data: RegisterRequest(username: username, password: password).toJson(),
      );
      return RegisterResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Register user with all data
  Future<RegisterWithDataResponse> registerWithData({
    required String username,
    required String password,
    required String name,
    required String phone,
    required String email,
    required String gender,
    required String identityNumber,
    required int maritalStatusId,
    required int familyPositionId,
    required int jobId,
    required int educationLevelId,
  }) async {
    try {
      final request = RegisterWithDataRequest(
        username: username,
        password: password,
        name: name,
        phone: phone,
        email: email,
        gender: gender,
        identityNumber: identityNumber,
        maritalStatusId: maritalStatusId,
        familyPositionId: familyPositionId,
        jobId: jobId,
        educationLevelId: educationLevelId,
      );

      final response = await _dio.post(
        '/users/register-with-data',
        data: request.toJson(),
      );
      return RegisterWithDataResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Upload image temporarily
  Future<ImageUploadResponse> uploadImageTemp({
    required String filePath,
    required String userId,
  }) async {
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          filePath,
          filename: p.basename(filePath),
        ),
        'user_id': userId,
        'type': 'identity_card',
      });

      final response = await _dio.post(
        '/images/upload-temp',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return ImageUploadResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Finalize uploaded images
  Future<ImageFinalizeResponse> finalizeImages({
    required List<String> fileIds,
  }) async {
    try {
      final request = ImageFinalizeRequest(fileIds: fileIds);
      final response = await _dio.post(
        '/images/finalize',
        data: request.toJson(),
      );
      return ImageFinalizeResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Delete temporary image
  Future<void> deleteImageTemp({required String fileId}) async {
    try {
      await _dio.delete('/images/temp/$fileId');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        // Retry once with just the folder (in case backend expects folder-only file_id)
        final folderOnly =
            fileId.contains('/') ? fileId.split('/').first : fileId;
        if (folderOnly != fileId) {
          try {
            await _dio.delete('/images/temp/$folderOnly');
            return;
          } on DioException catch (inner) {
            if (inner.response?.statusCode == 404) {
              // Ignore missing file/folder so UI can proceed
              return;
            }
            throw _handleDioException(inner);
          }
        }
        // Ignore missing file/folder so UI can proceed
        return;
      }
      throw _handleDioException(e);
    }
  }

  /// Get user data
  Future<UserData> getUserData({required String userId}) async {
    try {
      final response = await _dio.get('/user-data/$userId');
      return UserData.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Update user data
  Future<UserData> updateUserData({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await _dio.put(
        '/user-data/$userId',
        data: data,
      );
      return UserData.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Delete user data (soft delete)
  Future<void> deleteUserData({required String userId}) async {
    try {
      await _dio.delete('/user-data/$userId');
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Health check
  Future<Map<String, dynamic>> healthCheck() async {
    try {
      final response = await _dio.get('/health');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Logout current user (server-side token invalidation)
  Future<void> logout(String token) async {
    try {
      await _dio.post(
        '/auth/logout',
        options: Options(headers: {
          'Authorization': 'Bearer $token',
        }),
      );
    } on DioException catch (e) {
      // Even if logout fails, we'll proceed to clear client-side tokens
      // but still surface structured errors if needed by the caller
      throw _handleDioException(e);
    }
  }

  /// Get all master jobs
  Future<List<Map<String, dynamic>>> getMasterJobs() async {
    try {
      final response = await _dio.get('/master-jobs');
      return List<Map<String, dynamic>>.from(response.data as List);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Get all master education levels
  Future<List<Map<String, dynamic>>> getMasterEducationLevels() async {
    try {
      final response = await _dio.get('/master-education-levels');
      return List<Map<String, dynamic>>.from(response.data as List);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Get all master marital statuses
  Future<List<Map<String, dynamic>>> getMasterMaritalStatuses() async {
    try {
      final response = await _dio.get('/master-marital-statuses');
      return List<Map<String, dynamic>>.from(response.data as List);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Get all master family positions
  Future<List<Map<String, dynamic>>> getMasterFamilyPositions() async {
    try {
      final response = await _dio.get('/master-family-positions');
      return List<Map<String, dynamic>>.from(response.data as List);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Get all registered users (requires authentication)
  Future<Map<String, dynamic>> getAllUsers(String token) async {
    try {
      final response = await _dio.get(
        '/users',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Get user detail data by user ID
  Future<Map<String, dynamic>> getUserDetailData({
    required int userId,
    required String token,
  }) async {
    try {
      final response = await _dio.get(
        '/user-data/$userId',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Get available roles for assignment based on current user's role
  Future<List<Map<String, dynamic>>> getAvailableRoles({
    required int currentRoleId,
    required String token,
  }) async {
    try {
      final response = await _dio.get(
        '/roles/available',
        queryParameters: {'current_role_id': currentRoleId},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return List<Map<String, dynamic>>.from(response.data as List);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Assign role to a user
  Future<Map<String, dynamic>> assignRole({
    required int userId,
    required int roleId,
    required String token,
  }) async {
    try {
      final response = await _dio.post(
        '/users/$userId/assign-role',
        data: {'role_id': roleId},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Check if email, phone number, or identity number already exist
  /// At least one field is required
  Future<CheckDuplicateFieldsResponse> checkDuplicateFields({
    String? phoneNumber,
    String? email,
    String? identityNumber,
  }) async {
    try {
      if (phoneNumber == null && email == null && identityNumber == null) {
        throw ArgumentError(
            'At least one field is required for duplicate check');
      }

      final request = CheckDuplicateFieldsRequest(
        phoneNumber: phoneNumber,
        email: email,
        identityNumber: identityNumber,
      );

      final response = await _dio.post(
        '/api/users/check-data-existence',
        data: request.toJson(),
      );

      return CheckDuplicateFieldsResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Handle Dio exceptions and convert to custom exceptions
  Exception _handleDioException(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout) {
      return TimeoutException('Koneksi timeout');
    } else if (e.type == DioExceptionType.receiveTimeout) {
      return TimeoutException('Menerima timeout');
    } else if (e.type == DioExceptionType.badResponse) {
      // Try to parse structured error response
      try {
        final errorMap = e.response?.data as Map<String, dynamic>?;
        if (errorMap != null && errorMap.containsKey('error')) {
          final errorResponse = ErrorResponse.fromJson(errorMap);
          return ApiErrorException(
            error: errorResponse.error,
            reason: errorResponse.reason,
            details: errorResponse.details,
            statusCode: e.response?.statusCode,
          );
        }
      } on Exception {
        // Fall through to default handling
      }

      if (e.response?.statusCode == 401) {
        return UnauthorizedException('Tidak terautentikasi');
      } else if (e.response?.statusCode == 403) {
        return ForbiddenException('Akses ditolak');
      } else if (e.response?.statusCode == 404) {
        return NotFoundException('Tidak ditemukan');
      } else if (e.response?.statusCode == 500) {
        return ServerException('Kesalahan server');
      }
      return BadResponseException(
        'Kesalahan: ${e.response?.statusCode}',
        e.response?.statusCode,
      );
    } else if (e.type == DioExceptionType.connectionError) {
      return NetworkException('Gagal terhubung ke server');
    }
    return GenericException('Kesalahan: ${e.message}');
  }
}

// Custom Exceptions
class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);

  @override
  String toString() => message;
}

class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);

  @override
  String toString() => message;
}

class UnauthorizedException implements Exception {
  final String message;
  UnauthorizedException(this.message);

  @override
  String toString() => message;
}

class ForbiddenException implements Exception {
  final String message;
  ForbiddenException(this.message);

  @override
  String toString() => message;
}

class NotFoundException implements Exception {
  final String message;
  NotFoundException(this.message);

  @override
  String toString() => message;
}

class ServerException implements Exception {
  final String message;
  ServerException(this.message);

  @override
  String toString() => message;
}

class BadResponseException implements Exception {
  final String message;
  final int? statusCode;

  BadResponseException(this.message, this.statusCode);

  @override
  String toString() => message;
}

class GenericException implements Exception {
  final String message;
  GenericException(this.message);

  @override
  String toString() => message;
}

/// API Error with structured error response
class ApiErrorException implements Exception {
  final String error;
  final String reason;
  final String? details;
  final int? statusCode;

  ApiErrorException({
    required this.error,
    required this.reason,
    this.details,
    this.statusCode,
  });

  @override
  String toString() => reason;
}
