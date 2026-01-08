import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gkmi_synergio_apps/config/localization.dart';
import 'package:gkmi_synergio_apps/config/text_styles.dart';
import 'package:gkmi_synergio_apps/config/theme.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/registration_bloc.dart';
import 'package:gkmi_synergio_apps/presentation/pages/home_page.dart';
import 'package:gkmi_synergio_apps/presentation/pages/login_page.dart';
import 'package:gkmi_synergio_apps/presentation/widgets/common_widgets.dart';

/// Custom formatter to block spaces from input
class NoSpaceFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Remove spaces from the new value
    String newText = newValue.text.replaceAll(' ', '');
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.fromPosition(
        TextPosition(offset: newText.length),
      ),
    );
  }
}

class CredentialsPage extends StatefulWidget {
  final String name;
  final String phone;
  final String email;
  final String gender;
  final String identityNumber;
  final int maritalStatusId;
  final int familyPositionId;
  final int jobId;
  final int educationLevelId;

  const CredentialsPage({
    Key? key,
    required this.name,
    required this.phone,
    required this.email,
    required this.gender,
    required this.identityNumber,
    required this.maritalStatusId,
    required this.familyPositionId,
    required this.jobId,
    required this.educationLevelId,
  }) : super(key: key);

  @override
  State<CredentialsPage> createState() => _CredentialsPageState();
}

class _CredentialsPageState extends State<CredentialsPage> {
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Real-time validation criteria tracking
  bool _usernameHasValidLength = false; // 6-12 characters
  bool _usernameHasMinNumber = false; // At least 1 digit

