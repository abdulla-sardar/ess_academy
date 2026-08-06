import 'package:flutter/material.dart';
import 'app_colors.dart';

/// نظام التصميم الموحّد — ESS Royal Academy
/// مسافات، زوايا، وظلال ناعمة محايدة (إحساس iOS).
class AppDesign {
  AppDesign._();

  // ===== المسافات =====
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;

  // ===== الزوايا (squircle ناعمة) =====
  static const double rSm = 14;
  static const double rMd = 18;
  static const double rLg = 22;
  static const double rXl = 28;
  static const Radius radLg = Radius.circular(rLg);

  // ===== الظلال الناعمة المحايدة =====
  /// ظل كارت خفيف جداً — عمق ناعم بدون لون صارخ.
  static List<BoxShadow> softShadow({bool dark = false}) => [
        BoxShadow(
          color: Colors.black.withValues(alpha: dark ? 0.30 : 0.05),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: dark ? 0.20 : 0.035),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ];

  /// ظل ملوّن خفيف لكارت بطل (يأخذ لون العنصر).
  static List<BoxShadow> glowShadow(Color color, {double opacity = 0.32}) => [
        BoxShadow(
          color: color.withValues(alpha: opacity),
          blurRadius: 26,
          offset: const Offset(0, 12),
        ),
      ];

  // ===== تدرّجات جاهزة =====
  static const LinearGradient royal = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: AppColors.royalGradient,
  );

  static const LinearGradient gold = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: AppColors.goldGradient,
  );

  /// تدرّج كحلي→ملكي قياسي.
  static const LinearGradient primary = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: AppColors.primaryGradient,
  );
}
