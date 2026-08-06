import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/controllers/theme_controller.dart';

class ThemeSettingsScreen extends StatefulWidget {
  const ThemeSettingsScreen({super.key});
  @override
  State<ThemeSettingsScreen> createState() => _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends State<ThemeSettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white54 : AppColors.textSecondary;
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final current = ThemeController.instance.themeMode.value;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: const Text('المظهر', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _option('فاتح', 'الوضع النهاري', Icons.light_mode, ThemeMode.light, current, cardBg, textColor, subColor),
          _option('داكن', 'الوضع الليلي', Icons.dark_mode, ThemeMode.dark, current, cardBg, textColor, subColor),
          _option('تلقائي', 'حسب إعدادات جهازك', Icons.brightness_auto, ThemeMode.system, current, cardBg, textColor, subColor),
        ]),
      ),
    );
  }

  Widget _option(String title, String sub, IconData icon, ThemeMode mode, ThemeMode current, Color cardBg, Color textColor, Color subColor) {
    final selected = current == mode;
    return GestureDetector(
      onTap: () async { await ThemeController.instance.setMode(mode); setState(() {}); },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? const Color(0xFF16336B) : Colors.transparent, width: 2)),
        child: Row(children: [
          Container(width: 46, height: 46,
            decoration: BoxDecoration(
              gradient: selected ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
              color: selected ? null : const Color(0xFF16336B).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: selected ? Colors.white : const Color(0xFF16336B), size: 24)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
            Text(sub, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: subColor)),
          ])),
          if (selected) const Icon(Icons.check_circle, color: Color(0xFF16336B), size: 24),
        ]),
      ),
    );
  }
}
