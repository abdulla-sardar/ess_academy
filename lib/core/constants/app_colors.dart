import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ===== ESS Royal Academy =====
  // مستوحاة من اللوكو: أسد أزرق ملكي + خلفية عاجية + لمسات ذهبية
  // أزرق كحلي ملكي (اللون الأساسي للبراند)
  static const Color primary = Color(0xFF16336B);       // كحلي ملكي
  static const Color primaryLight = Color(0xFF6E8FC9);  // أزرق فاتح
  static const Color primaryDark = Color(0xFF0E2350);   // كحلي عميق
  static const Color royal = Color(0xFF2C5AAB);         // أزرق ملكي (طرف التدرّج)
  static const Color primarySurface = Color(0xFFE8EEF9);

  // الذهبي (لمسات الفخامة)
  static const Color accent = Color(0xFFC9A227);        // ذهبي
  static const Color accentLight = Color(0xFFE3C766);   // ذهبي فاتح
  static const Color accentDark = Color(0xFFB5912A);    // ذهبي غامق
  static const Color cyan = Color(0xFF2C5AAB);          // (إبقاء للتوافق) → أزرق ملكي

  static const Color white = Color(0xFFFFFFFF);
  // خلفية عاجية/كريمية دافئة + سطح أبيض دافئ
  static const Color background = Color(0xFFF5F0E6);    // عاجي
  static const Color surface = Color(0xFFFFFDF8);       // أبيض دافئ
  static const Color divider = Color(0xFFEFE7D6);       // فاصل عاجي

  static const Color textPrimary = Color(0xFF16213E);   // حبر كحلي
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFFA39574);      // بيج هادئ
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  static const Color success = Color(0xFF1B7A52);       // أخضر هادئ راقٍ
  static const Color successLight = Color(0xFFE6F2EC);
  static const Color warning = Color(0xFFC9A227);       // ذهبي بدل البرتقالي
  static const Color warningLight = Color(0xFFFAF1D8);
  static const Color error = Color(0xFFB23A3A);
  static const Color errorLight = Color(0xFFF7E9E9);

  // Dark mode — كحلي ليلي
  static const Color darkBackground = Color(0xFF0B1830);
  static const Color darkSurface = Color(0xFF132544);

  // Gradients — البطل: كحلي → أزرق ملكي
  static const List<Color> primaryGradient = [Color(0xFF16336B), Color(0xFF2C5AAB)];
  static const List<Color> royalGradient = [Color(0xFF0E2350), Color(0xFF16336B), Color(0xFF21478F)];
  static const List<Color> goldGradient = [Color(0xFFE3C766), Color(0xFFC9A227)];
  // (إبقاء للتوافق مع كود قديم)
  static const List<Color> auroraGradient = [Color(0xFF0E2350), Color(0xFF16336B), Color(0xFF2C5AAB)];
}
