import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/firestore_service.dart';
import 'lecture_player_screen.dart';
import 'quiz_screen.dart';

/// عرض محتوى الصف الداخلي للطالب المعتمد
class InternalClassViewScreen extends StatelessWidget {
  final Map<String, dynamic> classData;
  const InternalClassViewScreen({super.key, required this.classData});

  String get _classId => classData['id'];
  String get _subject => classData['subject'] ?? '';
  static const Color _color = Color(0xFF16336B);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Text(classData['title'] ?? 'الصف', style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
            Text('${classData['teacherName'] ?? ''} • ${classData['subject'] ?? ''}',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white.withValues(alpha: 0.85))),
          ]),
          centerTitle: true,
          flexibleSpace: Container(decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        body: StreamBuilder<List<Map<String, dynamic>>>(
          stream: FirestoreService.privateSections(_classId),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
            final sections = snap.data!;
            if (sections.isEmpty) {
              return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.folder_open, size: 60, color: _color.withValues(alpha: 0.3)),
                const SizedBox(height: 12),
                Text('ما في محتوى بعد', style: TextStyle(fontFamily: 'Cairo', fontSize: 15,
                  color: (isDark ? Colors.white : AppColors.textPrimary).withValues(alpha: 0.6))),
              ]));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sections.length,
              itemBuilder: (context, i) => _sectionCard(context, sections[i], isDark),
            );
          },
        ),
      ),
    );
  }

  Widget _sectionCard(BuildContext context, Map<String, dynamic> section, bool isDark) {
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)]),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          leading: Container(width: 40, height: 40,
            decoration: BoxDecoration(color: _color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.folder, color: _color, size: 20)),
          title: Text(section['title'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
          children: [
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: FirestoreService.privateItems(_classId, section['id']),
              builder: (context, snap) {
                final items = snap.data ?? [];
                if (items.isEmpty) {
                  return Padding(padding: const EdgeInsets.all(16),
                    child: Text('لا يوجد محتوى', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: textColor.withValues(alpha: 0.4))));
                }
                return Column(children: items.map((it) => _itemTile(context, it, textColor)).toList());
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemTile(BuildContext context, Map<String, dynamic> item, Color textColor) {
    IconData icon; Color c; String typeLabel;
    switch (item['type']) {
      case 'video': icon = Icons.play_circle_fill; c = const Color(0xFF16336B); typeLabel = 'محاضرة محمية 🔒'; break;
      case 'pdf': icon = Icons.picture_as_pdf; c = const Color(0xFF2C5AAB); typeLabel = 'ملف PDF'; break;
      default: icon = Icons.quiz; c = const Color(0xFF06B6D4); typeLabel = 'اختبار';
    }
    return InkWell(
      onTap: () => _openItem(context, item),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(children: [
          Container(width: 40, height: 40,
            decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: c, size: 22)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item['title'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
            Text(typeLabel, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: textColor.withValues(alpha: 0.5))),
          ])),
          Icon(Icons.chevron_left, color: textColor.withValues(alpha: 0.3), size: 20),
        ]),
      ),
    );
  }

  void _openItem(BuildContext context, Map<String, dynamic> item) {
    final type = item['type'];
    if (type == 'quiz') {
      final rawQuestions = (item['questions'] as List?) ?? [];
      final questions = rawQuestions.map((q) => Map<String, dynamic>.from(q as Map)).toList();
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => QuizScreen(
          title: item['title']?.toString() ?? 'اختبار',
          color: _color,
          quizId: item['id']?.toString(),
          subject: _subject,
          questions: questions,
        )));
    } else {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => LecturePlayerScreen(
          title: item['title']?.toString() ?? '',
          type: type == 'pdf' ? 'pdf' : 'video',
          color: _color,
          url: item['url']?.toString() ?? '',
          protected: item['protected'] == true, // الفيديو المرفوع محمي دائماً
        )));
    }
  }
}
