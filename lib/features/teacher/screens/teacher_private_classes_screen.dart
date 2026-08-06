import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/schools_data.dart';
import '../../../services/firestore_service.dart';
import 'private_class_detail_screen.dart';

/// قائمة الصفوف الداخلية للأستاذ
class TeacherPrivateClassesScreen extends StatelessWidget {
  const TeacherPrivateClassesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: const Text('صفوفي الداخلية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _createDialog(context),
          backgroundColor: const Color(0xFF16336B),
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text('صف جديد', style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.w700)),
        ),
        body: StreamBuilder<List<Map<String, dynamic>>>(
          stream: FirestoreService.myPrivateClasses(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
            final classes = snap.data!;
            if (classes.isEmpty) {
              return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.lock_outline, size: 64, color: (isDark ? Colors.white : AppColors.textPrimary).withOpacity(0.3)),
                const SizedBox(height: 14),
                Text('ما عندك صفوف داخلية', style: TextStyle(fontFamily: 'Cairo', fontSize: 15,
                  color: (isDark ? Colors.white : AppColors.textPrimary).withOpacity(0.6))),
                const SizedBox(height: 4),
                Text('اضغط "صف جديد" لإنشاء صف', style: TextStyle(fontFamily: 'Cairo', fontSize: 13,
                  color: (isDark ? Colors.white : AppColors.textPrimary).withOpacity(0.4))),
              ]));
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: classes.length,
              itemBuilder: (context, i) => _classCard(context, classes[i], isDark),
            );
          },
        ),
      ),
    );
  }

  Widget _classCard(BuildContext context, Map<String, dynamic> c, bool isDark) {
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final approved = c['approved'] == true;
    return GestureDetector(
      onTap: approved
        ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => PrivateClassDetailScreen(classData: c)))
        : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 8)]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 48, height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: approved
                  ? [const Color(0xFF16336B), const Color(0xFF2C5AAB)]
                  : [Colors.grey, Colors.grey.shade400]),
                borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.lock, color: Colors.white, size: 24)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c['title'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
              Text(c['subject'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: textColor.withOpacity(0.6))),
            ])),
            if (!approved)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.warning.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                child: const Text('بانتظار الأدمن', style: TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFB25000)))),
          ]),
          if (approved) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF16336B).withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                const Icon(Icons.key, color: Color(0xFF16336B), size: 18),
                const SizedBox(width: 8),
                Text('كود الصف:', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: textColor.withOpacity(0.6))),
                const SizedBox(width: 6),
                SelectableText(c['code'] ?? '', style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF16336B), letterSpacing: 2)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: const Color(0xFF2E7D32).withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                  child: Text('${c['memberCount'] ?? 0} طالب', style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF2E7D32)))),
              ]),
            ),
            const SizedBox(height: 4),
            Text('اضغط لإدارة المحتوى والطلاب', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: textColor.withOpacity(0.4))),
          ],
        ]),
      ),
    );
  }

  void _createDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    String? subject;
    String organizeBy = 'weeks';
    showDialog(context: context, builder: (_) => StatefulBuilder(
      builder: (context, setD) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('صف داخلي جديد', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: titleCtrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo'),
              decoration: InputDecoration(hintText: 'اسم الصف (مثلاً: دفعة 2026)', hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(border: Border.all(color: const Color(0xFFEDE9FE)), borderRadius: BorderRadius.circular(12)),
              child: DropdownButtonHideUnderline(child: DropdownButton<String>(
                value: subject, isExpanded: true,
                hint: const Text('اختر المادة', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: Colors.black87),
                items: SchoolsData.allSubjects.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setD(() => subject = v),
              )),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _orgBtn('أسابيع', 'weeks', organizeBy, () => setD(() => organizeBy = 'weeks'))),
              const SizedBox(width: 8),
              Expanded(child: _orgBtn('فصول', 'chapters', organizeBy, () => setD(() => organizeBy = 'chapters'))),
            ]),
            const SizedBox(height: 8),
            const Text('سيُراجع الأدمن الصف قبل تفعيله', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.grey)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
            TextButton(onPressed: () async {
              if (titleCtrl.text.trim().isEmpty || subject == null) return;
              await FirestoreService.createPrivateClass(
                subject: subject!, title: titleCtrl.text.trim(), organizeBy: organizeBy);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('تم إنشاء الصف! بانتظار موافقة الأدمن', style: TextStyle(fontFamily: 'Cairo')),
                  backgroundColor: Color(0xFF16336B), behavior: SnackBarBehavior.floating));
              }
            }, child: const Text('إنشاء', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w700))),
          ],
        ),
      ),
    ));
  }

  Widget _orgBtn(String label, String value, String current, VoidCallback onTap) {
    final selected = current == value;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: selected ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
          color: selected ? null : const Color(0xFFF0EDF9),
          borderRadius: BorderRadius.circular(10)),
        child: Center(child: Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700,
          color: selected ? Colors.white : Colors.black54))),
      ),
    );
  }
}
