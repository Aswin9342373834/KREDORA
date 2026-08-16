import 'package:flutter/material.dart';
import '../widgets/app_colors.dart';
import '../widgets/quick_access_card.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/identity_card.dart';
import '../widgets/ai_button.dart';
import '../services/profile_service.dart';
import '../services/kyc_service.dart';
import '../services/notification_service.dart';
import '../services/identity_service.dart';
import '../services/connectivity_service.dart';
import 'profile_screen.dart';
import 'kyc_documents_screen.dart';
import 'share_identity_screen.dart';
import 'activity_log_screen.dart';
import 'settings_screen.dart';
import 'qr_scanner_screen.dart';
import 'ai_assistant_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final int _navIndex = 0;

  void _onNavTap(int index) {
    if (index == _navIndex) return;
    Widget screen;
    switch (index) {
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
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _showNotifications(List<AppNotification> notifications) {
    NotificationService.instance.markAllAsRead();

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
                const Text(
                  'Notifications',
                  style: TextStyle(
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
            if (notifications.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'No new notifications',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              )
            else
              ...notifications.take(5).map((n) {
                IconData icon = Icons.notifications_rounded;
                Color color = AppColors.primary;
                if (n.type == 'kyc') {
                  icon = Icons.verified_user_rounded;
                  color = AppColors.success;
                } else if (n.type == 'security') {
                  icon = Icons.security_rounded;
                  color = AppColors.primary;
                } else if (n.type == 'share') {
                  icon = Icons.share_rounded;
                  color = AppColors.accent;
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildNotificationTile(
                    icon: icon,
                    title: n.title,
                    message: n.message,
                    time: _formatNotificationTime(n.createdAt),
                    color: color,
                  ),
                );
              }),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  String _formatNotificationTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes.clamp(1, 60)}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inDays}d ago';
    }
  }

  Widget _buildNotificationTile({
    required IconData icon,
    required String title,
    required String message,
    required String time,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  void _showSecurityDetails() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.shield_rounded, color: AppColors.primary),
            SizedBox(width: 10),
            Text('Security Status', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• 256-bit AES Encryption Active'),
            SizedBox(height: 6),
            Text('• Hardware Keystore Binding Verified'),
            SizedBox(height: 6),
            Text('• Zero-Knowledge Identity Proofs Enabled'),
            SizedBox(height: 6),
            Text('• Serverless Gemini AI Private Channel'),
            SizedBox(height: 6),
            Text('• Biometric Vault Protected'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<UserProfile>(
          stream: ProfileService.instance.streamProfile(),
          builder: (context, profileSnap) {
            final profile = profileSnap.data ?? UserProfile.defaultProfile(null);

            return StreamBuilder<List<KycDocument>>(
              stream: KycService.instance.streamDocuments(),
              builder: (context, kycSnap) {
                final docs = kycSnap.data ?? [];
                final verifiedCount = docs.where((d) => d.isVerified).length;
                final totalCount = docs.isNotEmpty ? docs.length : 4;

                return StreamBuilder<List<AppNotification>>(
                  stream: NotificationService.instance.streamNotifications(),
                  builder: (context, notifSnap) {
                    final notifications = notifSnap.data ?? [];
                    final unreadCount = notifications.where((n) => !n.isRead).length;

                    return StreamBuilder<List<IdentityShare>>(
                      stream: IdentityService.instance.streamShares(),
                      builder: (context, sharesSnap) {
                        final shares = sharesSnap.data ?? [];
                        final activeSharesCount = shares.where((s) => s.isActive).length;

                        return SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildOfflineBanner(),
                              const SizedBox(height: 16),
                              _buildHeader(profile.fullName, notifications, unreadCount),
                              const SizedBox(height: 20),
                              IdentityCard(profile: profile, activeSharesCount: activeSharesCount),
                              const SizedBox(height: 18),
                              _buildKycStatusBanner(verifiedCount, totalCount),
                              const SizedBox(height: 24),
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Quick Access',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  AiButton(),
                                ],
                              ),
                              const SizedBox(height: 10),
                              _buildQuickGrid(),
                              const SizedBox(height: 24),
                              _buildSecurityBanner(),
                              const SizedBox(height: 24),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: KredoraBottomNav(
        currentIndex: _navIndex,
        onTap: _onNavTap,
      ),
    );
  }

  Widget _buildOfflineBanner() {
    return ValueListenableBuilder<bool>(
      valueListenable: ConnectivityService.instance.isOnlineNotifier,
      builder: (ctx, isOnline, _) {
        if (isOnline) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.only(top: 8, bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF59E0B)),
          ),
          child: const Row(
            children: [
              Icon(Icons.wifi_off_rounded, size: 18, color: Color(0xFFB45309)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "You're offline. Secure local vault mode active.",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF92400E),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(String fullName, List<AppNotification> notifications, int unreadCount) {
    final firstName = fullName.split(' ').first;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, $firstName 👋',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Welcome back to your wallet',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Stack(
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _showNotifications(notifications),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.notifications_rounded,
                    color: AppColors.textPrimary,
                    size: 22,
                  ),
                ),
              ),
            ),
            if (unreadCount > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildKycStatusBanner(int verifiedCount, int totalCount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.assignment_turned_in_rounded, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KYC Completion: $verifiedCount of $totalCount Documents',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  verifiedCount == totalCount
                      ? 'All documents verified'
                      : 'Upload remaining documents for 100% verification',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${((verifiedCount / (totalCount > 0 ? totalCount : 1)) * 100).toInt()}%',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickGrid() {
    final items = [
      _QuickItem(
        icon: Icons.auto_awesome_rounded,
        label: 'KREDORA AI',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AiAssistantScreen()),
        ),
      ),
      _QuickItem(
        icon: Icons.person_rounded,
        label: 'My Profile',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        ),
      ),
      _QuickItem(
        icon: Icons.assignment_rounded,
        label: 'KYC Docs',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const KycDocumentsScreen()),
        ),
      ),
      _QuickItem(
        icon: Icons.share_rounded,
        label: 'Share ID',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ShareIdentityScreen()),
        ),
      ),
      _QuickItem(
        icon: Icons.history_rounded,
        label: 'Activity Log',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ActivityLogScreen()),
        ),
      ),
      _QuickItem(
        icon: Icons.settings_rounded,
        label: 'Settings',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        ),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 106,
      ),
      itemCount: items.length,
      itemBuilder: (ctx, i) => QuickAccessCard(
        icon: items[i].icon,
        title: items[i].label,
        onTap: items[i].onTap,
      ),
    );
  }

  Widget _buildSecurityBanner() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _showSecurityDetails,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.2),
            ),
          ),
          child: const Row(
            children: [
              Icon(Icons.security_rounded, color: AppColors.primary, size: 30),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Security Protected',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'All your data is encrypted and protected with enterprise-grade security.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}