  bool _passwordHasValidLength = false; // 8-15 characters
  bool _passwordHasMinNumber = false; // At least 1 digit
  bool _passwordHasUppercase = false; // At least 1 uppercase letter
  bool _passwordHasSpecialChar = false; // At least 1 special character

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _validateInputs() {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (username.isEmpty) {
      _showError(AppLocalization.get('field_required'));
      return false;
    }

    // Username must be 6-12 characters
    if (username.length < 6 || username.length > 12) {
      _showError('Username harus terdiri dari 6-12 karakter');
      return false;
    }
    // Username must have at least 1 digit
    if (!RegExp(r'[0-9]').hasMatch(username)) {
      _showError('Username harus terdapat minimal 1 angka');
      return false;
    }

    if (password.isEmpty) {
      _showError(AppLocalization.get('field_required'));
      return false;
    }

    // Password must be 8-15 characters
    if (password.length < 8 || password.length > 15) {
      _showError('Kata sandi harus terdiri dari 8-15 karakter');
      return false;
    }
    // Password must have at least 1 digit
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      _showError('Kata sandi harus terdapat minimal 1 angka');
      return false;
    }
    // Password must have at least 1 uppercase letter
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      _showError('Kata sandi harus terdapat minimal 1 huruf kapital');
      return false;
    }
    // Password must have at least 1 special character
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
      _showError('Kata sandi harus terdapat minimal 1 simbol');
      return false;
    }

    if (confirmPassword.isEmpty) {
      _showError(AppLocalization.get('field_required'));
      return false;
    }

    if (password != confirmPassword) {
      _showError(AppLocalization.get('password_mismatch'));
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

  // Widget for criteria checklist
  Widget _buildCriteriaItem(String label, bool isMet) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isMet ? AppColors.success : AppColors.border,
            size: 20,
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.bodySmall(context: context).copyWith(
                color: isMet ? AppColors.success : AppColors.mediumGray,
                decoration: isMet ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget for username criteria checklist
  Widget _buildUsernameCriteria() {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withOpacity(0.08),
        border: Border.all(color: AppColors.primaryLight.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kriteria Username:',
            style: AppTextStyles.labelSmall(context: context),
          ),
          SizedBox(height: AppSpacing.sm),
          _buildCriteriaItem(
              'Terdiri dari 6-12 karakter', _usernameHasValidLength),
          _buildCriteriaItem('Terdapat minimal 1 angka', _usernameHasMinNumber),
        ],
      ),
    );
  }

  // Widget for password criteria checklist
  Widget _buildPasswordCriteria() {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withOpacity(0.08),
        border: Border.all(color: AppColors.primaryLight.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kriteria Kata Sandi:',
            style: AppTextStyles.labelSmall(context: context),
          ),
          SizedBox(height: AppSpacing.sm),
          _buildCriteriaItem(
              'Terdiri dari 8-15 karakter', _passwordHasValidLength),
          _buildCriteriaItem('Terdapat minimal 1 angka', _passwordHasMinNumber),
          _buildCriteriaItem(
              'Terdapat minimal 1 huruf kapital', _passwordHasUppercase),
          _buildCriteriaItem(
              'Terdapat minimal 1 simbol', _passwordHasSpecialChar),
        ],
      ),
    );
  }

  // Real-time validation: Username criteria tracking
  void _validateUsernameOnChange(String value) {
    setState(() {
      // Username 6-12 characters
      _usernameHasValidLength = value.length >= 6 && value.length <= 12;
      // Username must have at least 1 digit
      _usernameHasMinNumber = RegExp(r'[0-9]').hasMatch(value);
    });
  }

  // Real-time validation: Password criteria tracking
  void _validatePasswordOnChange(String value) {
    setState(() {
      // Password 8-15 characters
      _passwordHasValidLength = value.length >= 8 && value.length <= 15;
      // Password must have at least 1 digit
      _passwordHasMinNumber = RegExp(r'[0-9]').hasMatch(value);
      // Password must have at least 1 uppercase letter
      _passwordHasUppercase = RegExp(r'[A-Z]').hasMatch(value);
      // Password must have at least 1 special character
      _passwordHasSpecialChar =
          RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value);
    });
  }

  void _handleRegister() {
    if (!_validateInputs()) return;

    context.read<RegistrationBloc>().add(
          RegisterWithCredentialsEvent(
            username: _usernameController.text.trim(),
            password: _passwordController.text.trim(),
            name: widget.name,
            phone: widget.phone,
            email: widget.email,
            gender: widget.gender,
            identityNumber: widget.identityNumber,
            maritalStatusId: widget.maritalStatusId,
            familyPositionId: widget.familyPositionId,
            jobId: widget.jobId,
            educationLevelId: widget.educationLevelId,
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
          if (state is RegistrationSuccess) {
            // Show success message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalization.get('registration_complete')),
                backgroundColor: AppColors.success,
              ),
            );

            // Navigate to home page with access token
            Future.delayed(const Duration(seconds: 1), () {
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (_) => HomePage(
                      userName: widget.name,
                      password: _passwordController.text,
                      accessToken: state.accessToken,
                      refreshToken: '', // Not available after registration
                      userId: state.userId,
                      fullName: widget.name,
                    ),
                  ),
                  (route) => false,
                );
              }
            });
          } else if (state is RegistrationError) {
            _showError(state.message);
          }
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.getResponsivePadding(context)),
          child: Column(
            children: [
              SizedBox(height: AppSpacing.md),

              // Progress Indicator
              ProgressIndicatorStep(
                totalSteps: 3,
                currentStep: 3,
              ),
              SizedBox(height: AppSpacing.xl),

              // Header
              AppHeader(
                showBackButton: false,
                title: AppLocalization.get('credentials_title'),
                subtitle: AppLocalization.get('credentials_subtitle'),
              ),
              SizedBox(height: AppSpacing.xl),

              // Username Field
              CustomTextField(
                label: AppLocalization.get('new_username'),
                hint: AppLocalization.get('new_username'),
                controller: _usernameController,
                keyboardType: TextInputType.text,
                inputFormatters: [
                  NoSpaceFormatter(),
                ],
                onChanged: _validateUsernameOnChange,
              ),
              SizedBox(height: AppSpacing.sm),
              _buildUsernameCriteria(),
              SizedBox(height: AppSpacing.lg),

              // Password Field
              CustomTextField(
                label: AppLocalization.get('new_password'),
                hint: AppLocalization.get('new_password'),
                controller: _passwordController,
                obscureText: _obscurePassword,
                inputFormatters: [
                  NoSpaceFormatter(),
                ],
                onChanged: _validatePasswordOnChange,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              _buildPasswordCriteria(),
              SizedBox(height: AppSpacing.lg),

              // Confirm Password Field
              CustomTextField(
                label: AppLocalization.get('confirm_password'),
                hint: AppLocalization.get('confirm_password'),
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onPressed: () {
                    setState(() =>
                        _obscureConfirmPassword = !_obscureConfirmPassword);
                  },
                ),
              ),
              SizedBox(height: AppSpacing.xl),

              // Register Button
              BlocBuilder<RegistrationBloc, RegistrationState>(
                builder: (context, state) {
                  final isLoading = state is RegistrationLoading;

                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _handleRegister,
                      child: isLoading
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(
                                  Theme.of(context).colorScheme.onPrimary,
                                ),
                              ),
                            )
                          : Text(AppLocalization.get('register_button')),
                    ),
                  );
                },
              ),
              SizedBox(height: AppSpacing.lg),

              // Already Have Account Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppLocalization.get('already_have_account'),
                    style: AppTextStyles.bodySmall(context: context),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => LoginPage()),
                        (route) => false,
                      );
                    },
                    child: Text(
                      AppLocalization.get('login_now'),
                      style:
                          AppTextStyles.labelMedium(context: context).copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
