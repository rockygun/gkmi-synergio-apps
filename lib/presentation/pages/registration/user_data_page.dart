import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gkmi_synergio_apps/config/localization.dart';
import 'package:gkmi_synergio_apps/config/text_styles.dart';
import 'package:gkmi_synergio_apps/config/theme.dart';
import 'package:gkmi_synergio_apps/data/services/api_service.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/registration_bloc.dart';
import 'package:gkmi_synergio_apps/presentation/pages/registration/credentials_page.dart';
import 'package:gkmi_synergio_apps/presentation/widgets/common_widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class UserDataPage extends StatefulWidget {
  const UserDataPage({Key? key}) : super(key: key);

  @override
  State<UserDataPage> createState() => _UserDataPageState();
}

class _UserDataPageState extends State<UserDataPage> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _identityNumberController;

  String? _selectedGender;
  int? _selectedMaritalStatus;
  int? _selectedFamilyPosition;
  int? _selectedJob;
  int? _selectedEducationLevel;

  // Real-time validation error tracking
  String? _nameError;
  String? _phoneError;
  String? _emailError;
  String? _identityNumberError;

  // Duplicate field error tracking
  String? _phoneDuplicateError;
  String? _emailDuplicateError;
  String? _identityNumberDuplicateError;

  final Map<String, int> genderMap = {
    'Male': 1,
    'Female': 2,
  };

  final Map<String, int> maritalStatusMap = {
    'single': 1,
    'married': 2,
    'divorced': 3,
    'widowed': 4,
  };

  final Map<String, int> familyPositionMap = {
    'father': 1,
    'mother': 2,
    'son': 3,
    'daughter': 4,
    'brother': 5,
    'sister': 6,
  };

  final Map<String, int> jobMap = {
    'employee': 1,
    'entrepreneur': 2,
    'student': 3,
    'retired': 4,
    'housewife': 5,
  };

  final Map<String, int> educationLevelMap = {
    'elementary': 1,
    'junior_high': 2,
    'senior_high': 3,
    'diploma': 4,
    'bachelor': 5,
    'master': 6,
    'doctorate': 7,
  };

  // Profile image state
  final ImagePicker _imagePicker = ImagePicker();
  XFile? _profileImage;

  Future<void> _pickProfileFromCamera() async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (photo != null) {
        setState(() => _profileImage = photo);
      }
    } catch (e) {
      _showError('Gagal mengambil foto');
    }
  }

  Future<void> _pickProfileFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (image != null) {
        setState(() => _profileImage = image);
      }
    } catch (e) {
      _showError('Gagal memilih foto dari galeri');
    }
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _identityNumberController = TextEditingController();

    // Load master data when page initializes
    context.read<RegistrationBloc>().add(LoadMasterDataEvent());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _identityNumberController.dispose();
    super.dispose();
  }

  bool _validateInputs() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showError(AppLocalization.get('field_required'));
      return false;
    }
    if (name.length > 255) {
      _showError(AppLocalization.get('name_too_long'));
      return false;
    }
    // Validate Indonesian ID card name: letters, spaces, apostrophes, and periods only
    if (!RegExp(r"^[a-zA-Z\s.']+$").hasMatch(name)) {
      _showError(
          'Nama hanya boleh mengandung huruf, spasi, apostrof (\'), dan titik (.)');
      return false;
    }
    final phone = _phoneController.text.trim();
    if (phone.isEmpty || phone.length < 8) {
      _showError(AppLocalization.get('invalid_phone'));
      return false;
    }
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _showError(AppLocalization.get('invalid_email'));
      return false;
    }
    final identityNumber = _identityNumberController.text.trim();
    if (identityNumber.length != 16) {
      _showError(AppLocalization.get('invalid_identity_number'));
      return false;
    }
    if (_selectedGender == null ||
        _selectedMaritalStatus == null ||
        _selectedFamilyPosition == null ||
        _selectedJob == null ||
        _selectedEducationLevel == null) {
      _showError(AppLocalization.get('field_required'));
      return false;
    }
    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  // Real-time validation: Name field
  void _validateNameOnChange(String value) {
    setState(() {
      if (value.isEmpty) {
        _nameError = null; // Clear error when empty
      } else if (value.length > 255) {
        _nameError = 'Nama terlalu panjang (max 255 karakter)';
      } else if (!RegExp(r"^[a-zA-Z\s.']+$").hasMatch(value)) {
        _nameError =
            'Nama hanya boleh mengandung huruf, spasi, apostrof (\'), dan titik (.)';
      } else {
        _nameError = null;
      }
    });
  }

  // Real-time validation: Phone number field (max 15 digits)
  void _validatePhoneOnChange(String value) {
    setState(() {
      if (value.isEmpty) {
        _phoneError = null; // Clear error when empty
      } else if (value.length < 8) {
        _phoneError = 'Nomor telepon minimal 8 digit';
      } else if (value.length > 15) {
        _phoneError = 'Nomor telepon maksimal 15 digit';
      } else {
        _phoneError = null;
      }
    });
  }

  // Real-time validation: Email field
  void _validateEmailOnChange(String value) {
    setState(() {
      if (value.isEmpty) {
        _emailError = null; // Clear error when empty
      } else {
        // Validate email format: username@domain.extension
        final emailRegex =
            RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
        if (!emailRegex.hasMatch(value)) {
          _emailError = 'Format email tidak valid (contoh: user@domain.com)';
        } else {
          _emailError = null;
        }
      }
    });
  }

  // Real-time validation: Identity number field (KTP)
  void _validateIdentityNumberOnChange(String value) {
    setState(() {
      if (value.isEmpty) {
        _identityNumberError = null; // Clear error when empty
      } else if (value.length < 16) {
        _identityNumberError = 'KTP harus 16 digit (${value.length}/16)';
      } else if (value.length > 16) {
        _identityNumberError = 'KTP maksimal 16 digit';
      } else {
        _identityNumberError = null;
      }
    });
  }

  Future<bool> _checkDuplicateFields() async {
    try {
      final apiService = ApiService();
      apiService.initialize();

      final response = await apiService.checkDuplicateFields(
        phoneNumber: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        identityNumber: _identityNumberController.text.trim(),
      );

      setState(() {
        _phoneDuplicateError =
            response.phoneNumberExists ? 'Nomor telepon sudah terdaftar' : null;
        _emailDuplicateError =
            response.emailExists ? 'Email sudah terdaftar' : null;
        _identityNumberDuplicateError =
            response.identityNumberExists ? 'Nomor KTP sudah terdaftar' : null;
      });

      return !response.hasDuplicates;
    } catch (e) {
      // If API call fails, continue with registration
      // This is a public endpoint, so we can proceed even if it fails
      print('Duplicate field check failed: $e');
      return true;
    }
  }

  void _handleContinue() async {
    if (!_validateInputs()) return;

    // Check for duplicate fields
    final noDuplicates = await _checkDuplicateFields();
    if (!noDuplicates) {
      _showError('Beberapa data sudah terdaftar. Periksa kembali data Anda.');
      return;
    }

    context.read<RegistrationBloc>().add(
          SaveUserDataEvent(
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            email: _emailController.text.trim(),
            gender: _selectedGender!,
            identityNumber: _identityNumberController.text.trim(),
            maritalStatusId: _selectedMaritalStatus!,
            familyPositionId: _selectedFamilyPosition!,
            jobId: _selectedJob!,
            educationLevelId: _selectedEducationLevel!,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalization.get('registration_title')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocConsumer<RegistrationBloc, RegistrationState>(
        listener: (context, state) {
          if (state is UserDataSaved) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CredentialsPage(
                  name: state.name,
                  phone: state.phone,
                  email: state.email,
                  gender: state.gender,
                  identityNumber: state.identityNumber,
                  maritalStatusId: state.maritalStatusId,
                  familyPositionId: state.familyPositionId,
                  jobId: state.jobId,
                  educationLevelId: state.educationLevelId,
                ),
              ),
            );
          } else if (state is RegistrationError) {
            _showError(state.message);
          }
        },
        builder: (context, state) {
          // Show loading while fetching master data
          if (state is MasterDataLoading) {
            return Center(child: CircularProgressIndicator());
          }

          // Default to empty lists if master data not loaded yet
          final jobs = state is MasterDataLoaded ? state.jobs : [];
          final educationLevels =
              state is MasterDataLoaded ? state.educationLevels : [];
          final maritalStatuses =
              state is MasterDataLoaded ? state.maritalStatuses : [];
          final familyPositions =
              state is MasterDataLoaded ? state.familyPositions : [];

          return _buildForm(
              jobs, educationLevels, maritalStatuses, familyPositions);
        },
      ),
    );
  }

  Widget _buildForm(
    List<dynamic> jobs,
    List<dynamic> educationLevels,
    List<dynamic> maritalStatuses,
    List<dynamic> familyPositions,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(AppSpacing.getResponsivePadding(context)),
      child: Column(
        children: [
          SizedBox(height: AppSpacing.md),

          // Progress Indicator
          ProgressIndicatorStep(
            totalSteps: 3,
            currentStep: 2,
          ),
          SizedBox(height: AppSpacing.xl),

          // Profile Picture with default dummy avatar
          Column(
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.primaryLight,
                backgroundImage: _profileImage != null
                    ? Image.file(File(_profileImage!.path)).image
                    : null,
                child: _profileImage == null
                    ? Icon(Icons.person, size: 48, color: AppColors.white)
                    : null,
              ),
              SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickProfileFromCamera,
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Ambil Gambar'),
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickProfileFromGallery,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Ambil dari Gallery'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xl),

          // Header
          AppHeader(
            showBackButton: false,
            title: AppLocalization.get('user_data_title'),
            subtitle: AppLocalization.get('user_data_subtitle'),
          ),
          SizedBox(height: AppSpacing.xl),

          // Form Fields
          CustomTextField(
            label: AppLocalization.get('full_name'),
            hint: AppLocalization.get('full_name'),
            controller: _nameController,
            keyboardType: TextInputType.name,
            errorText: _nameError,
            onChanged: _validateNameOnChange,
          ),
          SizedBox(height: AppSpacing.lg),

          CustomTextField(
            label: AppLocalization.get('phone'),
            hint: AppLocalization.get('phone'),
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(15), // Max 15 digits for phone
            ],
            errorText: _phoneDuplicateError ?? _phoneError,
            onChanged: _validatePhoneOnChange,
          ),
          if (_phoneDuplicateError != null)
            Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm, left: AppSpacing.md),
              child: Row(
                children: [
                  Icon(Icons.warning, size: 16, color: AppColors.error),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      _phoneDuplicateError!,
                      style: AppTextStyles.bodySmall(context: context)
                          .copyWith(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: AppSpacing.lg),

          CustomTextField(
            label: AppLocalization.get('email'),
            hint: AppLocalization.get('email'),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            errorText: _emailDuplicateError ?? _emailError,
            onChanged: _validateEmailOnChange,
          ),
          if (_emailDuplicateError != null)
            Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm, left: AppSpacing.md),
              child: Row(
                children: [
                  Icon(Icons.warning, size: 16, color: AppColors.error),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      _emailDuplicateError!,
                      style: AppTextStyles.bodySmall(context: context)
                          .copyWith(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: AppSpacing.lg),

          DropdownField<String>(
            label: AppLocalization.get('gender'),
            value: _selectedGender,
            items: [
              DropdownMenuItem(
                value: 'Male',
                child: Text(AppLocalization.get('male')),
              ),
              DropdownMenuItem(
                value: 'Female',
                child: Text(AppLocalization.get('female')),
              ),
            ],
            onChanged: (value) {
              setState(() => _selectedGender = value);
            },
          ),
          SizedBox(height: AppSpacing.lg),

          CustomTextField(
            label: AppLocalization.get('identity_number'),
            hint: AppLocalization.get('identity_number'),
            controller: _identityNumberController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(16),
            ],
            errorText: _identityNumberDuplicateError ?? _identityNumberError,
            onChanged: _validateIdentityNumberOnChange,
          ),
          if (_identityNumberDuplicateError != null)
            Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm, left: AppSpacing.md),
              child: Row(
                children: [
                  Icon(Icons.warning, size: 16, color: AppColors.error),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      _identityNumberDuplicateError!,
                      style: AppTextStyles.bodySmall(context: context)
                          .copyWith(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: AppSpacing.lg),

          DropdownField<int>(
            label: AppLocalization.get('marital_status'),
            value: _selectedMaritalStatus,
            items: maritalStatuses.map((status) {
              return DropdownMenuItem<int>(
                value: status.id,
                child: Text(status.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _selectedMaritalStatus = value);
            },
          ),
          SizedBox(height: AppSpacing.lg),

          DropdownField<int>(
            label: AppLocalization.get('family_position'),
            value: _selectedFamilyPosition,
            items: familyPositions.map((position) {
              return DropdownMenuItem<int>(
                value: position.id,
                child: Text(position.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _selectedFamilyPosition = value);
            },
          ),
          SizedBox(height: AppSpacing.lg),

          DropdownField<int>(
            label: AppLocalization.get('job'),
            value: _selectedJob,
            items: jobs.map((job) {
              return DropdownMenuItem<int>(
                value: job.id,
                child: Text(job.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _selectedJob = value);
            },
          ),
          SizedBox(height: AppSpacing.lg),

          DropdownField<int>(
            label: AppLocalization.get('education_level'),
            value: _selectedEducationLevel,
            items: educationLevels.map((level) {
              return DropdownMenuItem<int>(
                value: level.id,
                child: Text(level.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _selectedEducationLevel = value);
            },
          ),
          SizedBox(height: AppSpacing.xl),

          // Continue Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _handleContinue,
              child: Text(AppLocalization.get('next')),
            ),
          ),
        ],
      ),
    );
  }
}
