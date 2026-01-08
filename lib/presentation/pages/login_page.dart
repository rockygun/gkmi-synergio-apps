import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gkmi_synergio_apps/config/input_validator.dart';
import 'package:gkmi_synergio_apps/config/localization.dart';
import 'package:gkmi_synergio_apps/config/text_styles.dart';
import 'package:gkmi_synergio_apps/config/theme.dart';
import 'package:gkmi_synergio_apps/data/services/biometric_service.dart';
import 'package:gkmi_synergio_apps/data/services/secure_storage_service.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/auth_bloc.dart';
import 'package:gkmi_synergio_apps/presentation/pages/home_page.dart';
import 'package:gkmi_synergio_apps/presentation/pages/registration/ktp_upload_page.dart';
import 'package:gkmi_synergio_apps/service_locator.dart';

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

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isBiometricAvailable = false;
  bool _isBiometricEnabled = false;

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

    // Add listeners for real-time validation
    _usernameController.addListener(_validateUsername);
    _passwordController.addListener(_validatePassword);

    // Check biometric availability
    _checkBiometricAvailability();
  }

  Future<void> _checkBiometricAvailability() async {
    final biometricService = getIt<BiometricService>();
    final secureStorageService = getIt<SecureStorageService>();

    final isAvailable = await biometricService.isBiometricAvailable();
    final isEnabled = await secureStorageService.isBiometricEnabled();

    if (mounted) {
      setState(() {
        _isBiometricAvailable = isAvailable;
        _isBiometricEnabled = isEnabled;
      });
    }
  }

  void _handleBiometricLogin() {
    context.read<AuthBloc>().add(BiometricLoginEvent());
  }

  void _validateUsername() {
    final value = _usernameController.text;
    setState(() {
      // Real-time criteria tracking
      _usernameHasValidLength = value.length >= 6 && value.length <= 12;
      _usernameHasMinNumber = RegExp(r'[0-9]').hasMatch(value);
    });
  }

  void _validatePassword() {
    final value = _passwordController.text;
    setState(() {
      // Real-time criteria tracking
      _passwordHasValidLength = value.length >= 8 && value.length <= 15;
      _passwordHasMinNumber = RegExp(r'[0-9]').hasMatch(value);
      _passwordHasUppercase = RegExp(r'[A-Z]').hasMatch(value);
      _passwordHasSpecialChar =
          RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value);
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    // Validate before login
    final usernameVal =
        InputValidator.validateUsername(_usernameController.text);
    final passwordVal =
        InputValidator.validatePassword(_passwordController.text);

    if (!usernameVal.isValid || !passwordVal.isValid) {
      _showSnackBar('Harap periksa format username dan kata sandi');
      return;
    }

    context.read<AuthBloc>().add(
          LoginEvent(
            username: _usernameController.text,
            password: _passwordController.text,
            rememberMe: _rememberMe,
          ),
        );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  // Widget for criteria checklist item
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthSuccess) {
              final userName = state.loginResponse.username.isNotEmpty
                  ? state.loginResponse.username
                  : _usernameController.text;

              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => HomePage(
                    userName: userName,
                    password: _passwordController.text,
                    accessToken: state.loginResponse.accessToken,
                    refreshToken: state.loginResponse.refreshToken,
                    userId: state.loginResponse.userId,
                    fullName: state.loginResponse.fullName,
                    roleId: state.loginResponse.role?.id,
                    roleSequence: state.loginResponse.role?.sequenceOrder,
                  ),
                ),
              );
            } else if (state is AuthError) {
              _showSnackBar(state.message);
            }
          },
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.getResponsivePadding(context),
              vertical: AppSpacing.md,
            ),
            child: Column(
              children: [
                SizedBox(height: AppSpacing.xl),
                // App Title
                Text(
                  AppLocalization.get('app_title'),
                  style: AppTextStyles.heading2(context: context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.md),
                Text(
                  AppLocalization.get('login_title'),
                  style: AppTextStyles.heading3(context: context),
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  AppLocalization.get('login_subtitle'),
                  style: AppTextStyles.bodyMedium(context: context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.xl),

                // Username Field
                TextField(
                  controller: _usernameController,
                  inputFormatters: [NoSpaceFormatter()],
                  onChanged: (value) => _validateUsername(),
                  decoration: InputDecoration(
                    labelText: AppLocalization.get('username'),
                    hintText: AppLocalization.get('username'),
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                ),
                // Username criteria checklist
                if (_usernameController.text.isNotEmpty)
                  SizedBox(height: AppSpacing.md),
                if (_usernameController.text.isNotEmpty)
                  _buildUsernameCriteria(),
                SizedBox(height: AppSpacing.lg),

                // Password Field
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  inputFormatters: [NoSpaceFormatter()],
                  onChanged: (value) => _validatePassword(),
                  decoration: InputDecoration(
                    labelText: AppLocalization.get('password'),
                    hintText: AppLocalization.get('password'),
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                ),
                // Password criteria checklist
                if (_passwordController.text.isNotEmpty)
                  SizedBox(height: AppSpacing.md),
                if (_passwordController.text.isNotEmpty)
                  _buildPasswordCriteria(),
                SizedBox(height: AppSpacing.md),

                // Remember Me & Forgot Password
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          onChanged: (value) {
                            setState(() {
                              _rememberMe = value ?? false;
                            });
                          },
                        ),
                        Text(
                          AppLocalization.get('remember_me'),
                          style: AppTextStyles.bodySmall(context: context),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () {
                        // TODO: Navigate to forgot password
                      },
                      child: Text(
                        AppLocalization.get('forgot_password'),
                        style: AppTextStyles.labelMedium(context: context)
                            .copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xl),

                // Login Button
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    final isLoading = state is AuthLoading;
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _handleLogin,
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
                            : Text(AppLocalization.get('login_button')),
                      ),
                    );
                  },
                ),
                SizedBox(height: AppSpacing.lg),

                // Divider
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: AppColors.divider,
                        thickness: 1,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      child: Text(
                        AppLocalization.get('or'),
                        style: AppTextStyles.bodySmall(context: context),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: AppColors.divider,
                        thickness: 1,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.lg),

                // Biometric Login Button (only show if enabled)
                if (_isBiometricAvailable && _isBiometricEnabled) ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _handleBiometricLogin,
                      icon: Icon(
                        Icons.fingerprint,
                        size: 28,
                        color: AppColors.primary,
                      ),
                      label: Text(
                        'Login dengan Biometrik',
                        style: AppTextStyles.labelMedium(context: context)
                            .copyWith(color: AppColors.primary),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.primary, width: 2),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                ],

                // Register Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppLocalization.get('dont_have_account'),
                      style: AppTextStyles.bodySmall(context: context),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const KtpUploadPage(),
                          ),
                        );
                      },
                      child: Text(
                        AppLocalization.get('register_now'),
                        style: AppTextStyles.labelMedium(context: context)
                            .copyWith(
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
      ),
    );
  }
}
