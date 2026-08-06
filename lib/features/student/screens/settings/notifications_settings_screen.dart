import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../services/storage_service.dart';
import '../../../../services/notification_service.dart';

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});
  @override
  State<NotificationsSettingsScreen> createState() => _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState extends State<NotificationsSettingsScreen> {
  late bool _newLectures, _quizzes, _results, _announcements, _leaderboard;

  @override
  void initState() {
    super.initState();
    _newLectures = StorageService.getBool('notif_lectures', def: true);
    _quizzes = StorageService.getBool('notif_quizzes', def: true);
    _results = StorageService.getBool('notif_results', def: true);
    _announcements = StorageService.getBool('notif_announce', def: true);
    _leaderboard = StorageService.getBool('notif_leaderboard', def: false);
  }

  /// يحفظ المفتاح محلياً + يشترك/يفك اشتراك موضوع FCM فعلياً
  Future<void> _toggle(String key, bool value, void Function(bool) setLocal) async {
    setState(() => setLocal(value));
    await StorageService.setBool2(key, value);
    await NotificationService.setTopic(key, value);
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
          title: const Text('الإشعارات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _tile('محاضرات جديدة', 'إشعار عند رفع محاضرة جديدة', Icons.play_circle_outline, _newLectures, (v) => _toggle('notif_lectures', v, (x) => _newLectures = x), cardBg, textColor, subColor),
          _tile('الاختبارات', 'تذكير بالاختبارات القادمة', Icons.quiz_outlined, _quizzes, (v) => _toggle('notif_quizzes', v, (x) => _quizzes = x), cardBg, textColor, subColor),
          _tile('النتائج', 'إشعار عند ظهور نتيجة', Icons.assessment_outlined, _results, (v) => _toggle('notif_results', v, (x) => _results = x), cardBg, textColor, subColor),
          _tile('الإعلانات', 'إعلانات المدرسين والإدارة', Icons.campaign_outlined, _announcements, (v) => _toggle('notif_announce', v, (x) => _announcements = x), cardBg, textColor, subColor),
          _tile('المراتب', 'إشعار عند تغير ترتيبك', Icons.emoji_events_outlined, _leaderboard, (v) => _toggle('notif_leaderboard', v, (x) => _leaderboard = x), cardBg, textColor, subColor),
        ]),
      ),
    );
  }

  Widget _tile(String title, String sub, IconData icon, bool value, void Function(bool) onChanged, Color cardBg, Color textColor, Color subColor) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16)),
    child: Row(children: [
      Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFF16336B).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: const Color(0xFF16336B), size: 22)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
        Text(sub, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: subColor)),
      ])),
      Switch(value: value, onChanged: onChanged, activeThumbColor: const Color(0xFF16336B)),
    ]),
  );
}
