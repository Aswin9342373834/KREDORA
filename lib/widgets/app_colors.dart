import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF5B2DB8);
  static const Color primaryDark = Color(0xFF3D1A8A);
  static const Color primaryLight = Color(0xFF6D3FD1);
  static const Color accent = Color(0xFF8B5CF6);

  static const Color background = Color(0xFFF8F9FC);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF0EAFA);

  static const Color textPrimary = Color(0xFF101828);
  static const Color textSecondary = Color(0xFF667085);
  static const Color textMuted = Color(0xFF98A2B3);

  static const Color success = Color(0xFF22C55E);
  static const Color successLight = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);

  static const Color border = Color(0xFFE4E7EC);
  static const Color divider = Color(0xFFF2F4F7);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF5B2DB8), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [Color(0xFF3D1A8A), Color(0xFF6D3FD1)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF5B2DB8), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
