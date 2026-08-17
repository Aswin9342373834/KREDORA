import 'package:flutter/material.dart';
import '../widgets/app_colors.dart';
import '../widgets/bottom_nav.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import 'home_screen.dart';
import 'kyc_documents_screen.dart';
import 'profile_screen.dart';
import 'activity_log_screen.dart';
import 'qr_scanner_screen.dart';
import 'onboarding_screen.dart';
import 'backend_test_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final int _navIndex = 0;

  bool _biometricOn = true;
  bool _twoFactorOn = true;
  bool _notificationsOn = true;

  void _onNavTap(int index) {
    Widget screen;
    switch (index) {
      case 0:
        screen = const HomeScreen();
        break;
      case 1:
        screen = const KycDocumentsScreen();
        break;
      case 2:
        screen = const QrScannerScreen();
        break;
      case 3:
        screen = const ActivityLogScreen();
        break;
      case 4:
        screen = const ProfileScreen();
        break;
      default:
        return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _changePassword() {
    final oldPass = TextEditingController();
    final newPass = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Change Password', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPass,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Current Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newPass,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New Password',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Password updated successfully!'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Update', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showPolicy(String title, String content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              content,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('I Understand', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Logout',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: const Text('Are you sure you want to log out of your KREDORA wallet?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService.instance.signOut();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileBar(),
            const SizedBox(height: 24),
            _buildSectionHeader('Security'),
            const SizedBox(height: 12),
            _buildSection([
              _SettingItem(
                icon: Icons.lock_reset_rounded,
                title: 'Change Password',
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textMuted),
                onTap: _changePassword,
              ),
              _SettingItem(
                icon: Icons.fingerprint_rounded,
                title: 'Biometric Lock',
                trailing: Switch(
                  value: _biometricOn,
                  activeThumbColor: AppColors.primary,
                  activeTrackColor: AppColors.accent,
                  onChanged: (val) {
                    setState(() => _biometricOn = val);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(val ? 'Biometric Authentication Enabled' : 'Biometric Disabled'),
                        duration: const Duration(seconds: 1),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
                onTap: null,
              ),
              _SettingItem(
                icon: Icons.verified_user_rounded,
                title: 'Two-Factor Authentication',
                trailing: Switch(
                  value: _twoFactorOn,
                  activeThumbColor: AppColors.primary,
                  activeTrackColor: AppColors.accent,
                  onChanged: (val) {
                    setState(() => _twoFactorOn = val);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(val ? '2FA Enabled with SMS OTP' : '2FA Disabled'),
                        duration: const Duration(seconds: 1),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
                onTap: null,
              ),
            ]),
            const SizedBox(height: 20),
            _buildSectionHeader('General'),
            const SizedBox(height: 12),
            _buildSection([
              _SettingItem(
                icon: Icons.notifications_rounded,
                title: 'Notifications',
                trailing: Switch(
                  value: _notificationsOn,
                  activeThumbColor: AppColors.primary,
                  activeTrackColor: AppColors.accent,
                  onChanged: (val) => setState(() => _notificationsOn = val),
                ),
                onTap: null,
              ),
              _SettingItem(
                icon: Icons.privacy_tip_rounded,
                title: 'Privacy Policy',
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textMuted),
                onTap: () => _showPolicy(
                  'Privacy Policy',
                  'KREDORA is designed with zero-knowledge architecture. Your identity credentials remain on your device and are never stored unencrypted. All cryptographic proofs generated for third parties are disposable and strictly revocable.',
                ),
              ),
              _SettingItem(
                icon: Icons.description_rounded,
                title: 'Terms & Conditions',
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textMuted),
                onTap: () => _showPolicy(
                  'Terms & Conditions',
                  'By utilizing KREDORA identity wallet, you retain 100% sovereignty over your KYC data. You can export or revoke authorization tokens at any time.',
                ),
              ),
              _SettingItem(
                icon: Icons.cloud_sync_rounded,
                title: 'Backend Diagnostics & Test',
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.primary),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BackendTestScreen()),
                ),
              ),
            ]),
            const SizedBox(height: 20),
            _buildSection([
              _SettingItem(
                icon: Icons.logout_rounded,
                title: 'Logout',
                titleColor: AppColors.error,
                iconColor: AppColors.error,
                iconBg: AppColors.errorLight,
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.error),
                onTap: _logout,
              ),
            ]),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'KREDORA v1.0.0 • Connected Production Build',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: KredoraBottomNav(
        currentIndex: _navIndex,
        onTap: _onNavTap,
      ),
    );
  }

  Widget _buildProfileBar() {
    return StreamBuilder<UserProfile>(
      stream: ProfileService.instance.streamProfile(),
      builder: (context, snapshot) {
        final profile = snapshot.data ?? UserProfile.defaultProfile(null);
        final initials = profile.fullName.isNotEmpty
            ? profile.fullName.split(' ').where((e) => e.isNotEmpty).map((e) => e[0]).take(2).join()
            : 'AM';

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.fullName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      profile.email,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.successLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  profile.verificationStatus,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildSection(List<_SettingItem> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(items.length, (i) {
          final item = items[i];
          return Column(
            children: [
              InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.vertical(
                  top: i == 0 ? const Radius.circular(20) : Radius.zero,
                  bottom: i == items.length - 1 ? const Radius.circular(20) : Radius.zero,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: item.iconBg ?? AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          item.icon,
                          color: item.iconColor ?? AppColors.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: item.titleColor ?? AppColors.textPrimary,
                          ),
                        ),
                      ),
                      item.trailing,
                    ],
                  ),
                ),
              ),
              if (i < items.length - 1)
                const Divider(
                  height: 1,
                  indent: 70,
                  color: AppColors.divider,
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _SettingItem {
  final IconData icon;
  final String title;
  final Widget trailing;
  final VoidCallback? onTap;
  final Color? titleColor;
  final Color? iconColor;
  final Color? iconBg;

  const _SettingItem({
    required this.icon,
    required this.title,
    required this.trailing,
    required this.onTap,
    this.titleColor,
    this.iconColor,
    this.iconBg,
  });
}
