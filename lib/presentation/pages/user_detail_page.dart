import 'package:flutter/material.dart';
import 'package:gkmi_synergio_apps/config/text_styles.dart';
import 'package:gkmi_synergio_apps/config/theme.dart';
import 'package:gkmi_synergio_apps/data/models/user_models.dart';
import 'package:gkmi_synergio_apps/data/services/api_service.dart';
import 'package:intl/intl.dart';

class UserDetailPage extends StatefulWidget {
  final int userId;
  final String accessToken;
  final int? currentUserRoleId;
  final int? currentUserRoleSequence;

  const UserDetailPage({
    Key? key,
    required this.userId,
    required this.accessToken,
    this.currentUserRoleId,
    this.currentUserRoleSequence,
  }) : super(key: key);

  @override
  State<UserDetailPage> createState() => _UserDetailPageState();
}

class _UserDetailPageState extends State<UserDetailPage> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  String? _errorMessage;
  UserDetailData? _userDetail;
  List<RoleData> _availableRoles = [];
  bool _canEditRole = false;

  @override
  void initState() {
    super.initState();
    _apiService.initialize();
    _loadUserDetail();
  }

  Future<void> _loadUserDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getUserDetailData(
        userId: widget.userId,
        token: widget.accessToken,
      );
      final userDetail = UserDetailData.fromJson(response);

      setState(() {
        _userDetail = userDetail;
        _isLoading = false;
      });

      // Check if we can edit role and load available roles
      if (widget.currentUserRoleId != null) {
        await _loadAvailableRoles();
      }
    } on Exception catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadAvailableRoles() async {
    try {
      final roles = await _apiService.getAvailableRoles(
        currentRoleId: widget.currentUserRoleId!,
        token: widget.accessToken,
      );

      setState(() {
        _availableRoles = roles.map((r) => RoleData.fromJson(r)).toList();
        // User can edit if they have available roles (meaning they have higher access)
        _canEditRole = _availableRoles.isNotEmpty;
      });
    } on Exception catch (e) {
      // Silently fail - just won't show edit role button
      debugPrint('Failed to load available roles: $e');
    }
  }

  Future<void> _showEditRoleDialog() async {
    if (_availableRoles.isEmpty) return;

    final selectedRole = await showDialog<RoleData>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign Role'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _availableRoles.map((role) {
            return ListTile(
              title: Text(role.role),
              subtitle:
                  role.description != null ? Text(role.description!) : null,
              onTap: () => Navigator.pop(context, role),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (selectedRole != null) {
      await _assignRole(selectedRole.id);
    }
  }

  Future<void> _assignRole(int roleId) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      await _apiService.assignRole(
        userId: widget.userId,
        roleId: roleId,
        token: widget.accessToken,
      );

      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Role assigned successfully'),
          backgroundColor: Colors.green,
        ),
      );

      // Reload user detail
      await _loadUserDetail();
    } on Exception catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to assign role: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'N/A';
    return DateFormat('dd MMM yyyy').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Details'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorView()
              : _buildUserDetailView(),
      bottomNavigationBar: _canEditRole && !_isLoading && _errorMessage == null
          ? _buildEditRoleButton()
          : null,
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to Load User Details',
              style: AppTextStyles.bodyMedium(context: context),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Unknown error',
              style: AppTextStyles.bodyMedium(context: context).copyWith(
                color: AppColors.mediumGray,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadUserDetail,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserDetailView() {
    if (_userDetail == null) return const SizedBox();

    return SingleChildScrollView(
      child: Column(
        children: [
          // Header with avatar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.primaryLight,
                  child: Text(
                    _userDetail!.fullName[0].toUpperCase(),
                    style: AppTextStyles.heading1(context: context).copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _userDetail!.fullName,
                  style: AppTextStyles.heading3(context: context).copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'User ID: ${_userDetail!.id}',
                  style: AppTextStyles.bodyMedium(context: context).copyWith(
                    color: AppColors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Detail cards
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Personal Information',
                  style: AppTextStyles.heading4(context: context).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildDetailCard([
                  _buildDetailRow(
                    icon: Icons.phone,
                    label: 'Phone Number',
                    value: _userDetail!.phoneNumber,
                  ),
                  _buildDetailRow(
                    icon: Icons.location_on,
                    label: 'Address',
                    value: _userDetail!.address ?? 'N/A',
                  ),
                  _buildDetailRow(
                    icon: Icons.cake,
                    label: 'Date of Birth',
                    value: _formatDateTime(_userDetail!.dateOfBirth),
                  ),
                ]),
                const SizedBox(height: 24),
                Text(
                  'Additional Information',
                  style: AppTextStyles.heading4(context: context).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildDetailCard([
                  _buildDetailRow(
                    icon: Icons.work,
                    label: 'Job ID',
                    value: _userDetail!.jobId?.toString() ?? 'N/A',
                  ),
                  _buildDetailRow(
                    icon: Icons.school,
                    label: 'Education Level ID',
                    value: _userDetail!.educationLevelId?.toString() ?? 'N/A',
                  ),
                  _buildDetailRow(
                    icon: Icons.people,
                    label: 'Marital Status ID',
                    value: _userDetail!.maritalStatusId?.toString() ?? 'N/A',
                  ),
                  _buildDetailRow(
                    icon: Icons.family_restroom,
                    label: 'Family Position ID',
                    value: _userDetail!.familyPositionId?.toString() ?? 'N/A',
                  ),
                ]),
                const SizedBox(height: 24),
                Text(
                  'System Information',
                  style: AppTextStyles.heading4(context: context).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildDetailCard([
                  _buildDetailRow(
                    icon: Icons.info,
                    label: 'Login Credentials ID',
                    value: _userDetail!.loginCredentialsId.toString(),
                  ),
                  _buildDetailRow(
                    icon: Icons.calendar_today,
                    label: 'Created At',
                    value: _formatDateTime(_userDetail!.createdAt),
                  ),
                  _buildDetailRow(
                    icon: Icons.update,
                    label: 'Updated At',
                    value: _formatDateTime(_userDetail!.updatedAt),
                  ),
                ]),
                const SizedBox(height: 80), // Space for bottom button
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: AppColors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.caption(context: context).copyWith(
                    color: AppColors.mediumGray,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AppTextStyles.bodyMedium(context: context).copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditRoleButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: _showEditRoleDialog,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.edit),
              const SizedBox(width: 8),
              Text(
                'Edit User Role',
                style: AppTextStyles.labelLarge(context: context).copyWith(
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
