import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gkmi_synergio_apps/config/input_validator.dart';
import 'package:gkmi_synergio_apps/config/localization.dart';
import 'package:gkmi_synergio_apps/config/text_styles.dart';
import 'package:gkmi_synergio_apps/config/theme.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/auth_bloc.dart';
import 'package:gkmi_synergio_apps/presentation/pages/registration/ktp_upload_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  bool _obscurePassword = true;
  ValidationResult? _usernameValidation;
  ValidationResult? _passwordValidation;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _passwordController = TextEditingController();
    
    // Add listeners for real-time validation
    _usernameController.addListener(_validateUsername);
    _passwordController.addListener(_validatePassword);
  }

  void _validateUsername() {
    setState(() {
      _usernameValidation = InputValidator.validateUsername(
        _usernameController.text,
      );
    });
  }

  void _validatePassword() {
    setState(() {
      _passwordValidation = InputValidator.validatePassword(
        _passwordController.text,
      );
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
    final usernameVal = InputValidator.validateUsername(_usernameController.text);
    final passwordVal = InputValidator.validatePassword(_passwordController.text);

    if (!usernameVal.isValid || !passwordVal.isValid) {
      _showSnackBar('Harap periksa format username dan kata sandi');
      return;
    }

    context.read<AuthBloc>().add(
      LoginEvent(
        username: _usernameController.text,
        password: _passwordController.text,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthSuccess) {
              // Navigate to home page (to be implemented)
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLocalization.get('success')),
                  backgroundColor: AppColors.success,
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
                  decoration: InputDecoration(
                    labelText: AppLocalization.get('username'),
                    hintText: AppLocalization.get('username'),
                    prefixIcon: const Icon(Icons.person_outline),
                    errorText: _usernameValidation?.hasErrors ?? false
                        ? null
                        : null, // Don't show error inline
                  ),
                ),
                // Username validation errors
                if (_usernameValidation?.hasErrors ?? false)
                  Padding(
                    padding: EdgeInsets.only(
                      top: AppSpacing.sm,
                      left: AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final error in _usernameValidation!.errors)
                          Padding(
                            padding: EdgeInsets.only(bottom: AppSpacing.xs),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 16,
                                  color: AppColors.error,
                                ),
                                SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    error,
                                    style: AppTextStyles.bodySmall(
                                      context: context,
                                    ).copyWith(
                                      color: AppColors.error,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                SizedBox(height: AppSpacing.lg),

                // Password Field
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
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
                // Password validation errors
                if (_passwordValidation?.hasErrors ?? false)
                  Padding(
                    padding: EdgeInsets.only(
                      top: AppSpacing.sm,
                      left: AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final error in _passwordValidation!.errors)
                          Padding(
                            padding: EdgeInsets.only(bottom: AppSpacing.xs),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 16,
                                  color: AppColors.error,
                                ),
                                SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    error,
                                    style: AppTextStyles.bodySmall(
                                      context: context,
                                    ).copyWith(
                                      color: AppColors.error,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                SizedBox(height: AppSpacing.md),

                // Remember Me & Forgot Password
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: false,
                          onChanged: (value) {},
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
                        style: AppTextStyles.labelMedium(context: context).copyWith(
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
      ),
    );
  }
}
