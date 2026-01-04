import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gkmi_synergio_apps/data/services/api_service.dart';
import 'package:gkmi_synergio_apps/data/models/master_data_models.dart';

// Events
abstract class RegistrationEvent {}

class LoadMasterDataEvent extends RegistrationEvent {}

class UploadKtpEvent extends RegistrationEvent {
  final String ktpImagePath;

  UploadKtpEvent({required this.ktpImagePath});
}

class DeleteKtpEvent extends RegistrationEvent {
  final String fileId;

  DeleteKtpEvent({required this.fileId});
}

class SaveUserDataEvent extends RegistrationEvent {
  final String name;
  final String phone;
  final String email;
  final String gender;
  final String identityNumber;
  final int maritalStatusId;
  final int familyPositionId;
  final int jobId;
  final int educationLevelId;

  SaveUserDataEvent({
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
}

class RegisterWithCredentialsEvent extends RegistrationEvent {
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

  RegisterWithCredentialsEvent({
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
}

class ClearRegistrationEvent extends RegistrationEvent {}

// States
abstract class RegistrationState {}

class RegistrationInitial extends RegistrationState {}

class MasterDataLoading extends RegistrationState {}

class MasterDataLoaded extends RegistrationState {
  final List<MasterJob> jobs;
  final List<MasterEducationLevel> educationLevels;
  final List<MasterMaritalStatus> maritalStatuses;
  final List<MasterFamilyPosition> familyPositions;

  MasterDataLoaded({
    required this.jobs,
    required this.educationLevels,
    required this.maritalStatuses,
    required this.familyPositions,
  });
}

class KtpUploading extends RegistrationState {}

class KtpUploaded extends RegistrationState {
  final String fileId;
  final String tempPath;

  KtpUploaded({required this.fileId, required this.tempPath});
}

class UserDataSaved extends RegistrationState {
  final String name;
  final String phone;
  final String email;
  final String gender;
  final String identityNumber;
  final int maritalStatusId;
  final int familyPositionId;
  final int jobId;
  final int educationLevelId;

  UserDataSaved({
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
}

class RegistrationLoading extends RegistrationState {}

class RegistrationSuccess extends RegistrationState {
  final String userId;
  final String accessToken;

  RegistrationSuccess({
    required this.userId,
    required this.accessToken,
  });
}

class RegistrationError extends RegistrationState {
  final String message;

  RegistrationError({required this.message});
}

// BLoC
class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
  final ApiService apiService;

  String? _ktpFileId;
  String? _ktpTempPath;
  String? _tempUserId;
  // Temporary field storage (reserved for future use in registration flow)

  RegistrationBloc({required this.apiService}) : super(RegistrationInitial()) {
    on<LoadMasterDataEvent>(_onLoadMasterData);
    on<UploadKtpEvent>(_onUploadKtp);
    on<DeleteKtpEvent>(_onDeleteKtp);
    on<SaveUserDataEvent>(_onSaveUserData);
    on<RegisterWithCredentialsEvent>(_onRegisterWithCredentials);
    on<ClearRegistrationEvent>(_onClearRegistration);
  }

  Future<void> _onLoadMasterData(
    LoadMasterDataEvent event,
    Emitter<RegistrationState> emit,
  ) async {
    emit(MasterDataLoading());
    try {
      final jobsData = await apiService.getMasterJobs();
      final educationLevelsData = await apiService.getMasterEducationLevels();
      final maritalStatusesData = await apiService.getMasterMaritalStatuses();
      final familyPositionsData = await apiService.getMasterFamilyPositions();

      final jobs = jobsData.map((json) => MasterJob.fromJson(json)).toList();
      final educationLevels = educationLevelsData.map((json) => MasterEducationLevel.fromJson(json)).toList();
      final maritalStatuses = maritalStatusesData.map((json) => MasterMaritalStatus.fromJson(json)).toList();
      final familyPositions = familyPositionsData.map((json) => MasterFamilyPosition.fromJson(json)).toList();

      emit(MasterDataLoaded(
        jobs: jobs,
        educationLevels: educationLevels,
        maritalStatuses: maritalStatuses,
        familyPositions: familyPositions,
      ));
    } on Exception catch (e) {
      emit(RegistrationError(message: e.toString()));
    }
  }

  Future<void> _onUploadKtp(
    UploadKtpEvent event,
    Emitter<RegistrationState> emit,
  ) async {
    emit(KtpUploading());
    try {
      final userId = _ensureTempUserId();
      final response = await apiService.uploadImageTemp(
        filePath: event.ktpImagePath,
        userId: userId,
      );
      if (response.fileId.isEmpty) {
        emit(RegistrationError(message: 'Gagal mengunggah KTP. Pastikan file terkirim.'));
        return;
      }

      // Prefer backend-provided temp path; fall back to generated URL using file_id.
      final resolvedTempPath = response.tempPath.isNotEmpty
          ? (response.tempPath.startsWith('http')
              ? response.tempPath
              : ApiService.baseUrl.replaceAll('/api', '') + response.tempPath)
          : '${ApiService.baseUrl}/images/temp/${response.fileId}';

      _ktpFileId = response.fileId;
      _ktpTempPath = resolvedTempPath;
      emit(KtpUploaded(fileId: response.fileId, tempPath: resolvedTempPath));
    } on Exception catch (e) {
      emit(RegistrationError(message: _getErrorMessage(e)));
    }
  }

  Future<void> _onDeleteKtp(
    DeleteKtpEvent event,
    Emitter<RegistrationState> emit,
  ) async {
    try {
      final deleteId = _resolveDeleteId(event.fileId);
      await apiService.deleteImageTemp(fileId: deleteId);
      _ktpFileId = null;
      _ktpTempPath = null;
      emit(RegistrationInitial());
    } on Exception catch (e) {
      emit(RegistrationError(message: _getErrorMessage(e)));
    }
  }

  String _resolveDeleteId(String fileId) {
    if (_ktpTempPath != null) {
      const marker = '/images/temp/';
      final idx = _ktpTempPath!.indexOf(marker);
      if (idx != -1) {
        final suffix = _ktpTempPath!.substring(idx + marker.length);
        if (suffix.isNotEmpty) {
          return suffix;
        }
      }
    }
    return fileId;
  }

  Future<void> _onSaveUserData(
    SaveUserDataEvent event,
    Emitter<RegistrationState> emit,
  ) async {
    try {
      emit(UserDataSaved(
        name: event.name,
        phone: event.phone,
        email: event.email,
        gender: event.gender,
        identityNumber: event.identityNumber,
        maritalStatusId: event.maritalStatusId,
        familyPositionId: event.familyPositionId,
        jobId: event.jobId,
        educationLevelId: event.educationLevelId,
      ));
    } on Exception catch (e) {
      emit(RegistrationError(message: _getErrorMessage(e)));
    }
  }

  Future<void> _onRegisterWithCredentials(
    RegisterWithCredentialsEvent event,
    Emitter<RegistrationState> emit,
  ) async {
    emit(RegistrationLoading());
    try {
      final response = await apiService.registerWithData(
        username: event.username,
        password: event.password,
        name: event.name,
        phone: event.phone,
        email: event.email,
        gender: event.gender,
        identityNumber: event.identityNumber,
        maritalStatusId: event.maritalStatusId,
        familyPositionId: event.familyPositionId,
        jobId: event.jobId,
        educationLevelId: event.educationLevelId,
      );

      // If KTP was uploaded, finalize it
      if (_ktpFileId != null) {
        try {
          await apiService.finalizeImages(fileIds: [_ktpFileId!]);
        } on Exception catch (e) {
          // Log error but don't fail registration
          print('Failed to finalize KTP image: $e');
        }
      }

      // TODO: Store tokens in secure storage
      emit(RegistrationSuccess(
        userId: response.userId,
        accessToken: response.accessToken,
      ));
    } on Exception catch (e) {
      emit(RegistrationError(message: _getErrorMessage(e)));
    }
  }

  Future<void> _onClearRegistration(
    ClearRegistrationEvent event,
    Emitter<RegistrationState> emit,
  ) async {
    // Delete KTP if uploaded
    if (_ktpFileId != null) {
      try {
        await apiService.deleteImageTemp(fileId: _ktpFileId!);
      } on Exception catch (e) {
        print('Failed to delete KTP: $e');
      }
    }

    // Clear all data
    _ktpFileId = null;
    _ktpTempPath = null;
    _tempUserId = null;

    emit(RegistrationInitial());
  }

  String _ensureTempUserId() {
    if (_tempUserId != null) return _tempUserId!;
    // Generate a provisional ID: temp-<timestamp>-<random4>
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = ((timestamp ^ timestamp.hashCode) & 0xFFFF) % 10000;
    _tempUserId = 'temp-$timestamp-$random';
    return _tempUserId!;
  }

  String _getErrorMessage(Exception e) {
    if (e is NetworkException) {
      return 'Gagal terhubung ke server. Periksa koneksi internet Anda.';
    } else if (e is TimeoutException) {
      return 'Koneksi timeout. Coba lagi.';
    } else if (e is ServerException) {
      return 'Terjadi kesalahan pada server. Coba lagi nanti.';
    }
    return 'Terjadi kesalahan yang tidak diketahui.';
  }
}
