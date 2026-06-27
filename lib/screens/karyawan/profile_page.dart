import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../utils/app_constants.dart';
import 'widgets/profile_header_widget.dart';
import 'widgets/performance_stats_widget.dart';

class ProfilePage extends StatefulWidget {
  final UserModel? user;
  final int? totalOrdersCompleted;
  final int? ordersThisMonth;
  final double? acceptanceRate;
  final double? averageRating;

  const ProfilePage({
    super.key,
    this.user,
    this.totalOrdersCompleted = 0,
    this.ordersThisMonth = 0,
    this.acceptanceRate = 0.0,
    this.averageRating = 0.0,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // TODO: Load user profile data from provider/service
  }

  Future<void> _handleChangePhoto() async {
    // TODO: Implement photo picker
    // Use image_picker to select photo from camera
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur upload foto akan tersedia segera'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleChangePassword() async {
    // TODO: Navigate to change password screen
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ganti Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                label: const Text('Password Lama'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusSmall,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                label: const Text('Password Baru'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusSmall,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                label: const Text('Konfirmasi Password'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusSmall,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Call password change API
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Password berhasil diubah'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleNotificationPreferences() async {
    // TODO: Navigate to notification settings screen
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Preferensi Notifikasi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildNotificationToggle('Pesanan Baru', true),
            const SizedBox(height: 12),
            _buildNotificationToggle('Update Pesanan', true),
            const SizedBox(height: 12),
            _buildNotificationToggle('Pesan Admin', true),
            const SizedBox(height: 12),
            _buildNotificationToggle('Rating Pelanggan', false),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationToggle(String label, bool defaultValue) {
    return StatefulBuilder(
      builder: (context, setState) {
        bool isEnabled = defaultValue;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Switch(
              value: isEnabled,
              onChanged: (value) {
                setState(() {
                  isEnabled = value;
                });
              },
              activeThumbColor: AppConstants.primaryColor,
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleContactAdmin() async {
    // TODO: Open WhatsApp with admin contact
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Membuka WhatsApp ke Admin...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleLogout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar?'),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun WashGo?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Call logout API
              Navigator.pop(context);
              // TODO: Navigate to login screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Logout berhasil'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.errorColor,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final totalOrders = widget.totalOrdersCompleted ?? 0;
    final ordersMonth = widget.ordersThisMonth ?? 0;
    final acceptance = widget.acceptanceRate ?? 0.0;
    final avgRating = widget.averageRating ?? 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: AppConstants.primaryColor,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ===== PROFILE HEADER =====
                  ProfileHeaderWidget(
                    photoUrl: null, // UserModel doesn't have photoUrl - use null/placeholder
                    employeeName: user?.name ?? 'Nama Karyawan',
                    employeeId: user?.idAsString ?? 'ID-000000',
                    isActive: user?.isActive ?? true,
                    overallRating: avgRating,
                    onChangePhoto: _handleChangePhoto,
                  ),

                  // ===== PERFORMANCE STATS =====
                  PerformanceStatsWidget(
                    totalOrdersCompleted: totalOrders,
                    ordersThisMonth: ordersMonth,
                    acceptanceRate: acceptance,
                    averageRating: avgRating,
                  ),

                  const SizedBox(height: AppConstants.paddingMedium),

                  // ===== ACCOUNT SETTINGS SECTION =====
                  Padding(
                    padding: const EdgeInsets.all(AppConstants.paddingMedium),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pengaturan Akun',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                        ),
                        const SizedBox(height: AppConstants.paddingMedium),

                        // Change Photo
                        _buildSettingItem(
                          context,
                          icon: Icons.photo_camera,
                          label: 'Ganti Foto Profil',
                          onTap: _handleChangePhoto,
                        ),
                        const SizedBox(height: 8),

                        // Change Password
                        _buildSettingItem(
                          context,
                          icon: Icons.lock,
                          label: 'Ganti Password',
                          onTap: _handleChangePassword,
                        ),
                        const SizedBox(height: 8),

                        // Notification Preferences
                        _buildSettingItem(
                          context,
                          icon: Icons.notifications,
                          label: 'Preferensi Notifikasi',
                          onTap: _handleNotificationPreferences,
                        ),
                        const SizedBox(height: 8),

                        // Contact Admin
                        _buildSettingItem(
                          context,
                          icon: Icons.chat,
                          label: 'Hubungi Admin (WhatsApp)',
                          onTap: _handleContactAdmin,
                        ),
                        const SizedBox(height: 8),

                        // Logout
                        _buildSettingItem(
                          context,
                          icon: Icons.logout,
                          label: 'Keluar',
                          onTap: _handleLogout,
                          isDestructive: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildSettingItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(
          color: AppConstants.borderColor,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingMedium,
              vertical: 14,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      icon,
                      color: isDestructive
                          ? AppConstants.errorColor
                          : AppConstants.primaryColor,
                      size: 22,
                    ),
                    const SizedBox(width: 14),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            color: isDestructive
                                ? AppConstants.errorColor
                                : Colors.black,
                          ),
                    ),
                  ],
                ),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: AppConstants.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
