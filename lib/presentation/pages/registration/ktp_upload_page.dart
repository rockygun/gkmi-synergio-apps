import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gkmi_synergio_apps/config/localization.dart';
import 'package:gkmi_synergio_apps/config/text_styles.dart';
import 'package:gkmi_synergio_apps/config/theme.dart';
import 'package:gkmi_synergio_apps/presentation/bloc/registration_bloc.dart';
import 'package:gkmi_synergio_apps/presentation/pages/registration/user_data_page.dart';
import 'package:gkmi_synergio_apps/presentation/widgets/common_widgets.dart';
import 'package:image_picker/image_picker.dart';

class KtpUploadPage extends StatefulWidget {
  const KtpUploadPage({Key? key}) : super(key: key);

  @override
  State<KtpUploadPage> createState() => _KtpUploadPageState();
}

class _KtpUploadPageState extends State<KtpUploadPage> {
  final ImagePicker _imagePicker = ImagePicker();
  String? _uploadedFileId;
  String? _uploadedTempPath;
  bool _isUploading = false;

  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
        maxWidth: 1600,
        maxHeight: 1600,
      );

      if (photo != null && mounted) {
        setState(() {
          _isUploading = true;
        });
        context.read<RegistrationBloc>().add(
              UploadKtpEvent(ktpImagePath: photo.path),
            );
      }
    } on Exception catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalization.get('error')),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _chooseFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1600,
        maxHeight: 1600,
      );

      if (image != null && mounted) {
        setState(() {
          _isUploading = true;
        });
        context.read<RegistrationBloc>().add(
              UploadKtpEvent(ktpImagePath: image.path),
            );
      }
    } on Exception catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalization.get('error')),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _handleClearKtp() {
    if (_uploadedFileId != null) {
      context.read<RegistrationBloc>().add(
            DeleteKtpEvent(fileId: _uploadedFileId!),
          );
      setState(() {
        _uploadedFileId = null;
        _uploadedTempPath = null;
        _isUploading = false;
      });
    }
  }

  void _handleContinue() {
    if (_uploadedFileId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalization.get('ktp_required')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const UserDataPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Ask for confirmation before leaving registration
        final result = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(AppLocalization.get('are_you_sure')),
            content: Text(AppLocalization.get('action_cannot_be_undone')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(AppLocalization.get('cancel')),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(AppLocalization.get('confirm')),
              ),
            ],
          ),
        );
        return result ?? false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalization.get('registration_title')),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: BlocListener<RegistrationBloc, RegistrationState>(
          listener: (context, state) {
            if (state is KtpUploaded) {
              setState(() {
                _uploadedFileId = state.fileId;
                _uploadedTempPath = state.tempPath;
                _isUploading = false;
              });
            } else if (state is RegistrationError) {
              setState(() {
                _isUploading = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error,
                ),
              );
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
                  currentStep: 1,
                ),
                SizedBox(height: AppSpacing.xl),

                // Header
                AppHeader(
                  showBackButton: false,
                  title: AppLocalization.get('ktp_upload_title'),
                  subtitle: AppLocalization.get('ktp_upload_subtitle'),
                ),
                SizedBox(height: AppSpacing.xl),

                // Instructions
                Container(
                  padding: EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withOpacity(0.1),
                    border: Border.all(color: AppColors.primaryLight),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          AppLocalization.get('ktp_upload_instruction'),
                          style: AppTextStyles.bodySmall(context: context),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.xl),

                // Image Picker
                BlocBuilder<RegistrationBloc, RegistrationState>(
                  builder: (context, state) {
                    final isUploading = state is KtpUploading || _isUploading;

                    return ImagePickerButton(
                      label: AppLocalization.get('ktp_upload_title'),
                      hasImage: _uploadedFileId != null,
                      onTakePhoto: isUploading ? () {} : _takePhoto,
                      onChooseFromGallery:
                          isUploading ? () {} : _chooseFromGallery,
                      onClear: _uploadedFileId != null ? _handleClearKtp : null,
                    );
                  },
                ),

                if (_uploadedTempPath != null)
                  Padding(
                    padding: EdgeInsets.only(top: AppSpacing.lg),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: 4 / 3,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              _uploadedTempPath!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: AppColors.surface,
                                alignment: Alignment.center,
                                child: Text(
                                  'Gagal memuat pratinjau',
                                  style: AppTextStyles.bodySmall(
                                    context: context,
                                  ),
                                ),
                              ),
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return Container(
                                  color: AppColors.surface,
                                  alignment: Alignment.center,
                                  child: const CircularProgressIndicator(
                                      strokeWidth: 2),
                                );
                              },
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: IconButton(
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black54,
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(Icons.delete_outline),
                                onPressed: _handleClearKtp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                SizedBox(height: AppSpacing.xl),

                // Continue Button
                BlocBuilder<RegistrationBloc, RegistrationState>(
                  builder: (context, state) {
                    final isLoading = state is KtpUploading;

                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _handleContinue,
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
                            : Text(AppLocalization.get('next')),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
