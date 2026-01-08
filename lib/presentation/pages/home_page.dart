import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gkmi_synergio_apps/config/text_styles.dart';
import 'package:gkmi_synergio_apps/config/theme.dart';
import 'package:gkmi_synergio_apps/presentation/pages/user_management_page.dart';
import 'package:carousel_slider/carousel_slider.dart' as carousel;
import 'package:gkmi_synergio_apps/presentation/bloc/auth_bloc.dart';
import 'package:gkmi_synergio_apps/presentation/pages/login_page.dart';
import 'package:gkmi_synergio_apps/service_locator.dart';
import 'package:gkmi_synergio_apps/data/services/biometric_service.dart';
import 'package:gkmi_synergio_apps/data/services/secure_storage_service.dart';

class HomePage extends StatefulWidget {
  final String userName;
  final String password;
  final String accessToken;
  final String refreshToken;
  final String userId;
  final String? fullName;
  final int? roleId;
  final int? roleSequence;

  const HomePage({
    Key? key,
    required this.userName,
    required this.password,
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    this.fullName,
    this.roleId,
    this.roleSequence,
  }) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  bool _isBiometricAvailable = false;
  bool _isBiometricEnabled = false;
  String _biometricDescription = '';
  bool _isLoadingBiometric = false;

  @override
  void initState() {
    super.initState();
    _checkBiometricAvailability();
  }

  Future<void> _checkBiometricAvailability() async {
    final biometricService = getIt<BiometricService>();
    final secureStorageService = getIt<SecureStorageService>();

    final isAvailable = await biometricService.isBiometricAvailable();
    final isEnabled = await secureStorageService.isBiometricEnabled();
    final description = await biometricService.getBiometricDescription();

    setState(() {
      _isBiometricAvailable = isAvailable;
      _isBiometricEnabled = isEnabled;
      _biometricDescription = description;
    });
  }

  Future<void> _toggleBiometric(bool value) async {
    setState(() => _isLoadingBiometric = true);

    if (value) {
      // Ask for password before enabling biometric
      if (!mounted) {
        setState(() => _isLoadingBiometric = false);
        return;
      }

      final passwordConfirmed = await _showPasswordVerificationDialog(isEnabling: true);
      if (!passwordConfirmed) {
        setState(() => _isLoadingBiometric = false);
        return;
      }

      // Enable biometric - use current session data from widget
      // Check if we have a valid refresh token
      if (widget.refreshToken.isEmpty) {
        setState(() => _isLoadingBiometric = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Biometrik hanya dapat diaktifkan setelah login. Silakan logout dan login kembali.'),
            ),
          );
        }
        return;
      }

      final displayName = widget.fullName ?? widget.userName;
      final roleId = widget.roleId ?? 0;
      final roleSequence = widget.roleSequence ?? 0;

