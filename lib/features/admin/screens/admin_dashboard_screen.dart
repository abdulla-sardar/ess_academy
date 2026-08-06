import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../services/storage_service.dart';
import '../../../services/firestore_service.dart';
import '../../../services/admin_service.dart';
import '../../shared/notifications_screen.dart';
import 'manage_exams_screen.dart';
import 'manage_teachers_screen.dart';
import 'manage_users_screen.dart';
import 'manage_content_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(index: _currentIndex, children: [
        _AdminHomeTab(),
        const ManageUsersScreen(),
        const ManageContentScreen(),
        _SettingsTab(),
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
          BottomNavigationBarItem(icon: Icon(Icons.people_outline), activeIcon: Icon(Icons.people), label: 'المستخدمون'),
          BottomNavigationBarItem(icon: Icon(Icons.folder_outlined), activeIcon: Icon(Icons.folder), label: 'المحتوى'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: 'الإعدادات'),
        ],
      ),
    );
  }
}

class _AdminHomeTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 150,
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
                child: const SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('لوحة الأدمن ⚙️', style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.white)),
                        Text('ESS Academy - إقليم كوردستان', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.white70)),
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
              FutureBuilder<Map<String, int>>(
                future: AdminService.stats(),
                builder: (context, snap) {
                  final s = snap.data ?? const {};
                  String v(String k) => snap.connectionState == ConnectionState.waiting ? '...' : '${s[k] ?? 0}';
                  return Column(children: [
                    Row(children: [
                      _AdminStat(value: v('students'), label: 'الطلاب', icon: Icons.people, color: AppColors.primary),
                      const SizedBox(width: 10),
                      _AdminStat(value: v('teachers'), label: 'المدرسون', icon: Icons.school, color: const Color(0xFF2E7D32)),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      _AdminStat(value: v('lectures'), label: 'المحاضرات', icon: Icons.video_library, color: AppColors.warning),
                      const SizedBox(width: 10),
                      _AdminStat(value: v('quizzes'), label: 'الاختبارات', icon: Icons.quiz, color: const Color(0xFF880E4F)),
                    ]),
                  ]);
                },
              ),
              const SizedBox(height: 20),
              Text('إجراءات سريعة', style: AppTextStyles.headlineMedium.copyWith(color: Theme.of(context).colorScheme.onSurface)),
              const SizedBox(height: 12),
              _AdminAction(icon: Icons.how_to_reg, title: 'موافقة المدرسين', color: AppColors.primary,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageTeachersScreen()))),
              const SizedBox(height: 8),
              _AdminAction(icon: Icons.people, title: 'إدارة الحسابات', color: AppColors.error,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageUsersScreen()))),
              const SizedBox(height: 8),
              _AdminAction(icon: Icons.event_note, title: 'جدول الامتحانات', color: const Color(0xFF2E7D32),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageExamsScreen()))),
              const SizedBox(height: 8),
              _AdminAction(icon: Icons.campaign, title: 'إرسال إعلان عام', color: AppColors.warning,
                onTap: () => _broadcastDialog(context)),
            ])),
          ),
        ],
      ),
    );
  }

  void _broadcastDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    bool sending = false;
    showDialog(context: context, builder: (_) => StatefulBuilder(
      builder: (context, setD) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('إرسال إعلان عام 📢', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: titleCtrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo'),
              decoration: InputDecoration(hintText: 'عنوان الإعلان', hintStyle: const TextStyle(fontFamily: 'Cairo'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 12),
            TextField(controller: bodyCtrl, textAlign: TextAlign.right, maxLines: 3, style: const TextStyle(fontFamily: 'Cairo'),
              decoration: InputDecoration(hintText: 'نص الإعلان', hintStyle: const TextStyle(fontFamily: 'Cairo'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 8),
            const Text('سيصل هذا الإشعار لكل المستخدمين', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.grey)),
          ]),
          actions: [
            TextButton(onPressed: sending ? null : () => Navigator.pop(context),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
            TextButton(onPressed: sending ? null : () async {
              if (titleCtrl.text.trim().isEmpty || bodyCtrl.text.trim().isEmpty) return;
              setD(() => sending = true);
              await FirestoreService.sendBroadcast(titleCtrl.text.trim(), bodyCtrl.text.trim());
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('تم إرسال الإعلان للجميع ✅', style: TextStyle(fontFamily: 'Cairo')),
                  backgroundColor: Color(0xFF2E7D32), behavior: SnackBarBehavior.floating));
              }
            }, child: sending
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF16336B)))
              : const Text('إرسال', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w700))),
          ],
        ),
      ),
    ));
  }
}

