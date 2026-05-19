// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  static const Color primary = Color(0xFF1565C0);
  static const Color primaryLight = Color(0xFFEEF4FF);
  static const Color primaryBorder = Color(0xFFC7D9FF);
  static const Color scaffold = Color(0xFFF3F4F6);
  static const Color white = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF8FAFC);
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderLight = Color(0xFFF0F2F5);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textMuted = Color(0xFF374151);
  static const Color success = Color(0xFF16A34A);
  static const Color successLight = Color(0xFFEDF7EE);
  static const Color error = Color(0xFFDC2626);
  static const Color errorLight = Color(0xFFFEF2F2);
  static const Color errorBorder = Color(0xFFFECACA);
  static const Color warning = Color(0xFFF59E0B);
  static const Color userBubble = Color(0xFFEEF4FF);
  static const Color botBubble = Color(0xFFFFFFFF);
  static const Color typingDot = Color(0xFFB0B8C9);
  static const Color avatarGradientStart = Color(0xFFa78bfa);
  static const Color avatarGradientEnd = Color(0xFF60a5fa);
  static const Color chipBg = Color(0xFFF3F4F6);
  static const Color green = Color(0xFF22C55E);
  static const Color inputBg = Color(0xFFF3F4F6);
}

class AppTheme {
  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.scaffold,
        fontFamily: 'SF Pro',
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          titleTextStyle: TextStyle(
            fontFamily: 'SF Pro',
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(
              fontFamily: 'SF Pro',
              fontSize: 14,
              color: AppColors.textPrimary),
          bodyMedium: TextStyle(
              fontFamily: 'SF Pro',
              fontSize: 13,
              color: AppColors.textSecondary),
          bodySmall: TextStyle(
              fontFamily: 'SF Pro',
              fontSize: 11,
              color: AppColors.textTertiary),
        ),
      );
}
