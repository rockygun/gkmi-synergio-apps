import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gkmi_synergio_apps/config/localization.dart';
import 'package:gkmi_synergio_apps/config/text_styles.dart';
import 'package:gkmi_synergio_apps/config/theme.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/registration_bloc.dart';
import 'package:gkmi_synergio_apps/presentation/pages/registration/credentials_page.dart';
import 'package:gkmi_synergio_apps/presentation/widgets/common_widgets.dart';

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

  final Map<String, int> genderMap = {
    'Male': 1,
    'Female': 2,
    'Other': 3,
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

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _identityNumberController = TextEditingController();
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
    if (_nameController.text.isEmpty) {
      _showError(AppLocalization.get('field_required'));
      return false;
    }
    if (_nameController.text.length > 255) {
      _showError(AppLocalization.get('name_too_long'));
      return false;
    }
    if (_phoneController.text.isEmpty || _phoneController.text.length < 8) {
      _showError(AppLocalization.get('invalid_phone'));
      return false;
    }
    if (_emailController.text.isEmpty ||
        !_emailController.text.contains('@')) {
      _showError(AppLocalization.get('invalid_email'));
      return false;
    }
    if (_identityNumberController.text.length != 16) {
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

  void _handleContinue() {
    if (!_validateInputs()) return;

    context.read<RegistrationBloc>().add(
      SaveUserDataEvent(
        name: _nameController.text,
        phone: _phoneController.text,
        email: _emailController.text,
        gender: _selectedGender!,
        identityNumber: _identityNumberController.text,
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
      body: BlocListener<RegistrationBloc, RegistrationState>(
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
        child: SingleChildScrollView(
          padding:
              EdgeInsets.all(AppSpacing.getResponsivePadding(context)),
          child: Column(
            children: [
              SizedBox(height: AppSpacing.md),

              // Progress Indicator
              ProgressIndicatorStep(
                totalSteps: 3,
                currentStep: 2,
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
              ),
              SizedBox(height: AppSpacing.lg),

              CustomTextField(
                label: AppLocalization.get('phone'),
                hint: AppLocalization.get('phone'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: AppSpacing.lg),

              CustomTextField(
                label: AppLocalization.get('email'),
                hint: AppLocalization.get('email'),
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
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
                  DropdownMenuItem(
                    value: 'Other',
                    child: Text(AppLocalization.get('other')),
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
              ),
              SizedBox(height: AppSpacing.lg),

              DropdownField<int>(
                label: AppLocalization.get('marital_status'),
                value: _selectedMaritalStatus,
                items: [
                  DropdownMenuItem(
                    value: 1,
                    child: Text(AppLocalization.get('single')),
                  ),
                  DropdownMenuItem(
                    value: 2,
                    child: Text(AppLocalization.get('married')),
                  ),
                  DropdownMenuItem(
                    value: 3,
                    child: Text(AppLocalization.get('divorced')),
                  ),
                  DropdownMenuItem(
                    value: 4,
                    child: Text(AppLocalization.get('widowed')),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _selectedMaritalStatus = value);
                },
              ),
              SizedBox(height: AppSpacing.lg),

              DropdownField<int>(
                label: AppLocalization.get('family_position'),
                value: _selectedFamilyPosition,
                items: [
                  DropdownMenuItem(
                    value: 1,
                    child: Text(AppLocalization.get('father')),
                  ),
                  DropdownMenuItem(
                    value: 2,
                    child: Text(AppLocalization.get('mother')),
                  ),
                  DropdownMenuItem(
                    value: 3,
                    child: Text(AppLocalization.get('son')),
                  ),
                  DropdownMenuItem(
                    value: 4,
                    child: Text(AppLocalization.get('daughter')),
                  ),
                  DropdownMenuItem(
                    value: 5,
                    child: Text(AppLocalization.get('brother')),
                  ),
                  DropdownMenuItem(
                    value: 6,
                    child: Text(AppLocalization.get('sister')),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _selectedFamilyPosition = value);
                },
              ),
              SizedBox(height: AppSpacing.lg),

              DropdownField<int>(
                label: AppLocalization.get('job'),
                value: _selectedJob,
                items: [
                  DropdownMenuItem(
                    value: 1,
                    child: Text('Pegawai'),
                  ),
                  DropdownMenuItem(
                    value: 2,
                    child: Text('Pengusaha'),
                  ),
                  DropdownMenuItem(
                    value: 3,
                    child: Text('Pelajar'),
                  ),
                  DropdownMenuItem(
                    value: 4,
                    child: Text('Pensiunan'),
                  ),
                  DropdownMenuItem(
                    value: 5,
                    child: Text('Ibu Rumah Tangga'),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _selectedJob = value);
                },
              ),
              SizedBox(height: AppSpacing.lg),

              DropdownField<int>(
                label: AppLocalization.get('education_level'),
                value: _selectedEducationLevel,
                items: [
                  DropdownMenuItem(
                    value: 1,
                    child: Text(AppLocalization.get('elementary')),
                  ),
                  DropdownMenuItem(
                    value: 2,
                    child: Text(AppLocalization.get('junior_high')),
                  ),
                  DropdownMenuItem(
                    value: 3,
                    child: Text(AppLocalization.get('senior_high')),
                  ),
                  DropdownMenuItem(
                    value: 4,
                    child: Text(AppLocalization.get('diploma')),
                  ),
                  DropdownMenuItem(
                    value: 5,
                    child: Text(AppLocalization.get('bachelor')),
                  ),
                  DropdownMenuItem(
                    value: 6,
                    child: Text(AppLocalization.get('master')),
                  ),
                  DropdownMenuItem(
                    value: 7,
                    child: Text(AppLocalization.get('doctorate')),
                  ),
                ],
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
        ),
      ),
    );
  }
}
