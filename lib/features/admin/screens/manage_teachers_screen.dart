import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/firestore_service.dart';

/// شاشة إدارة المدرسين - الموافقة على الطلبات
class ManageTeachersScreen extends StatelessWidget {
  const ManageTeachersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
          appBar: AppBar(
            title: const Text('إدارة المدرسين', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
            flexibleSpace: Container(decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
            foregroundColor: Colors.white, elevation: 0,
            bottom: const TabBar(
              indicatorColor: Colors.white, labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              labelStyle: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
              tabs: [Tab(text: 'طلبات الانتظار'), Tab(text: 'المدرسون')],
            ),
          ),
          body: TabBarView(children: [
            _pendingList(isDark),
            _approvedList(isDark),
          ]),
        ),
      ),
    );
  }

  Widget _pendingList(bool isDark) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: FirestoreService.pendingTeachers(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
        final teachers = snap.data!;
        if (teachers.isEmpty) return _empty(isDark, 'ما في طلبات انتظار', Icons.inbox);
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: teachers.length,
          itemBuilder: (context, i) => _pendingCard(context, teachers[i], isDark),
        );
      },
    );
  }

  Widget _approvedList(bool isDark) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: FirestoreService.usersByRole('teacher'),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
        final teachers = snap.data!.where((t) => t['approved'] == true).toList();
        if (teachers.isEmpty) return _empty(isDark, 'ما في مدرسين معتمدين', Icons.people);
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: teachers.length,
          itemBuilder: (context, i) => _approvedCard(context, teachers[i], isDark),
        );
      },
    );
  }

  Widget _pendingCard(BuildContext context, Map<String, dynamic> t, bool isDark) {
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white54 : AppColors.textSecondary;
    final name = (t['name'] ?? 'مدرس').toString();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 8)]),
      child: Column(children: [
        Row(children: [
          Container(width: 50, height: 50,
            decoration: const BoxDecoration(shape: BoxShape.circle,
              gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)])),
            child: Center(child: Text(name.isNotEmpty ? name[0] : 'م',
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
            Text((t['email'] ?? '').toString(), style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: subColor)),
          ])),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: GestureDetector(
            onTap: () async {
              await FirestoreService.approveTeacher(t['id']);
              if (context.mounted) _snack(context, 'تمت الموافقة على $name ✅');
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                borderRadius: BorderRadius.circular(12)),
              child: const Center(child: Text('موافقة', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white))),
            ),
          )),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => _confirmReject(context, t, name),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.error.withOpacity(0.3))),
              child: const Text('رفض', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.error)),
            ),
          ),
        ]),
      ]),
    );
  }

  Widget _approvedCard(BuildContext context, Map<String, dynamic> t, bool isDark) {
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white54 : AppColors.textSecondary;
    final name = (t['name'] ?? 'مدرس').toString();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 8)]),
      child: Row(children: [
        Container(width: 44, height: 44,
          decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF2E7D32).withOpacity(0.15)),
          child: const Icon(Icons.verified, color: Color(0xFF2E7D32), size: 22)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
          Text((t['email'] ?? '').toString(), style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: subColor)),
        ])),
        IconButton(
          icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 22),
          onPressed: () => _confirmReject(context, t, name),
        ),
      ]),
    );
  }

  void _confirmReject(BuildContext context, Map<String, dynamic> t, String name) {
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تأكيد', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text('متأكد تريد حذف $name؟', style: const TextStyle(fontFamily: 'Cairo', fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(onPressed: () async {
            await FirestoreService.rejectUser(t['id']);
            if (context.mounted) { Navigator.pop(context); _snack(context, 'تم الحذف'); }
          }, child: const Text('حذف', style: TextStyle(fontFamily: 'Cairo', color: AppColors.error, fontWeight: FontWeight.w700))),
        ],
      ),
    ));
  }

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Directionality(textDirection: TextDirection.rtl,
        child: Text(msg, style: const TextStyle(fontFamily: 'Cairo'))),
      backgroundColor: const Color(0xFF16336B), behavior: SnackBarBehavior.floating));
  }

  Widget _empty(bool isDark, String msg, IconData icon) {
    final c = (isDark ? Colors.white : AppColors.textPrimary).withOpacity(0.4);
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, size: 60, color: c),
      const SizedBox(height: 12),
      Text(msg, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: c)),
    ]));
  }
}
