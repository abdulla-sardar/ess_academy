import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();
  static const String _fontFamily = 'Cairo';

  static const TextStyle displayLarge = TextStyle(fontFamily: _fontFamily, fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.3);
  static const TextStyle headlineLarge = TextStyle(fontFamily: _fontFamily, fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.4);
  static const TextStyle headlineMedium = TextStyle(fontFamily: _fontFamily, fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary, height: 1.4);
  static const TextStyle headlineSmall = TextStyle(fontFamily: _fontFamily, fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary, height: 1.4);
  static const TextStyle bodyLarge = TextStyle(fontFamily: _fontFamily, fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textPrimary, height: 1.6);
  static const TextStyle bodyMedium = TextStyle(fontFamily: _fontFamily, fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.6);
  static const TextStyle bodySmall = TextStyle(fontFamily: _fontFamily, fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textHint, height: 1.5);
  static const TextStyle buttonText = TextStyle(fontFamily: _fontFamily, fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.white, letterSpacing: 0.5);
  static const TextStyle labelMedium = TextStyle(fontFamily: _fontFamily, fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary, letterSpacing: 0.3);
}
