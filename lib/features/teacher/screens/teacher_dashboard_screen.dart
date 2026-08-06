import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../services/storage_service.dart';
import 'teacher_course_screen.dart';
import 'teacher_private_classes_screen.dart';
import '../../../services/firestore_service.dart';
import '../../shared/notifications_screen.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(index: _currentIndex, children: [
        _HomeTab(),
        _ContentTab(),
        _StudentsTab(),
        _ProfileTab(),
      ]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF16336B),
        unselectedItemColor: Theme.of(context).brightness == Brightness.dark ? Colors.white38 : AppColors.textHint,
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? AppColors.darkSurface : AppColors.white,
        selectedLabelStyle: const TextStyle(fontFamily: 'Cairo'),
        unselectedLabelStyle: const TextStyle(fontFamily: 'Cairo'),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.upload_outlined), activeIcon: Icon(Icons.upload), label: 'المحتوى'),
          BottomNavigationBarItem(icon: Icon(Icons.people_outline), activeIcon: Icon(Icons.people), label: 'الطلاب'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'حسابي'),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final name = StorageService.userName;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            automaticallyImplyLeading: false,
            actions: [
              StreamBuilder<int>(
                stream: FirestoreService.unreadCount(),
                builder: (context, snap) {
                  final count = snap.data ?? 0;
                  return Stack(alignment: Alignment.center, children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                      onPressed: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const NotificationsScreen())),
                    ),
                    if (count > 0)
                      Positioned(top: 10, right: 8, child: Container(
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                        decoration: const BoxDecoration(color: Color(0xFF2C5AAB), shape: BoxShape.circle),
                        child: Text('$count', textAlign: TextAlign.center,
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)))),
                  ]);
                },
              ),
              const SizedBox(width: 4),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF16336B), Color(0xFF2C5AAB), Color(0xFF8B5CF6)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('أهلاً، $name 👨‍🏫', style: const TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.white)),
                        const Text('لوحة تحكم المدرس', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(delegate: SliverChildListDelegate([
              Row(children: [
                _TeacherStatCard(value: '8', label: 'المواد', icon: Icons.book, color: const Color(0xFF2E7D32)),
                const SizedBox(width: 10),
                _TeacherStatCard(value: '156', label: 'الطلاب', icon: Icons.people, color: AppColors.primary),
                const SizedBox(width: 10),
                _TeacherStatCard(value: '24', label: 'المحاضرات', icon: Icons.video_library, color: AppColors.warning),
              ]),
              const SizedBox(height: 20),
              Text('إجراءات سريعة', style: AppTextStyles.headlineMedium.copyWith(color: Theme.of(context).colorScheme.onSurface)),
              const SizedBox(height: 12),
              _QuickAction(icon: Icons.upload_file, title: 'إدارة كورسي', subtitle: 'محاضرات، ملفات، كويزات', color: AppColors.primary,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TeacherCourseScreen()))),
              const SizedBox(height: 10),
              _QuickAction(icon: Icons.quiz, title: 'إنشاء اختبار', subtitle: 'كويز جديد', color: const Color(0xFF7B1FA2),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TeacherCourseScreen()))),
              const SizedBox(height: 10),
              _QuickAction(icon: Icons.lock, title: 'صفوفي الداخلية', subtitle: 'صفوف خاصة بكود سري', color: const Color(0xFF06B6D4),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TeacherPrivateClassesScreen()))),
              const SizedBox(height: 10),
              _QuickAction(icon: Icons.campaign, title: 'إرسال إعلان', subtitle: 'إعلام الطلاب', color: AppColors.warning, onTap: () {}),
              const SizedBox(height: 10),
              _QuickAction(icon: Icons.bar_chart, title: 'نتائج الاختبارات', subtitle: 'مراجعة الدرجات', color: AppColors.success, onTap: () {}),
            ])),
          ),
        ],
      ),
    );
  }
}

