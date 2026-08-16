import 'package:flutter/material.dart';
import '../widgets/app_colors.dart';
import '../widgets/activity_item.dart';
import '../widgets/bottom_nav.dart';
import 'home_screen.dart';
import 'kyc_documents_screen.dart';
import 'profile_screen.dart';
import 'qr_scanner_screen.dart';

class ActivityLogScreen extends StatefulWidget {
  const ActivityLogScreen({super.key});

  @override
  State<ActivityLogScreen> createState() => _ActivityLogScreenState();
}

class _ActivityLogScreenState extends State<ActivityLogScreen> {
  final int _navIndex = 3;
  String _selectedFilter = 'All';

  void _onNavTap(int index) {
    if (index == _navIndex) return;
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

  void _openFilterDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filter Activities', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: ['All', 'Security', 'Documents', 'Shares'].map((filter) {
                final isSelected = _selectedFilter == filter;
                return ChoiceChip(
                  label: Text(filter),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w700),
                  onSelected: (val) {
                    if (val) {
                      setState(() => _selectedFilter = filter);
                      Navigator.pop(ctx);
                    }
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _showActivityReceipt(_ActivityData activity) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: activity.iconBg, borderRadius: BorderRadius.circular(12)),
              child: Icon(activity.icon, color: activity.iconColor, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(activity.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Timestamp: ${activity.time}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text('Details: ${activity.subtitle.isNotEmpty ? activity.subtitle : "Completed via secure biometric prompt"}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 8),
            const Text('Transaction Hash: 0x8f2a...c391', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  final List<_ActivityData> _activities = const [
    _ActivityData(
      icon: Icons.person_rounded,
      title: 'Profile Updated',
      subtitle: 'Name & Address verified',
      time: '20 May, 10:30 AM',
      iconColor: AppColors.primary,
      iconBg: AppColors.surface,
    ),
    _ActivityData(
      icon: Icons.badge_rounded,
      title: 'Document Added',
      subtitle: 'Aadhaar Card (UIDAI verified)',
      time: '18 May, 4:15 PM',
      iconColor: Color(0xFF0891B2),
      iconBg: Color(0xFFE0F2FE),
    ),
    _ActivityData(
      icon: Icons.share_rounded,
      title: 'Identity Shared',
      subtitle: 'Company XYZ (One-time proof)',
      time: '17 May, 11:20 AM',
      iconColor: Color(0xFF059669),
      iconBg: Color(0xFFD1FAE5),
    ),
    _ActivityData(
      icon: Icons.login_rounded,
      title: 'Login Successful',
      subtitle: 'Biometric + OTP authenticated',
      time: '16 May, 9:45 AM',
      iconColor: Color(0xFF7C3AED),
      iconBg: Color(0xFFEDE9FE),
    ),
    _ActivityData(
      icon: Icons.lock_reset_rounded,
      title: 'Password Changed',
      subtitle: 'Security credentials renewed',
      time: '15 May, 7:30 PM',
      iconColor: Color(0xFFD97706),
      iconBg: Color(0xFFFEF3C7),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary),
        ),
        title: const Text(
          'Activity Log',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: _openFilterDialog,
            icon: const Icon(Icons.filter_list_rounded,
                color: AppColors.textSecondary),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryBanner(),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$_selectedFilter Activities',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: _openFilterDialog,
                  child: Text('Filter: $_selectedFilter', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: _activities.length,
                itemBuilder: (ctx, i) {
                  final a = _activities[i];
                  return GestureDetector(
                    onTap: () => _showActivityReceipt(a),
                    child: ActivityItem(
                      icon: a.icon,
                      title: a.title,
                      subtitle: a.subtitle,
                      time: a.time,
                      iconColor: a.iconColor,
                      iconBg: a.iconBg,
                    ),
                  );
                },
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

  Widget _buildSummaryBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('12', 'This Month'),
          _buildDivider(),
          _buildStatItem('3', 'Documents'),
          _buildDivider(),
          _buildStatItem('5', 'Shares'),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 36,
      color: AppColors.divider,
    );
  }
}

class _ActivityData {
  final IconData icon;
  final String title;
  final String subtitle;
  final String time;
  final Color iconColor;
  final Color iconBg;

  const _ActivityData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.iconColor,
    required this.iconBg,
  });
}
