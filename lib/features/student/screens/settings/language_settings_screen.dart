import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../services/storage_service.dart';

class LanguageSettingsScreen extends StatefulWidget {
  const LanguageSettingsScreen({super.key});
  @override
  State<LanguageSettingsScreen> createState() => _LanguageSettingsScreenState();
}

class _LanguageSettingsScreenState extends State<LanguageSettingsScreen> {
  String _lang = 'ar';

  @override
  void initState() {
    super.initState();
    final saved = StorageService.getString('app_lang');
    if (saved.isNotEmpty) _lang = saved;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white54 : AppColors.textSecondary;
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: const Text('اللغة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Container(
            margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF2C5AAB).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: const Row(children: [
              Icon(Icons.info_outline, color: Color(0xFF2C5AAB), size: 18),
              SizedBox(width: 8),
              Expanded(child: Text('الترجمة الكاملة قريباً، حالياً العربية متاحة',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Color(0xFF2C5AAB), fontWeight: FontWeight.w600))),
            ]),
          ),
          _option('العربية', 'Arabic', '🇮🇶', 'ar', cardBg, textColor, subColor),
          _option('English', 'الإنجليزية', '🇬🇧', 'en', cardBg, textColor, subColor),
          _option('کوردی', 'الكردية', '☀️', 'ku', cardBg, textColor, subColor),
        ]),
      ),
    );
  }

  Widget _option(String title, String sub, String flag, String code, Color cardBg, Color textColor, Color subColor) {
    final selected = _lang == code;
    return GestureDetector(
      onTap: () { setState(() => _lang = code); StorageService.setString('app_lang', code); },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? const Color(0xFF16336B) : Colors.transparent, width: 2)),
        child: Row(children: [
          Text(flag, style: const TextStyle(fontSize: 28)),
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
