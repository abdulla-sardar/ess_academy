import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/subject_styles.dart';
import '../../../core/constants/schools_data.dart';
import '../../../services/firestore_service.dart';
import 'subject_detail_screen.dart';
import 'course_view_screen.dart';
import 'lecture_player_screen.dart';

/// بحث عام: مواد + مدرّسين/كورسات + محاضرات
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  Timer? _debounce;

  String _query = '';
  String _branch = 'علمي';
  List<String> _allSubjects = [];

  List<String> _subjectResults = [];
  List<Map<String, dynamic>> _courseResults = [];
  List<Map<String, dynamic>> _lectureResults = [];
  bool _loading = false;
  bool _searched = false;

  @override
  void initState() {
    super.initState();
    _loadUserSubjects();
  }

  Future<void> _loadUserSubjects() async {
    final data = await FirestoreService.getCurrentUserData();
    final branch = (data?['branch'] ?? 'علمي').toString();
    final religion = (data?['religion'] ?? 'مسلم').toString();
    if (!mounted) return;
    setState(() {
      _branch = branch;
      _allSubjects = SchoolsData.getSubjectsForStudent(branch: branch, religion: religion);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    setState(() => _query = v.trim());
    if (v.trim().isEmpty) {
      setState(() {
        _searched = false;
        _subjectResults = [];
        _courseResults = [];
        _lectureResults = [];
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), _runSearch);
  }

  Future<void> _runSearch() async {
    final q = _query;
    if (q.isEmpty) return;
    setState(() { _loading = true; _searched = true; });

    // المواد: فلترة محلية فورية
    final subjects = _allSubjects.where((s) => s.contains(q)).toList();

    // الكورسات + المحاضرات من Firestore
    Map<String, List<Map<String, dynamic>>> remote = {'courses': [], 'lectures': []};
    try {
      remote = await FirestoreService.searchContent(q);
    } catch (_) {}

    if (!mounted || q != _query) return; // تغيّر البحث وإحنا نجيب
    setState(() {
      _subjectResults = subjects;
      _courseResults = remote['courses'] ?? [];
      _lectureResults = remote['lectures'] ?? [];
      _loading = false;
    });
  }

  int get _totalResults =>
      _subjectResults.length + _courseResults.length + _lectureResults.length;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.background;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: Container(decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
              colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white,
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Container(
              height: 42,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
              child: TextField(
                controller: _ctrl,
                onChanged: _onChanged,
                autofocus: true,
                textInputAction: TextInputAction.search,
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: Colors.white),
                cursorColor: Colors.white,
                decoration: InputDecoration(
                  hintText: 'ابحث عن مادة أو مدرّس أو محاضرة...',
                  hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.white.withValues(alpha: 0.7)),
                  prefixIcon: Icon(Icons.search, color: Colors.white.withValues(alpha: 0.8), size: 20),
                  suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close, color: Colors.white.withValues(alpha: 0.8), size: 18),
                        onPressed: () { _ctrl.clear(); _onChanged(''); })
                    : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
          ),
        ),
        body: _buildBody(isDark),
      ),
    );
  }

  Widget _buildBody(bool isDark) {
    final subColor = (isDark ? Colors.white : AppColors.textPrimary).withValues(alpha: 0.5);

    if (!_searched) {
      return _hint(Icons.search, 'دوّر عن أي مادة، مدرّس، أو محاضرة', subColor);
    }
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
    }
    if (_totalResults == 0) {
      return _hint(Icons.search_off, 'ما لكينا نتائج لـ "$_query"', subColor);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (_subjectResults.isNotEmpty) ...[
          _sectionTitle('المواد', _subjectResults.length, isDark),
          ..._subjectResults.map((s) => _subjectTile(s, isDark)),
          const SizedBox(height: 8),
        ],
        if (_courseResults.isNotEmpty) ...[
          _sectionTitle('المدرّسون', _courseResults.length, isDark),
          ..._courseResults.map((c) => _courseTile(c, isDark)),
          const SizedBox(height: 8),
        ],
        if (_lectureResults.isNotEmpty) ...[
          _sectionTitle('المحاضرات والملفات', _lectureResults.length, isDark),
          ..._lectureResults.map((l) => _lectureTile(l, isDark)),
        ],
      ],
    );
  }

  Widget _hint(IconData icon, String text, Color color) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, size: 64, color: color.withValues(alpha: 0.6)),
      const SizedBox(height: 14),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Text(text, textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: color)),
      ),
    ]),
  );

  Widget _sectionTitle(String title, int count, bool isDark) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 4),
    child: Row(children: [
      Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w800,
        color: isDark ? Colors.white : AppColors.textPrimary)),
      const SizedBox(width: 6),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
        decoration: BoxDecoration(color: const Color(0xFF16336B).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
        child: Text('$count', style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF16336B))),
      ),
    ]),
  );

  Widget _resultCard({required Widget leading, required String title, required String subtitle, required VoidCallback onTap, required bool isDark}) {
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white54 : AppColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)]),
        child: Row(children: [
          leading,
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
            const SizedBox(height: 2),
            Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: subColor)),
          ])),
          Icon(Icons.chevron_left, color: subColor.withValues(alpha: 0.6)),
        ]),
      ),
    );
  }

  Widget _iconBox(IconData icon, Color color) => Container(
    width: 46, height: 46,
    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
    child: Icon(icon, color: color, size: 24),
  );

  Widget _subjectTile(String subject, bool isDark) {
    final color = SubjectStyles.colorFor(subject);
    final icon = SubjectStyles.iconFor(subject);
    return _resultCard(
      isDark: isDark,
      leading: _iconBox(icon, color),
      title: subject,
      subtitle: 'مادة دراسية',
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => SubjectDetailScreen(title: subject, color: color, icon: icon, branch: _branch))),
    );
  }

  Widget _courseTile(Map<String, dynamic> c, bool isDark) {
    final subject = (c['subject'] ?? '').toString();
    final teacher = (c['teacherName'] ?? 'أستاذ').toString();
    final color = SubjectStyles.colorFor(subject);
    return _resultCard(
      isDark: isDark,
      leading: Container(
        width: 46, height: 46,
        decoration: BoxDecoration(shape: BoxShape.circle,
          gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.6)])),
        child: Center(child: Text(teacher.isNotEmpty ? teacher[0] : 'أ',
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white))),
      ),
      title: teacher,
      subtitle: 'أستاذ $subject',
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => CourseViewScreen(
          courseId: (c['id'] ?? '').toString(), teacherName: teacher, subject: subject, color: color))),
    );
  }

  Widget _lectureTile(Map<String, dynamic> l, bool isDark) {
    final subject = (l['subject'] ?? '').toString();
    final isPdf = (l['type'] ?? '') == 'pdf';
    final color = SubjectStyles.colorFor(subject);
    return _resultCard(
      isDark: isDark,
      leading: _iconBox(isPdf ? Icons.picture_as_pdf : Icons.play_circle_fill, isPdf ? const Color(0xFF2C5AAB) : color),
      title: (l['title'] ?? '').toString(),
      subtitle: '${isPdf ? 'ملف PDF' : 'محاضرة'} • $subject • ${l['teacherName'] ?? ''}',
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => LecturePlayerScreen(
          title: (l['title'] ?? '').toString(),
          type: isPdf ? 'pdf' : 'video',
          color: color,
          url: (l['url'] ?? '').toString(),
          protected: l['protected'] == true,
          subject: subject,
          teacherName: (l['teacherName'] ?? '').toString(),
          courseId: (l['courseId'] ?? '').toString(),
        ))),
    );
  }
}
