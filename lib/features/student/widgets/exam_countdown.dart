import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/firestore_service.dart';

/// نموذج امتحان واحد
class _Exam {
  final String subject;
  final String dayName;
  final DateTime date;
  final String branch; // 'علمي' | 'أدبي' | 'الكل'
  const _Exam(this.subject, this.dayName, this.date, this.branch);
}

/// الجدول الرسمي الوزاري 2025-2026 (الخولي الأول) — مدمج بالتطبيق
/// الوقت 7:30 صباحاً لكل الامتحانات
final List<_Exam> _officialSchedule = [
  _Exam('الأحياء', 'الأحد', DateTime(2026, 6, 14, 7, 30), 'علمي'),
  _Exam('التاريخ', 'الأحد', DateTime(2026, 6, 14, 7, 30), 'أدبي'),
  _Exam('اللغة الكوردية', 'الأربعاء', DateTime(2026, 6, 17, 7, 30), 'الكل'),
  _Exam('الرياضيات', 'الأحد', DateTime(2026, 6, 21, 7, 30), 'الكل'),
  _Exam('اللغة العربية', 'الأربعاء', DateTime(2026, 6, 24, 7, 30), 'الكل'),
  _Exam('الكيمياء', 'الأحد', DateTime(2026, 6, 28, 7, 30), 'علمي'),
  _Exam('الاقتصاد', 'الأحد', DateTime(2026, 6, 28, 7, 30), 'أدبي'),
  _Exam('اللغة الإنكليزية', 'الأربعاء', DateTime(2026, 7, 1, 7, 30), 'الكل'),
  _Exam('الفيزياء', 'الأحد', DateTime(2026, 7, 5, 7, 30), 'علمي'),
  _Exam('الجغرافيا', 'الأحد', DateTime(2026, 7, 5, 7, 30), 'أدبي'),
  _Exam('التركماني/السرياني/المسيحي', 'الأربعاء', DateTime(2026, 7, 8, 7, 30), 'الكل'),
];

/// بطاقة عداد الامتحان الوزاري + الأيام المتبقية للمواد
class ExamCountdownCard extends StatefulWidget {
  const ExamCountdownCard({super.key});

  @override
  State<ExamCountdownCard> createState() => _ExamCountdownCardState();
}

class _ExamCountdownCardState extends State<ExamCountdownCard> {
  Timer? _timer;
  Duration _remaining = Duration.zero;
  String _branch = '';
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadBranch();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  Future<void> _loadBranch() async {
    final data = await FirestoreService.getCurrentUserData();
    if (mounted) {
      setState(() {
      _branch = (data?['branch'] ?? '').toString();
      _loaded = true;
    });
    }
  }

