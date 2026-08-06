import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import 'quiz_screen.dart';

class QuizListScreen extends StatefulWidget {
  const QuizListScreen({super.key});

  @override
  State<QuizListScreen> createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _available = [
    {'title': 'اختبار الرياضيات - الفصل 1', 'subject': 'الرياضيات', 'questions': 20, 'duration': 30, 'color': const Color(0xFF16336B), 'status': 'available'},
    {'title': 'اختبار الفيزياء - الحركة', 'subject': 'الفيزياء', 'questions': 15, 'duration': 25, 'color': const Color(0xFF2C5AAB), 'status': 'available'},
    {'title': 'اختبار الكيمياء - العناصر', 'subject': 'الكيمياء', 'questions': 18, 'duration': 30, 'color': const Color(0xFF00897B), 'status': 'available'},
    {'title': 'اختبار الأحياء - الوراثة', 'subject': 'الأحياء', 'questions': 16, 'duration': 28, 'color': const Color(0xFF2E7D32), 'status': 'available'},
  ];

  final List<Map<String, dynamic>> _completed = [
    {'title': 'اختبار الرياضيات - الفصل 2', 'subject': 'الرياضيات', 'questions': 20, 'score': 85, 'color': const Color(0xFF16336B), 'status': 'completed'},
    {'title': 'اختبار الأحياء - الخلية', 'subject': 'الأحياء', 'questions': 15, 'score': 93, 'color': const Color(0xFF2E7D32), 'status': 'completed'},
    {'title': 'اختبار اللغة العربية', 'subject': 'اللغة العربية', 'questions': 25, 'score': 72, 'color': const Color(0xFFC62828), 'status': 'completed'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.only(top: 50, bottom: 0),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight, end: Alignment.bottomLeft,
                colors: [Color(0xFF16336B), Color(0xFF2C5AAB), Color(0xFF8B5CF6)],
              ),
            ),
            child: Column(
              children: [
                const Text('الاختبارات', style: TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 12),
                TabBar(
                  controller: _tabController,
                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white.withValues(alpha: 0.6),
                  labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700),
                  unselectedLabelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14),
                  tabs: const [Tab(text: 'متاح'), Tab(text: 'مكتمل')],
                ),
              ],
            ),
          ),
          // Body
          Expanded(
            child: Container(
              color: isDark ? AppColors.darkBackground : AppColors.background,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildAvailable(isDark),
                  _buildCompleted(isDark),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailable(bool isDark) {
    final cardBg = isDark ? AppColors.darkSurface : AppColors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _available.length,
      itemBuilder: (context, index) {
        final quiz = _available[index];
        final color = quiz['color'] as Color;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: color.withValues(alpha: isDark ? 0.2 : 0.1), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Column(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.6)]),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(width: 44, height: 44,
                        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                        child: Icon(Icons.quiz, color: color, size: 22)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(quiz['title'].toString(), style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
                          Text(quiz['subject'].toString(), style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: color)),
                        ],
                      )),
                    ]),
                    const SizedBox(height: 14),
                    Row(children: [
                      _InfoChip(icon: Icons.help_outline, label: '${quiz['questions']} سؤال', color: color),
                      const SizedBox(width: 8),
                      _InfoChip(icon: Icons.timer_outlined, label: '${quiz['duration']} دقيقة', color: AppColors.warning),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => QuizScreen(title: quiz['title'].toString(), color: color),
                        )),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          elevation: 0, minimumSize: Size.zero,
                        ),
                        child: const Text('ابدأ', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCompleted(bool isDark) {
    final cardBg = isDark ? AppColors.darkSurface : AppColors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _completed.length,
      itemBuilder: (context, index) {
        final quiz = _completed[index];
        final color = quiz['color'] as Color;
        final score = quiz['score'] as int;
        final scoreColor = score >= 90 ? AppColors.success : score >= 70 ? AppColors.warning : AppColors.error;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)],
          ),
          child: Row(children: [
            Container(width: 52, height: 52,
              decoration: BoxDecoration(
                color: scoreColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: scoreColor.withValues(alpha: 0.3)),
              ),
              child: Center(child: Text('$score%', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: scoreColor)))),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(quiz['title'].toString(), style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
                const SizedBox(height: 4),
                Text(quiz['subject'].toString(), style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: color)),
              ],
            )),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: scoreColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
              child: Text(score >= 60 ? 'ناجح' : 'راسب',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: scoreColor)),
            ),
          ]),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: color),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: color, fontWeight: FontWeight.w600)),
    ]);
  }
}
