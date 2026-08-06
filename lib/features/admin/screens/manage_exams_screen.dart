import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/schools_data.dart';
import '../../../services/firestore_service.dart';

/// شاشة إدارة جدول الامتحانات الوزارية (الأدمن)
class ManageExamsScreen extends StatelessWidget {
  const ManageExamsScreen({super.key});

  static const _days = ['الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: const Text('جدول الامتحانات الوزارية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.cloud_download),
              tooltip: 'تحميل الجدول الرسمي',
              onPressed: () => _confirmSeed(context),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color(0xFF16336B),
          onPressed: () => _examDialog(context),
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text('إضافة امتحان', style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.w700)),
        ),
        body: StreamBuilder<List<Map<String, dynamic>>>(
          stream: FirestoreService.examSchedule(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
            final exams = snap.data!;
            if (exams.isEmpty) {
              return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.event_busy, size: 64, color: (isDark ? Colors.white : Colors.black).withOpacity(0.2)),
                const SizedBox(height: 14),
                Text('ما أكو امتحانات بعد', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: (isDark ? Colors.white : Colors.black).withOpacity(0.5))),
                const SizedBox(height: 6),
                const Text('اضغط "إضافة امتحان" لإنشاء الجدول', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.grey)),
              ]));
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: exams.length,
              itemBuilder: (context, i) => _examTile(context, exams[i], isDark),
            );
          },
        ),
      ),
    );
  }

  Widget _examTile(BuildContext context, Map<String, dynamic> e, bool isDark) {
    final ts = e['examDate'] as Timestamp?;
    final date = ts?.toDate();
    final dateStr = date != null
      ? '${date.year}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')}  •  ${_fmtTime(date)}'
      : '';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 8)],
      ),
      child: Row(children: [
        Container(width: 46, height: 46,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
            borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.event, color: Colors.white)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Flexible(child: Text(e['subject'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.textPrimary))),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: _branchColor(e['branch']).withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
              child: Text(e['branch'] ?? 'الكل', style: TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w700, color: _branchColor(e['branch']))),
            ),
          ]),
          const SizedBox(height: 2),
          Text('${e['dayName'] ?? ''}  •  $dateStr',
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.grey)),
        ])),
        IconButton(icon: const Icon(Icons.edit, color: Color(0xFF16336B), size: 20),
          onPressed: () => _examDialog(context, exam: e)),
        IconButton(icon: const Icon(Icons.delete, color: AppColors.error, size: 20),
          onPressed: () => _confirmDelete(context, e['id'])),
      ]),
    );
  }

  void _confirmSeed(BuildContext context) {
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تحميل الجدول الرسمي', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800)),
        content: const Text('راح يُحمّل جدول الوزاري الرسمي 2025-2026 (الخولي الأول) كامل — 8 امتحانات بوقت 7:30 صباحاً.\n\n⚠️ هذا يمسح أي جدول موجود ويستبدله. متأكد؟',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 13, height: 1.6)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16336B), elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () async {
              Navigator.pop(context);
              showDialog(context: context, barrierDismissible: false,
                builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFF16336B))));
              await FirestoreService.seedOfficialSchedule();
              if (context.mounted) {
                Navigator.pop(context); // close loader
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('تم تحميل الجدول الرسمي ✅', style: TextStyle(fontFamily: 'Cairo')),
                  backgroundColor: Color(0xFF2E7D32), behavior: SnackBarBehavior.floating));
              }
            },
            child: const Text('تحميل', style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    ));
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('حذف الامتحان', style: TextStyle(fontFamily: 'Cairo', fontSize: 16)),
        content: const Text('متأكد تريد تحذف هذا الامتحان؟', style: TextStyle(fontFamily: 'Cairo')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(onPressed: () { FirestoreService.deleteExam(id); Navigator.pop(context); },
            child: const Text('حذف', style: TextStyle(fontFamily: 'Cairo', color: AppColors.error, fontWeight: FontWeight.w700))),
        ],
      ),
    ));
  }

  void _examDialog(BuildContext context, {Map<String, dynamic>? exam}) {
    final isEdit = exam != null;
    String subject = exam?['subject'] ?? SchoolsData.allSubjects.first;
    String dayName = exam?['dayName'] ?? _days.first;
    String branch = exam?['branch'] ?? 'الكل';
    DateTime selectedDate = exam != null && exam['examDate'] != null
      ? (exam['examDate'] as Timestamp).toDate()
      : DateTime.now().add(const Duration(days: 1));

    showDialog(context: context, builder: (_) => StatefulBuilder(
      builder: (context, setD) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(isEdit ? 'تعديل امتحان' : 'إضافة امتحان',
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 17, fontWeight: FontWeight.w800)),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            // المادة
            _label('المادة'),
            DropdownButtonFormField<String>(
              value: SchoolsData.allSubjects.contains(subject) ? subject : null,
              isExpanded: true,
              decoration: _dec(),
              items: SchoolsData.allSubjects.map((s) => DropdownMenuItem(value: s,
                child: Text(s, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14)))).toList(),
              onChanged: (v) => setD(() => subject = v ?? subject),
            ),
            const SizedBox(height: 12),
            // الفرع
            _label('الفرع'),
            DropdownButtonFormField<String>(
              value: branch, isExpanded: true, decoration: _dec(),
              items: const [
                DropdownMenuItem(value: 'الكل', child: Text('الكل (مشترك)', style: TextStyle(fontFamily: 'Cairo', fontSize: 14))),
                DropdownMenuItem(value: 'علمي', child: Text('علمي', style: TextStyle(fontFamily: 'Cairo', fontSize: 14))),
                DropdownMenuItem(value: 'أدبي', child: Text('أدبي', style: TextStyle(fontFamily: 'Cairo', fontSize: 14))),
              ],
              onChanged: (v) => setD(() => branch = v ?? branch),
            ),
            const SizedBox(height: 12),
            // اليوم
            _label('اليوم'),
            DropdownButtonFormField<String>(
              value: dayName, isExpanded: true, decoration: _dec(),
              items: _days.map((d) => DropdownMenuItem(value: d,
                child: Text(d, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14)))).toList(),
              onChanged: (v) => setD(() => dayName = v ?? dayName),
            ),
            const SizedBox(height: 12),
            // التاريخ
            _label('التاريخ'),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(context: context,
                  initialDate: selectedDate, firstDate: DateTime(2024), lastDate: DateTime(2030));
                if (picked != null) setD(() => selectedDate = DateTime(picked.year, picked.month, picked.day, selectedDate.hour, selectedDate.minute));
              },
              child: Container(
                padding: const EdgeInsets.all(12), width: double.infinity,
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)),
                child: Text('${selectedDate.year}-${selectedDate.month.toString().padLeft(2,'0')}-${selectedDate.day.toString().padLeft(2,'0')}',
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 14)),
              ),
            ),
            const SizedBox(height: 12),
            // الوقت
            _label('وقت الامتحان'),
            InkWell(
              onTap: () async {
                final picked = await showTimePicker(context: context,
                  initialTime: TimeOfDay(hour: selectedDate.hour, minute: selectedDate.minute));
                if (picked != null) setD(() => selectedDate = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, picked.hour, picked.minute));
              },
              child: Container(
                padding: const EdgeInsets.all(12), width: double.infinity,
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)),
                child: Text(_fmtTime(selectedDate), style: const TextStyle(fontFamily: 'Cairo', fontSize: 14)),
              ),
            ),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16336B), elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              onPressed: () {
                if (isEdit) {
                  FirestoreService.updateExam(exam['id'], subject, dayName, selectedDate, branch: branch);
                } else {
                  FirestoreService.addExam(subject, dayName, selectedDate, branch: branch);
                }
                Navigator.pop(context);
              },
              child: Text(isEdit ? 'حفظ' : 'إضافة', style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    ));
  }

  Color _branchColor(dynamic b) {
    if (b == 'علمي') return const Color(0xFF2563EB);
    if (b == 'أدبي') return const Color(0xFFDC2626);
    return const Color(0xFF16336B); // الكل
  }

  Widget _label(String t) => Align(alignment: Alignment.centerRight,
    child: Padding(padding: const EdgeInsets.only(bottom: 6),
      child: Text(t, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey))));

  InputDecoration _dec() => InputDecoration(
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)));

  static String _fmtTime(DateTime d) {
    final h = d.hour > 12 ? d.hour - 12 : (d.hour == 0 ? 12 : d.hour);
    final ampm = d.hour >= 12 ? 'مساءً' : 'صباحاً';
    return '$h:${d.minute.toString().padLeft(2,'0')} $ampm';
  }
}
