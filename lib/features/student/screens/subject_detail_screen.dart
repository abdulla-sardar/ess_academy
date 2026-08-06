import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/firestore_service.dart';
import 'course_view_screen.dart';

/// شاشة المادة للطالب — تعرض قائمة المدرّسين (الكورسات) لهذه المادة
class SubjectDetailScreen extends StatelessWidget {
  final String title;
  final Color color;
  final IconData icon;
  final String branch;

  const SubjectDetailScreen({
    super.key,
    required this.title,
    required this.color,
    required this.icon,
    this.branch = 'علمي',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        body: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverAppBar(
              expandedHeight: 170,
              pinned: true,
              backgroundColor: color,
              iconTheme: const IconThemeData(color: AppColors.white),
              title: Text(title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.white)),
              centerTitle: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: [color, color.withValues(alpha: 0.75)]),
                  ),
                  child: SafeArea(
                    child: Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Container(
                          width: 64, height: 64,
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(18)),
                          child: Icon(icon, color: AppColors.white, size: 32)),
                        const SizedBox(height: 10),
                        Text('اختر مدرّسك', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.white.withValues(alpha: 0.9))),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ],
          body: StreamBuilder<List<Map<String, dynamic>>>(
            stream: FirestoreService.coursesForSubject(title, track: branch),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
              }
              final courses = snap.data!;
              if (courses.isEmpty) {
                return _empty(context, isDark);
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: courses.length,
                itemBuilder: (context, i) => _teacherCard(context, courses[i], isDark),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _teacherCard(BuildContext context, Map<String, dynamic> course, bool isDark) {
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final teacherName = course['teacherName'] ?? 'أستاذ';
    final initial = teacherName.toString().isNotEmpty ? teacherName.toString()[0] : 'أ';

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => CourseViewScreen(
          courseId: course['id'], teacherName: teacherName.toString(),
          subject: title, color: color))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)]),
        child: Row(children: [
          Container(
            width: 54, height: 54,
            decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.6)])),
            child: Center(child: Text(initial,
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white))),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(teacherName.toString(), style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
            const SizedBox(height: 2),
            Text('أستاذ $title', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: textColor.withValues(alpha: 0.6))),
          ])),
          Icon(Icons.chevron_left, color: textColor.withValues(alpha: 0.4)),
        ]),
      ),
    );
  }

  Widget _empty(BuildContext context, bool isDark) {
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.person_off_outlined, size: 64, color: textColor.withValues(alpha: 0.3)),
      const SizedBox(height: 14),
      Text('ما في مدرّسين لهذه المادة بعد', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: textColor.withValues(alpha: 0.6))),
      const SizedBox(height: 4),
      Text('راجع لاحقاً', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: textColor.withValues(alpha: 0.4))),
    ]));
  }
}