      if (!mounted) return;
      context.read<AuthBloc>().add(
            EnableBiometricEvent(
              username: widget.userName,
              password: widget.password,
              accessToken: widget.accessToken,
              refreshToken: widget.refreshToken,
              userId: widget.userId,
              fullName: displayName,
              roleId: roleId.toString(),
              roleSequence: roleSequence,
            ),
          );
    } else {
      // Ask for password before disabling biometric
      if (!mounted) {
        setState(() => _isLoadingBiometric = false);
        return;
      }

      final passwordConfirmed = await _showPasswordVerificationDialog(isEnabling: false);
      if (!passwordConfirmed) {
        setState(() => _isLoadingBiometric = false);
        return;
      }

      // Disable biometric
      if (!mounted) return;
      context.read<AuthBloc>().add(DisableBiometricEvent());
    }
  }

  Future<bool> _showPasswordVerificationDialog({required bool isEnabling}) async {
    final passwordController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Verifikasi Akun'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isEnabling 
                  ? 'Masukkan password untuk mengaktifkan login biometrik'
                  : 'Masukkan password untuk menonaktifkan login biometrik',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onChanged: (value) {
                  // Debug: print the entered password and widget password
                  print('Entered: "$value"');
                  print('Expected: "${widget.password}"');
                  print('Match: ${value == widget.password}');
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                final enteredPassword = passwordController.text;
                print('Validating password:');
                print('Entered length: ${enteredPassword.length}');
                print('Expected length: ${widget.password.length}');
                print('Entered: "$enteredPassword"');
                print('Expected: "${widget.password}"');
                print('Match: ${enteredPassword == widget.password}');
                
                if (enteredPassword == widget.password) {
                  Navigator.pop(context, true);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password salah'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Lanjutkan'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  List<String> _getInitials(String name) {
    List<String> names = name.split(' ');
    if (names.length >= 2) {
      return [names[0][0].toUpperCase(), names[1][0].toUpperCase()];
    } else if (names.isNotEmpty) {
      return [names[0][0].toUpperCase()];
    }
    return ['U'];
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthLogoutSuccess) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (route) => false,
            );
          } else if (state is BiometricEnabledSuccess) {
            setState(() {
              _isBiometricEnabled = true;
              _isLoadingBiometric = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Login biometrik berhasil diaktifkan')),
            );
          } else if (state is BiometricDisabledSuccess) {
            setState(() {
              _isBiometricEnabled = false;
              _isLoadingBiometric = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Login biometrik dinonaktifkan')),
            );
          } else if (state is BiometricError) {
            setState(() => _isLoadingBiometric = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: _selectedIndex == 0
              ? _buildHomeContent()
              : _selectedIndex == 1
                  ? _buildNotificationContent()
                  : _buildProfileContent(),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() => _selectedIndex = index);
            },
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.mediumGray,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.notifications),
                label: 'Notification',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ));
  }

  Widget _buildHomeContent() {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Profile Section
            _buildUserProfile(),

            const SizedBox(height: 20),

            // Carousel Section
            _buildCarousel(),

            const SizedBox(height: 24),

            // Menu Grid Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Menu',
                style: AppTextStyles.bodyLarge(context: context),
              ),
            ),
            const SizedBox(height: 12),
            _buildMenuGrid(),

            const SizedBox(height: 24),

            // Recent Events Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Updates',
                    style: AppTextStyles.bodyLarge(context: context),
                  ),
                  TextButton(
                    onPressed: () {
                      // TODO: Navigate to more events page
                    },
                    child: const Text('More'),
                  ),
                ],
              ),
            ),
            _buildRecentEvents(),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildUserProfile() {
    final displayName = widget.fullName ?? widget.userName;
    final initials = _getInitials(displayName);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primaryLight,
            child: Text(
              initials.join(),
              style: AppTextStyles.heading4(context: context).copyWith(
                color: AppColors.white,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome,',
                  style: AppTextStyles.bodySmall(context: context).copyWith(
                    color: AppColors.white.withOpacity(0.8),
                  ),
                ),
                Text(
                  displayName,
                  style: AppTextStyles.bodyLarge(context: context).copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarousel() {
    final List<Map<String, String>> carouselItems = [
      {
        'title': 'Welcome to GKMI Synergio',
        'subtitle': 'Explore our features',
      },
      {
        'title': 'Stay Connected',
        'subtitle': 'Get the latest updates',
      },
      {
        'title': 'Manage Your Account',
        'subtitle': 'Easy and secure',
      },
    ];

    return carousel.CarouselSlider(
      options: carousel.CarouselOptions(
        height: 180,
        autoPlay: true,
        enlargeCenterPage: true,
        aspectRatio: 16 / 9,
        viewportFraction: 0.9,
      ),
      items: carouselItems.map((item) {
        return Builder(
          builder: (BuildContext context) {
            return Container(
              width: MediaQuery.of(context).size.width,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title']!,
                      style: AppTextStyles.heading3(context: context).copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item['subtitle']!,
                      style:
                          AppTextStyles.bodyMedium(context: context).copyWith(
                        color: AppColors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }).toList(),
    );
  }

  Widget _buildMenuGrid() {
    final List<Map<String, dynamic>> menuItems = [
      {
        'title': 'User Management',
        'icon': Icons.people,
        'color': Colors.blue,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => UserManagementPage(
                accessToken: widget.accessToken,
                currentUserRoleId: widget.roleId,
                currentUserRoleSequence: widget.roleSequence,
              ),
            ),
          );
        },
      },
      {
        'title': 'Dashboard',
        'icon': Icons.dashboard,
        'color': Colors.orange,
        'onTap': () {},
      },
      {
        'title': 'Reports',
        'icon': Icons.assessment,
        'color': Colors.purple,
        'onTap': () {},
      },
      {
        'title': 'Settings',
        'icon': Icons.settings,
        'color': Colors.green,
        'onTap': () {},
      },
      {
        'title': 'Calendar',
        'icon': Icons.calendar_today,
        'color': Colors.red,
        'onTap': () {},
      },
      {
        'title': 'Messages',
        'icon': Icons.message,
        'color': Colors.teal,
        'onTap': () {},
      },
      {
        'title': 'Analytics',
        'icon': Icons.analytics,
        'color': Colors.indigo,
        'onTap': () {},
      },
      {
        'title': 'Help',
        'icon': Icons.help,
        'color': Colors.pink,
        'onTap': () {},
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 0.85,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: menuItems.length,
        itemBuilder: (context, index) {
          final item = menuItems[index];
          return InkWell(
            onTap: item['onTap'],
            borderRadius: BorderRadius.circular(12),
            child: Container(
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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (item['color'] as Color).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      item['icon'],
                      color: item['color'],
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item['title'],
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption(context: context).copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecentEvents() {
    final List<Map<String, String>> events = [
      {
        'title': 'System Update',
        'description': 'New features have been added to the platform',
        'time': '2 hours ago',
      },
      {
        'title': 'Welcome Message',
        'description': 'Thank you for registering with GKMI Synergio',
        'time': '5 hours ago',
      },
      {
        'title': 'Security Notice',
        'description': 'Your account security has been enhanced',
        'time': '1 day ago',
      },
      {
        'title': 'New Feature',
        'description': 'User management module is now available',
        'time': '2 days ago',
      },
      {
        'title': 'Maintenance Schedule',
        'description': 'Scheduled maintenance on Sunday at 2 AM',
        'time': '3 days ago',
      },
    ];

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: events.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final event = events[index];
        return Container(
          padding: const EdgeInsets.all(16),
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.notifications_active,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event['title']!,
                      style:
                          AppTextStyles.labelMedium(context: context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event['description']!,
                      style: AppTextStyles.bodySmall(context: context).copyWith(
                        color: AppColors.mediumGray,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event['time']!,
                      style: AppTextStyles.caption(context: context).copyWith(
                        color: AppColors.mediumGray,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotificationContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 80,
            color: AppColors.mediumGray,
          ),
          const SizedBox(height: 16),
          Text(
            'Notifications',
            style: AppTextStyles.bodyLarge(context: context),
          ),
          const SizedBox(height: 8),
          Text(
            'No new notifications',
            style: AppTextStyles.bodyMedium(context: context).copyWith(
              color: AppColors.mediumGray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileContent() {
    final displayName = widget.fullName ?? widget.userName;
    final initials = _getInitials(displayName);
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primaryLight,
              child: Text(
                initials.join(),
                style: AppTextStyles.heading3(context: context).copyWith(
                  color: AppColors.white,
                  fontSize: 32,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              displayName,
              style: AppTextStyles.heading4(context: context)
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Profile Settings',
              style: AppTextStyles.bodyMedium(context: context).copyWith(
                color: AppColors.mediumGray,
              ),
            ),
            const SizedBox(height: 32),
            // Biometric toggle (only show if device supports it)
            if (_isBiometricAvailable) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.lightGray),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.fingerprint,
                          color: AppColors.primary,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Login Biometrik',
                                style:
                                    AppTextStyles.labelMedium(context: context)
                                        .copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _biometricDescription,
                                style: AppTextStyles.bodySmall(context: context)
                                    .copyWith(color: AppColors.mediumGray),
                              ),
                            ],
                          ),
                        ),
                        if (_isLoadingBiometric)
                          const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          Switch(
                            value: _isBiometricEnabled,
                            onChanged: _toggleBiometric,
                            activeColor: AppColors.primary,
                          ),
                      ],
                    ),
                    if (_isBiometricEnabled) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Anda dapat login menggunakan $_biometricDescription',
                                style: AppTextStyles.caption(context: context)
                                    .copyWith(color: AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.read<AuthBloc>().add(LogoutEvent());
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
