import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gkmi_synergio_apps/config/localization.dart';
import 'package:gkmi_synergio_apps/config/text_styles.dart';
import 'package:gkmi_synergio_apps/config/theme.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/registration_bloc.dart';
import 'package:gkmi_synergio_apps/presentation/pages/login_page.dart';
import 'package:gkmi_synergio_apps/presentation/widgets/common_widgets.dart';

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
    final username = _usernameController.text;
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (username.isEmpty) {
      _showError(AppLocalization.get('field_required'));
      return false;
    }

    // Username must be 8-12 characters, lowercase and digits only
    if (username.length < 8 || username.length > 12) {
      _showError('Username harus 8-12 karakter');
      return false;
    }
    if (!RegExp(r'^[a-z0-9]+$').hasMatch(username)) {
      _showError(AppLocalization.get('username_requirement'));
      return false;
    }

    if (password.isEmpty) {
      _showError(AppLocalization.get('field_required'));
      return false;
    }

    // Password must be 8-16 characters with upper, lower, digit, and symbol
    if (password.length < 8 || password.length > 16) {
      _showError('Kata sandi harus 8-16 karakter');
      return false;
    }
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      _showError('Kata sandi harus mengandung huruf besar');
      return false;
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      _showError('Kata sandi harus mengandung huruf kecil');
      return false;
    }
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      _showError('Kata sandi harus mengandung angka');
      return false;
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
      _showError('Kata sandi harus mengandung simbol');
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

  void _handleRegister() {
    if (!_validateInputs()) return;

    context.read<RegistrationBloc>().add(
      RegisterWithCredentialsEvent(
        username: _usernameController.text,
        password: _passwordController.text,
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

            // Navigate to login page
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              }
            });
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
              ),
              SizedBox(height: AppSpacing.sm),
              Container(
                padding: EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.1),
                  border: Border.all(color: AppColors.primaryLight),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  AppLocalization.get('username_requirement'),
                  style: AppTextStyles.caption(context: context).copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.lg),

              // Password Field
              CustomTextField(
                label: AppLocalization.get('new_password'),
                hint: AppLocalization.get('new_password'),
                controller: _passwordController,
                obscureText: _obscurePassword,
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
              Container(
                padding: EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.1),
                  border: Border.all(color: AppColors.primaryLight),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  AppLocalization.get('password_requirement'),
                  style: AppTextStyles.caption(context: context).copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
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
                        MaterialPageRoute(builder: (_) => const LoginPage()),
                        (route) => false,
                      );
                    },
                    child: Text(
                      AppLocalization.get('login_now'),
                        style: AppTextStyles.labelMedium(context: context).copyWith(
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
