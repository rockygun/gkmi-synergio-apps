import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gkmi_synergio_apps/config/localization.dart';
import 'package:gkmi_synergio_apps/config/text_styles.dart';
import 'package:gkmi_synergio_apps/config/theme.dart';

/// Common reusable widgets for the app

class AppHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  const AppHeader({
    Key? key,
    required this.title,
    this.subtitle,
    this.showBackButton = true,
    this.onBackPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showBackButton)
          Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: GestureDetector(
              onTap: onBackPressed ?? () => Navigator.of(context).pop(),
              child: Row(
                children: [
                  const Icon(Icons.arrow_back_ios, size: 20),
                  SizedBox(width: AppSpacing.sm),
                  Text(
                    AppLocalization.get('back'),
                    style: AppTextStyles.bodyMedium(context: context),
                  ),
                ],
              ),
            ),
          ),
        Text(
          title,
          style: AppTextStyles.heading2(context: context),
        ),
        if (subtitle != null) ...[
          SizedBox(height: AppSpacing.sm),
          Text(
            subtitle!,
            style: AppTextStyles.bodyMedium(context: context).copyWith(
              color: AppColors.mediumGray,
            ),
          ),
        ],
      ],
    );
  }
}

class ProgressIndicatorStep extends StatelessWidget {
  final int totalSteps;
  final int currentStep;

  const ProgressIndicatorStep({
    Key? key,
    required this.totalSteps,
    required this.currentStep,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step $currentStep of $totalSteps',
          style: AppTextStyles.labelSmall(context: context).copyWith(
            color: AppColors.mediumGray,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: currentStep / totalSteps,
            minHeight: 8,
            backgroundColor: AppColors.lightGray,
            valueColor: AlwaysStoppedAnimation(AppColors.primary),
          ),
        ),
      ],
    );
  }
}

class ErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final bool showRetryButton;

  const ErrorWidget({
    Key? key,
    required this.message,
    this.onRetry,
    this.showRetryButton = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.error_outline,
          size: 48,
          color: AppColors.error,
        ),
        SizedBox(height: AppSpacing.lg),
        Text(
          AppLocalization.get('error'),
          style: AppTextStyles.heading4(context: context).copyWith(
            color: AppColors.error,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium(context: context),
        ),
        if (showRetryButton && onRetry != null) ...[
          SizedBox(height: AppSpacing.lg),
          ElevatedButton(
            onPressed: onRetry,
            child: Text(AppLocalization.get('retry')),
          ),
        ],
      ],
    );
  }
}

class LoadingWidget extends StatelessWidget {
  final String? message;

  const LoadingWidget({
    Key? key,
    this.message,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(
              Theme.of(context).colorScheme.primary,
            ),
          ),
          if (message != null) ...[
            SizedBox(height: AppSpacing.md),
            Text(
              message!,
              style: AppTextStyles.bodyMedium(context: context),
            ),
          ],
        ],
      ),
    );
  }
}

class CustomTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final int? maxLines;
  final int minLines;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final List<TextInputFormatter>? inputFormatters;

  const CustomTextField({
    Key? key,
    required this.label,
    this.hint,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines = 1,
    this.errorText,
    this.onChanged,
    this.enabled = true,
    this.inputFormatters,
  }) : super(key: key);

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.labelMedium(context: context),
        ),
        SizedBox(height: AppSpacing.sm),
        TextField(
          controller: widget.controller,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          obscureText: widget.obscureText,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          minLines: widget.minLines,
          onChanged: widget.onChanged,
          enabled: widget.enabled,
          inputFormatters: widget.inputFormatters,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: widget.prefixIcon,
            suffixIcon: widget.suffixIcon,
            errorText: widget.errorText,
            isDense: false,
          ),
        ),
      ],
    );
  }
}

class DropdownField<T> extends StatefulWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? errorText;
  final Widget? prefixIcon;

  const DropdownField({
    Key? key,
    required this.label,
    this.value,
    required this.items,
    this.onChanged,
    this.errorText,
    this.prefixIcon,
  }) : super(key: key);

  @override
  State<DropdownField<T>> createState() => _DropdownFieldState<T>();
}

class _DropdownFieldState<T> extends State<DropdownField<T>> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.labelMedium(context: context),
        ),
        SizedBox(height: AppSpacing.sm),
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: widget.errorText != null
                  ? AppColors.error
                  : AppColors.border,
            ),
            borderRadius: BorderRadius.circular(12),
            color: AppColors.veryLightGray,
          ),
          child: DropdownButton<T>(
            isExpanded: true,
            underline: SizedBox(),
            value: widget.value,
            items: widget.items,
            onChanged: widget.onChanged,
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
          ),
        ),
        if (widget.errorText != null) ...[
          SizedBox(height: AppSpacing.sm),
          Text(
            widget.errorText!,
            style: AppTextStyles.labelSmall(context: context).copyWith(
              color: AppColors.error,
            ),
          ),
        ],
      ],
    );
  }
}

class ImagePickerButton extends StatelessWidget {
  final String label;
  final bool hasImage;
  final VoidCallback onTakePhoto;
  final VoidCallback onChooseFromGallery;
  final VoidCallback? onClear;

  const ImagePickerButton({
    Key? key,
    required this.label,
    this.hasImage = false,
    required this.onTakePhoto,
    required this.onChooseFromGallery,
    this.onClear,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelMedium(context: context),
        ),
        SizedBox(height: AppSpacing.md),
        if (hasImage)
          Container(
            padding: EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              border: Border.all(color: AppColors.success),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: AppColors.success),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    AppLocalization.get('ktp_uploaded'),
                    style: AppTextStyles.bodySmall(context: context).copyWith(
                      color: AppColors.success,
                    ),
                  ),
                ),
                if (onClear != null)
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: onClear,
                    iconSize: 20,
                  ),
              ],
            ),
          )
        else
          Column(
            children: [
              OutlinedButton.icon(
                onPressed: onTakePhoto,
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(AppLocalization.get('take_photo')),
              ),
              SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: onChooseFromGallery,
                icon: const Icon(Icons.image_outlined),
                label: Text(AppLocalization.get('choose_from_gallery')),
              ),
            ],
          ),
      ],
    );
  }
}

// Add missing translation
extension AppLocalizationExtension on AppLocalization {
  static const _additionalTranslations = {
    'or': 'atau',
  };

  static String getAdditional(String key) {
    return _additionalTranslations[key] ?? AppLocalization.get(key);
  }
}