class _UsersTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(title: const Text('المستخدمون')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // بطاقة طلبات المدرسين المنتظرة
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: FirestoreService.pendingTeachers(),
            builder: (context, snap) {
              final count = snap.data?.length ?? 0;
              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageTeachersScreen())),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                    borderRadius: BorderRadius.circular(18)),
                  child: Row(children: [
                    const Icon(Icons.how_to_reg, color: Colors.white, size: 32),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('طلبات المدرسين', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                      Text(count == 0 ? 'لا توجد طلبات جديدة' : '$count طلب بانتظار الموافقة',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(0.85))),
                    ])),
                    if (count > 0) Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Text('$count', style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF16336B)))),
                    const Icon(Icons.chevron_left, color: Colors.white),
                  ]),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Text('المدرسون', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
          const SizedBox(height: 10),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: FirestoreService.usersByRole('teacher'),
            builder: (context, snap) {
              final teachers = (snap.data ?? []).where((t) => t['approved'] == true).toList();
              if (teachers.isEmpty) return Text('لا يوجد', style: TextStyle(fontFamily: 'Cairo', color: textColor.withOpacity(0.5)));
              return Column(children: teachers.map((t) => _UserItem(
                name: (t['name'] ?? '').toString(), role: 'مدرس',
                city: (t['email'] ?? '').toString(), isActive: true)).toList());
            },
          ),
          const SizedBox(height: 20),
          Text('الطلاب', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
          const SizedBox(height: 10),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: FirestoreService.usersByRole('student'),
            builder: (context, snap) {
              final students = snap.data ?? [];
              if (students.isEmpty) return Text('لا يوجد', style: TextStyle(fontFamily: 'Cairo', color: textColor.withOpacity(0.5)));
              return Column(children: students.map((s) => _UserItem(
                name: (s['name'] ?? '').toString(), role: 'طالب',
                city: (s['city'] ?? '').toString(), isActive: true)).toList());
            },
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
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(title: const Text('إدارة المحتوى')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // الصفوف الداخلية المنتظرة الموافقة
          Text('صفوف داخلية بانتظار الموافقة', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
          const SizedBox(height: 10),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: FirestoreService.pendingPrivateClasses(),
            builder: (context, snap) {
              final pending = snap.data ?? [];
              if (pending.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Icon(Icons.check_circle_outline, color: textColor.withOpacity(0.3), size: 20),
                    const SizedBox(width: 8),
                    Text('ما في صفوف منتظرة', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: textColor.withOpacity(0.5))),
                  ]),
                );
              }
              return Column(children: pending.map((c) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 8)]),
                child: Row(children: [
                  Container(width: 44, height: 44,
                    decoration: BoxDecoration(color: const Color(0xFF06B6D4).withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.lock, color: Color(0xFF06B6D4), size: 22)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(c['title'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
                    Text('${c['teacherName'] ?? ''} • ${c['subject'] ?? ''}',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: textColor.withOpacity(0.5))),
                  ])),
                  IconButton(icon: const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 28),
                    onPressed: () => FirestoreService.approvePrivateClass(c['id'])),
                  IconButton(icon: const Icon(Icons.cancel, color: AppColors.error, size: 28),
                    onPressed: () => FirestoreService.deletePrivateClass(c['id'])),
                ]),
              )).toList());
            },
          ),
          const SizedBox(height: 24),
          Text('إحصائيات', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
          const SizedBox(height: 10),
          _ContentStat(title: 'المحاضرات', count: 320, icon: Icons.video_library, color: AppColors.primary),
          const SizedBox(height: 10),
          _ContentStat(title: 'الاختبارات', count: 85, icon: Icons.quiz, color: const Color(0xFF7B1FA2)),
          const SizedBox(height: 10),
          _ContentStat(title: 'المواد', count: 8, icon: Icons.book, color: const Color(0xFF2E7D32)),
        ],
      ),
    );
  }
}

