import 'subject_detail_screen.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/schools_data.dart';
import '../../../services/firestore_service.dart';

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  String _search = '';
  String _branch = 'علمي';
  String _religion = 'مسلم';

  // ألوان وأيقونات لكل مادة
  static const Map<String, Map<String, dynamic>> _subjectStyle = {
    'الرياضيات': {'icon': Icons.calculate, 'color': Color(0xFF1565C0)},
    'الفيزياء': {'icon': Icons.science, 'color': Color(0xFF7B1FA2)},
    'الكيمياء': {'icon': Icons.biotech, 'color': Color(0xFF00897B)},
    'الأحياء': {'icon': Icons.eco, 'color': Color(0xFF2E7D32)},
    'التاريخ': {'icon': Icons.history_edu, 'color': Color(0xFF6D4C41)},
    'الجغرافية': {'icon': Icons.public, 'color': Color(0xFF00838F)},
    'الاقتصاد': {'icon': Icons.trending_up, 'color': Color(0xFF455A64)},
    'علم الاجتماع': {'icon': Icons.groups, 'color': Color(0xFF5D4037)},
    'اللغة العربية': {'icon': Icons.translate, 'color': Color(0xFFC62828)},
    'اللغة الإنجليزية': {'icon': Icons.language, 'color': Color(0xFF0277BD)},
    'اللغة الكردية': {'icon': Icons.menu_book, 'color': Color(0xFFD84315)},
    'التربية الإسلامية': {'icon': Icons.mosque, 'color': Color(0xFF00695C)},
    'التربية المسيحية': {'icon': Icons.church, 'color': Color(0xFF4527A0)},
    'التربية الوطنية': {'icon': Icons.flag, 'color': Color(0xFF1565C0)},
  };

  List<Map<String, dynamic>> _subjects = [];

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    final data = await FirestoreService.getCurrentUserData();
    _branch = (data?['branch'] ?? 'علمي').toString();
    _religion = (data?['religion'] ?? 'مسلم').toString();

    // المواد حسب فرع الطالب
    final names = SchoolsData.getSubjectsForStudent(branch: _branch, religion: _religion);
    _subjects = names.map((name) {
      final style = _subjectStyle[name] ?? {'icon': Icons.book, 'color': const Color(0xFF16336B)};
      return {'title': name, 'icon': style['icon'], 'color': style['color']};
    }).toList();

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _subjects.where((s) => s['title'].toString().contains(_search)).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            floating: false,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF16336B), Color(0xFF2C5AAB), Color(0xFF8B5CF6)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Text('المواد الدراسية', style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.white)),
                        const SizedBox(height: 10),
                        Container(
                          height: 40,
                          decoration: BoxDecoration(color: AppColors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                          child: TextField(
                            onChanged: (v) => setState(() => _search = v),
                            style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.white),
                            decoration: InputDecoration(
                              hintText: 'ابحث عن مادة...',
                              hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.white.withValues(alpha: 0.6)),
                              prefixIcon: Icon(Icons.search, color: AppColors.white.withValues(alpha: 0.7), size: 18),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final subject = filtered[index];
                  final color = subject['color'] as Color;
                  return GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubjectDetailScreen(title: subject["title"].toString(), color: color, icon: subject["icon"] as IconData, branch: _branch))),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.15), blurRadius: 12, offset: const Offset(0, 4))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                                colors: [color, color.withValues(alpha: 0.75)]),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                            ),
                            child: Center(child: Icon(subject['icon'] as IconData, color: AppColors.white, size: 36)),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(subject['title'].toString(),
                                  style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
                                const SizedBox(height: 6),
                                StreamBuilder<List<Map<String, dynamic>>>(
                                  stream: FirestoreService.coursesForSubject(subject['title'].toString(), track: _branch),
                                  builder: (context, snap) {
                                    final count = snap.data?.length ?? 0;
                                    return _Badge(
                                      label: count == 0 ? 'لا يوجد مدرّس' : '$count مدرّس',
                                      color: count == 0 ? Colors.grey : color);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: filtered.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