class _ContentTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(title: const Text('إدارة المحتوى'),
        actions: [IconButton(icon: const Icon(Icons.add),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TeacherCourseScreen())))]),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.school, size: 70, color: const Color(0xFF16336B).withOpacity(0.3)),
            const SizedBox(height: 16),
            Text('أدِر كورسك ومحتواك من هنا',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: Theme.of(context).colorScheme.onSurface)),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TeacherCourseScreen())),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                  borderRadius: BorderRadius.circular(14)),
                child: const Text('فتح كورسي',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _StudentsTab extends StatelessWidget {
  final List<Map<String, dynamic>> _students = const [
    {'name': 'أحمد محمد', 'school': 'مدرسة الأمل', 'city': 'أربيل', 'progress': 0.8},
    {'name': 'سارة خالد', 'school': 'مدرسة النور', 'city': 'السليمانية', 'progress': 0.65},
    {'name': 'محمد علي', 'school': 'مدرسة الفجر', 'city': 'دهوك', 'progress': 0.9},
    {'name': 'فاطمة أحمد', 'school': 'مدرسة الرشيد', 'city': 'السليمانية', 'progress': 0.55},
    {'name': 'علي حسن', 'school': 'مدرسة الأمل', 'city': 'أربيل', 'progress': 0.75},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(title: const Text('الطلاب')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _students.length,
        itemBuilder: (context, index) {
          final s = _students[index];
          final progress = s['progress'] as double;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
            ),
            child: Row(children: [
              Container(width: 44, height: 44,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: AppColors.primaryGradient)),
                child: Center(child: Text(s['name'].toString()[0],
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.white)))),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s['name'].toString(), style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface)),
                  Text('${s['school']} • ${s['city']}', style: AppTextStyles.bodySmall),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(value: progress, minHeight: 5,
                      backgroundColor: AppColors.primarySurface, color: AppColors.primary)),
                ],
              )),
              const SizedBox(width: 10),
              Text('${(progress * 100).toInt()}%',
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ]),
          );
        },
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final name = StorageService.userName;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(title: const Text('حسابي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Container(
              width: 80, height: 80,
              decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)])),
              child: Center(child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'م',
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.white))),
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text(name.isEmpty ? 'مدرس ESS' : name,
            style: AppTextStyles.headlineLarge)),
          const SizedBox(height: 4),
          const Center(child: Text('مدرس', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.textSecondary))),
          const SizedBox(height: 24),
          _SettingTile(icon: Icons.logout, title: 'تسجيل الخروج', color: AppColors.error,
            onTap: () async { await StorageService.clearAll(); Navigator.pushReplacementNamed(context, '/login'); }),
        ],
      ),
    );
  }
}

class _TeacherStatCard extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  const _TeacherStatCard({required this.value, required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 8)]),
        child: Column(children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w700, color: color)),
          Text(label, style: AppTextStyles.bodySmall),
        ]),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: color.withOpacity(0.08), blurRadius: 8)]),
        child: Row(children: [
          Container(width: 46, height: 46,
            decoration: BoxDecoration(gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.white, size: 22)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
            Text(subtitle, style: AppTextStyles.bodySmall),
          ])),
          Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textHint),
        ]),
      ),
    );
  }
}

class _ContentItem extends StatelessWidget {
  final String title, type, subject;
  final Color color;
  const _ContentItem({required this.title, required this.type, required this.subject, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Row(children: [
        Container(width: 44, height: 44,
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(type == 'فيديو' ? Icons.play_circle_outline : Icons.picture_as_pdf, color: color, size: 22)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface)),
          Text('$subject • $type', style: AppTextStyles.bodySmall),
        ])),
        Row(children: [
          IconButton(icon: const Icon(Icons.edit, size: 18), color: AppColors.primary, onPressed: () {}),
          IconButton(icon: const Icon(Icons.delete_outline, size: 18), color: AppColors.error, onPressed: () {}),
        ]),
      ]),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color? color;
  final VoidCallback onTap;
  const _SettingTile({required this.icon, required this.title, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textPrimary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          Container(width: 38, height: 38,
            decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: c, size: 20)),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w600, color: c))),
          Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textHint),
        ]),
      ),
    );
  }
}
