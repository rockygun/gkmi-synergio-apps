import 'package:flutter/material.dart';
import 'package:gkmi_synergio_apps/config/text_styles.dart';
import 'package:gkmi_synergio_apps/config/theme.dart';
import 'package:gkmi_synergio_apps/data/models/user_models.dart';
import 'package:gkmi_synergio_apps/data/services/api_service.dart';
import 'package:intl/intl.dart';

class UserManagementPage extends StatefulWidget {
  final String accessToken;

  const UserManagementPage({
    Key? key,
    required this.accessToken,
  }) : super(key: key);

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  String? _errorMessage;
  List<User> _users = [];
  int _totalCount = 0;

  @override
  void initState() {
    super.initState();
    _apiService.initialize();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getAllUsers(widget.accessToken);
      final userListResponse = UserListResponse.fromJson(response);

      setState(() {
        _users = userListResponse.users;
        _totalCount = userListResponse.count;
        _isLoading = false;
      });
    } on Exception catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('dd MMM yyyy, HH:mm').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorView()
              : _buildUserList(),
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
              'Failed to Load Users',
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
              onPressed: _loadUsers,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserList() {
    return Column(
      children: [
        // Header with count
        Container(
          padding: const EdgeInsets.all(16),
          color: AppColors.primaryLight.withOpacity(0.1),
          child: Row(
            children: [
              Icon(
                Icons.people,
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Text(
                'Total Registered Users: $_totalCount',
                style: AppTextStyles.labelLarge(context: context).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        // User list
        Expanded(
          child: _users.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 64,
                        color: AppColors.mediumGray,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Users Found',
                        style: AppTextStyles.bodyLarge(context: context),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadUsers,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _users.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final user = _users[index];
                      return _buildUserCard(user, index);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildUserCard(User user, int index) {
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
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryLight,
          child: Text(
            user.username[0].toUpperCase(),
            style: AppTextStyles.labelLarge(context: context).copyWith(
              color: AppColors.white,
            ),
          ),
        ),
        title: Text(
          user.username,
          style: AppTextStyles.labelLarge(context: context).copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.circle,
                  size: 8,
                  color: user.status ? AppColors.success : AppColors.error,
                ),
                const SizedBox(width: 6),
                Text(
                  user.status ? 'Active' : 'Inactive',
                  style: AppTextStyles.caption(context: context).copyWith(
                    color: user.status ? AppColors.success : AppColors.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'ID: ${user.id}',
              style: AppTextStyles.caption(context: context).copyWith(
                color: AppColors.mediumGray,
              ),
            ),
            Text(
              'Joined: ${_formatDateTime(user.createdAt)}',
              style: AppTextStyles.caption(context: context).copyWith(
                color: AppColors.mediumGray,
              ),
            ),
          ],
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: AppColors.mediumGray,
        ),
        onTap: () {
          // TODO: Navigate to user detail page
          _showUserDetails(user);
        },
      ),
    );
  }

  void _showUserDetails(User user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(user.username),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('User ID', user.id.toString()),
            _buildDetailRow(
                'Status', user.status ? 'Active' : 'Inactive'),
            _buildDetailRow('Created', _formatDateTime(user.createdAt)),
            _buildDetailRow('Updated', _formatDateTime(user.updatedAt)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: AppTextStyles.bodySmall(context: context).copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodySmall(context: context),
            ),
          ),
        ],
      ),
    );
  }
}