  List<_Exam> get _myExams {
    final list = _officialSchedule.where((e) {
      if (_branch.isEmpty) return true;
      return e.branch == _branch || e.branch == 'الكل';
    }).toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  _Exam? get _nextExam {
    final now = DateTime.now();
    for (final e in _myExams) {
      if (e.date.isAfter(now)) return e;
    }
    return null;
  }

  void _tick() {
    final next = _nextExam;
    if (next != null && mounted) {
      final diff = next.date.difference(DateTime.now());
      setState(() => _remaining = diff.isNegative ? Duration.zero : diff);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const SizedBox.shrink();
    return Column(children: [
      _countdownCard(context),
      const SizedBox(height: 20),
      _remainingDaysSection(context),
    ]);
  }

  Widget _countdownCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final next = _nextExam;
    final days = _remaining.inDays;
    final hours = _remaining.inHours % 24;
    final mins = _remaining.inMinutes % 60;
    final secs = _remaining.inSeconds % 60;

    final subject = next?.subject ?? 'انتهت الامتحانات 🎉';
    final dateStr = next != null ? _fmtDate(next.date) : '';

    final gradColors = isDark
      ? [const Color(0xFF1A1D2E), const Color(0xFF2D1B4E)]
      : [const Color(0xFF16336B), const Color(0xFF2C5AAB)];
    final labelColor = isDark ? const Color(0xFF9D7BEA) : Colors.white.withValues(alpha: 0.85);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: gradColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: const Color(0xFF16336B).withValues(alpha: 0.3), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Column(children: [
        Text('الامتحان القادم',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: labelColor, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text(next != null ? 'امتحان مادة $subject' : subject,
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
        if (dateStr.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
            child: Text('📅 $dateStr',
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white)),
          ),
        ],
        const SizedBox(height: 18),
        if (next != null)
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _timeBox(days.toString().padLeft(2, '0'), 'أيام', labelColor),
            _timeBox(hours.toString().padLeft(2, '0'), 'ساعات', labelColor),
            _timeBox(mins.toString().padLeft(2, '0'), 'دقائق', labelColor),
            _timeBox(secs.toString().padLeft(2, '0'), 'ثواني', labelColor),
          ]),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, child: ElevatedButton.icon(
          onPressed: () => _showSchedule(context),
          icon: const Icon(Icons.calendar_month, size: 18, color: Colors.white),
          label: const Text('الجدول الرسمي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, color: Colors.white)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0),
        )),
      ]),
    );
  }

  Widget _timeBox(String value, String label, Color labelColor) {
    return Container(
      width: 68,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(children: [
        Text(value, style: const TextStyle(fontFamily: 'Cairo', fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 10, color: labelColor)),
      ]),
    );
  }

  Widget _remainingDaysSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final now = DateTime.now();
    final upcoming = _myExams.where((e) => e.date.isAfter(now)).toList();

    if (upcoming.isEmpty) return const SizedBox.shrink();
    final maxDays = upcoming.map((e) => e.date.difference(now).inDays).fold<int>(1, (a, b) => b > a ? b : a);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.trending_up, color: Color(0xFF10B981), size: 20),
          const SizedBox(width: 8),
          Text('الأيام المتبقية للمواد', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
        ]),
        const SizedBox(height: 14),
        ...upcoming.map((e) {
          final daysLeft = e.date.difference(now).inDays + 1;
          final ratio = (daysLeft / maxDays).clamp(0.05, 1.0);
          final color = daysLeft <= 7 ? const Color(0xFFEF4444)
            : daysLeft <= 20 ? const Color(0xFFF59E0B)
            : const Color(0xFF6366F1);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(e.subject, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: textColor)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                  child: Text('$daysLeft يوم', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: color)),
                ),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(value: ratio, minHeight: 7,
                  backgroundColor: color.withValues(alpha: 0.12), color: color),
              ),
            ]),
          );
        }),
      ]),
    );
  }

  void _showSchedule(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ScheduleSheet(exams: _myExams),
    );
  }

  String _fmtDate(DateTime d) {
    final h = d.hour > 12 ? d.hour - 12 : (d.hour == 0 ? 12 : d.hour);
    final ampm = d.hour >= 12 ? 'م' : 'ص';
    return '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')} • $h:${d.minute.toString().padLeft(2,'0')} $ampm';
  }
}

class _ScheduleSheet extends StatelessWidget {
  final List<_Exam> exams;
  const _ScheduleSheet({required this.exams});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final bgGrad = isDark
      ? [const Color(0xFF13111C), const Color(0xFF1E1B2E)]
      : [const Color(0xFF16336B), const Color(0xFF0E2350)];
    final sheetBg = isDark ? const Color(0xFF1A1820) : Colors.white;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(
            color: isDark ? Colors.white24 : Colors.black12, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(gradient: LinearGradient(colors: bgGrad), borderRadius: BorderRadius.circular(14)),
            child: const Text('الجدول الرسمي', textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(flex: 2, child: Text('اليوم', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? Colors.white60 : Colors.black54))),
            Expanded(flex: 3, child: Text('المادة', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? Colors.white60 : Colors.black54))),
            Expanded(flex: 2, child: Text('التاريخ', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? Colors.white60 : Colors.black54))),
          ]),
          const SizedBox(height: 6),
          Flexible(child: ListView.builder(
            shrinkWrap: true,
            itemCount: exams.length,
            itemBuilder: (context, i) {
              final e = exams[i];
              final done = e.date.isBefore(now);
              final dateStr = '${e.date.month.toString().padLeft(2,'0')}/${e.date.day.toString().padLeft(2,'0')}';
              final activeColor = isDark ? Colors.white : Colors.black87;
              final doneColor = isDark ? Colors.white30 : Colors.black26;
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: isDark ? Colors.white10 : Colors.black12))),
                child: Row(children: [
                  Expanded(flex: 2, child: Text(e.dayName, textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: done ? doneColor : (isDark ? Colors.white70 : Colors.black54)))),
                  Expanded(flex: 3, child: Text(e.subject, textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700,
                      color: done ? doneColor : activeColor,
                      decoration: done ? TextDecoration.lineThrough : null))),
                  Expanded(flex: 2, child: Text(dateStr, textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: done ? doneColor : (isDark ? Colors.white70 : Colors.black54)))),
                ]),
              );
            },
          )),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إغلاق', style: TextStyle(fontFamily: 'Cairo', color: isDark ? Colors.white54 : Colors.black45)),
          )),
        ]),
      ),
    );
  }
}