class _SettingsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SettingCard(icon: Icons.school, title: 'إدارة المدارس', subtitle: 'إضافة وتعديل المدارس', onTap: () {}),
          const SizedBox(height: 10),
          _SettingCard(icon: Icons.event_note, title: 'جدول الامتحانات الوزارية', subtitle: 'إضافة وتعديل مواعيد الامتحانات',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageExamsScreen()))),
          const SizedBox(height: 10),
          _SettingCard(icon: Icons.location_city, title: 'المدن', subtitle: 'مدن إقليم كوردستان', onTap: () {}),
          const SizedBox(height: 10),
          _SettingCard(icon: Icons.notifications, title: 'الإشعارات', subtitle: 'إعدادات الإشعارات', onTap: () {}),
          const SizedBox(height: 10),
          _SettingCard(icon: Icons.logout, title: 'تسجيل الخروج', subtitle: '', color: AppColors.error,
            onTap: () async { await StorageService.clearAll(); Navigator.pushReplacementNamed(context, '/login'); }),
        ],
      ),
    );
  }
}

class _AdminStat extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  const _AdminStat({required this.value, required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 8)]),
        child: Row(children: [
          Container(width: 44, height: 44,
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 22)),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w700, color: color)),
            Text(label, style: AppTextStyles.bodySmall),
          ]),
        ]),
      ),
    );
  }
}

class _AdminAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;
  const _AdminAction({required this.icon, required this.title, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
        child: Row(children: [
          Container(width: 42, height: 42,
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 22)),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface))),
          Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textHint),
        ]),
      ),
    );
  }
}

class _UserItem extends StatelessWidget {
  final String name, role, city;
  final bool isActive;
  const _UserItem({required this.name, required this.role, required this.city, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Row(children: [
        Container(width: 42, height: 42,
          decoration: BoxDecoration(shape: BoxShape.circle,
            gradient: const LinearGradient(colors: AppColors.primaryGradient)),
          child: Center(child: Text(name[0], style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.white)))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface)),
          Text('$role • $city', style: AppTextStyles.bodySmall),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isActive ? AppColors.successLight : AppColors.errorLight,
            borderRadius: BorderRadius.circular(8)),
          child: Text(isActive ? 'نشط' : 'موقوف',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600,
              color: isActive ? AppColors.success : AppColors.error)),
        ),
        const SizedBox(width: 8),
        IconButton(icon: Icon(isActive ? Icons.block : Icons.check_circle_outline,
          color: isActive ? AppColors.error : AppColors.success, size: 20), onPressed: () {}),
      ]),
    );
  }
}

class _ContentStat extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;
  const _ContentStat({required this.title, required this.count, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Row(children: [
        Container(width: 46, height: 46,
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 24)),
        const SizedBox(width: 14),
        Expanded(child: Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface))),
        Text('$count', style: TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w700, color: color)),
      ]),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Color? color;
  final VoidCallback onTap;
  const _SettingCard({required this.icon, required this.title, required this.subtitle, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
        child: Row(children: [
          Container(width: 42, height: 42,
            decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: c, size: 22)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w600, color: c)),
            if (subtitle.isNotEmpty) Text(subtitle, style: AppTextStyles.bodySmall),
          ])),
          Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textHint),
        ]),
      ),
    );
  }
}
