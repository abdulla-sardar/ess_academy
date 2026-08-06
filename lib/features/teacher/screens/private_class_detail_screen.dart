import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/firestore_service.dart';
import '../../../services/upload_service.dart';
import 'quiz_builder_screen.dart';

/// إدارة صف داخلي: المحتوى + الطلاب
class PrivateClassDetailScreen extends StatefulWidget {
  final Map<String, dynamic> classData;
  const PrivateClassDetailScreen({super.key, required this.classData});

  @override
  State<PrivateClassDetailScreen> createState() => _PrivateClassDetailScreenState();
}

class _PrivateClassDetailScreenState extends State<PrivateClassDetailScreen> {
  String get _classId => widget.classData['id'];
  String get _subject => widget.classData['subject'] ?? '';
  String get _organizeBy => widget.classData['organizeBy'] ?? 'weeks';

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
            title: Text(widget.classData['title'] ?? 'الصف', style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
            flexibleSpace: Container(decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
            foregroundColor: Colors.white, elevation: 0,
            bottom: const TabBar(
              indicatorColor: Colors.white, labelColor: Colors.white, unselectedLabelColor: Colors.white70,
              labelStyle: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
              tabs: [Tab(text: 'المحتوى'), Tab(text: 'الطلاب')],
            ),
          ),
          body: TabBarView(children: [_contentTab(isDark), _studentsTab(isDark)]),
        ),
      ),
    );
  }

  // ===== تاب المحتوى =====
  Widget _contentTab(bool isDark) {
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return Stack(children: [
      StreamBuilder<List<Map<String, dynamic>>>(
        stream: FirestoreService.privateSections(_classId),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
          final sections = snap.data!;
          if (sections.isEmpty) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.folder_open, size: 60, color: textColor.withOpacity(0.3)),
              const SizedBox(height: 12),
              Text(_organizeBy == 'weeks' ? 'اضغط + لإضافة أسبوع' : 'اضغط + لإضافة فصل',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: textColor.withOpacity(0.5))),
            ]));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: sections.length,
            itemBuilder: (context, i) => _sectionCard(sections[i], isDark, textColor),
          );
        },
      ),
      Positioned(bottom: 16, left: 16, child: FloatingActionButton.extended(
        onPressed: _addSectionDialog,
        backgroundColor: const Color(0xFF16336B),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(_organizeBy == 'weeks' ? 'إضافة أسبوع' : 'إضافة فصل',
          style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.w700)),
      )),
    ]);
  }

  Widget _sectionCard(Map<String, dynamic> section, bool isDark, Color textColor) {
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 8)]),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          leading: Container(width: 40, height: 40,
            decoration: BoxDecoration(color: const Color(0xFF16336B).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.folder, color: Color(0xFF16336B), size: 20)),
          title: Text(section['title'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
          trailing: IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
            onPressed: () => _deleteSection(section)),
          children: [
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: FirestoreService.privateItems(_classId, section['id']),
              builder: (context, snap) {
                final items = snap.data ?? [];
                return Column(children: [
                  ...items.map((it) => _itemRow(it, section['id'], textColor)),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(children: [
                      _addBtn('فيديو', Icons.videocam, () => _addVideoDialog(section['id'])),
                      const SizedBox(width: 8),
                      _addBtn('PDF', Icons.picture_as_pdf, () => _addPdfDialog(section['id'])),
                      const SizedBox(width: 8),
                      _addBtn('كويز', Icons.quiz, () => _addQuiz(section['id'])),
                    ]),
                  ),
                ]);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemRow(Map<String, dynamic> item, String sectionId, Color textColor) {
    IconData icon; Color color;
    switch (item['type']) {
      case 'video': icon = Icons.play_circle_outline; color = const Color(0xFF16336B); break;
      case 'pdf': icon = Icons.picture_as_pdf; color = const Color(0xFF2C5AAB); break;
      default: icon = Icons.quiz_outlined; color = const Color(0xFF06B6D4);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(item['title'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: textColor))),
        IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(),
          icon: Icon(Icons.delete_outline, color: textColor.withOpacity(0.4), size: 18),
          onPressed: () async => FirestoreService.deletePrivateItem(_classId, sectionId, item['id'])),
      ]),
    );
  }

  Widget _addBtn(String label, IconData icon, VoidCallback onTap) => Expanded(child: GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(color: const Color(0xFF16336B).withOpacity(0.08), borderRadius: BorderRadius.circular(10)),
      child: Column(children: [
        Icon(icon, color: const Color(0xFF16336B), size: 18),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF16336B))),
      ]),
    ),
  ));

  // ===== تاب الطلاب =====
  Widget _studentsTab(bool isDark) {
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: FirestoreService.classMembers(_classId),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
        final members = snap.data!;
        final pending = members.where((m) => m['status'] == 'pending').toList();
        final approved = members.where((m) => m['status'] == 'approved').toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (pending.isNotEmpty) ...[
              Text('طلبات الانضمام (${pending.length})', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
              const SizedBox(height: 10),
              ...pending.map((m) => _pendingCard(m, isDark, textColor)),
              const SizedBox(height: 20),
            ],
            Text('الطلاب المعتمدون (${approved.length})', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
            const SizedBox(height: 10),
            if (approved.isEmpty)
              Text('ما في طلاب بعد', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: textColor.withOpacity(0.5)))
            else
              ...approved.map((m) => _approvedCard(m, isDark, textColor)),
          ],
        );
      },
    );
  }

  Widget _pendingCard(Map<String, dynamic> m, bool isDark, Color textColor) {
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 8)]),
      child: Row(children: [
        Container(width: 42, height: 42,
          decoration: const BoxDecoration(shape: BoxShape.circle,
            gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)])),
          child: Center(child: Text((m['name'] ?? 'ط').toString()[0],
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(m['name'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
          Text(m['school'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: textColor.withOpacity(0.5))),
        ])),
        IconButton(icon: const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 28),
          onPressed: () => FirestoreService.approveMember(_classId, m['uid'])),
        IconButton(icon: const Icon(Icons.cancel, color: AppColors.error, size: 28),
          onPressed: () => FirestoreService.rejectMember(_classId, m['uid'])),
      ]),
    );
  }

  Widget _approvedCard(Map<String, dynamic> m, bool isDark, Color textColor) {
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 6)]),
      child: Row(children: [
        Container(width: 40, height: 40,
          decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF2E7D32).withOpacity(0.15)),
          child: const Icon(Icons.verified, color: Color(0xFF2E7D32), size: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(m['name'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
          Text(m['school'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: textColor.withOpacity(0.5))),
        ])),
        IconButton(icon: const Icon(Icons.person_remove_outlined, color: AppColors.error, size: 20),
          onPressed: () => FirestoreService.rejectMember(_classId, m['uid'])),
      ]),
    );
  }

  // ===== Dialogs =====
  void _snack(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Directionality(textDirection: TextDirection.rtl, child: Text(m, style: const TextStyle(fontFamily: 'Cairo'))),
      backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
  }

  Future<void> _addSectionDialog() async {
    final ctrl = TextEditingController();
    final count = (await FirestoreService.privateSections(_classId).first).length;
    final hint = _organizeBy == 'weeks' ? 'الأسبوع ${count + 1}' : 'الفصل ${count + 1}';
    if (!mounted) return;
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(_organizeBy == 'weeks' ? 'إضافة أسبوع' : 'إضافة فصل', style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
        content: TextField(controller: ctrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo'),
          decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(fontFamily: 'Cairo'),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(onPressed: () async {
            final title = ctrl.text.trim().isEmpty ? hint : ctrl.text.trim();
            await FirestoreService.addPrivateSection(_classId, title, count);
            if (context.mounted) Navigator.pop(context);
          }, child: const Text('إضافة', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w700))),
        ],
      ),
    ));
  }

  void _deleteSection(Map<String, dynamic> section) {
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('حذف', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text('حذف "${section['title']}" وكل محتواه؟', style: const TextStyle(fontFamily: 'Cairo', fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(onPressed: () async {
            await FirestoreService.deletePrivateSection(_classId, section['id']);
            if (context.mounted) Navigator.pop(context);
          }, child: const Text('حذف', style: TextStyle(fontFamily: 'Cairo', color: AppColors.error, fontWeight: FontWeight.w700))),
        ],
      ),
    ));
  }

  void _addQuiz(String sectionId) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => QuizBuilderScreen(courseId: _classId, sectionId: sectionId, subject: _subject, isPrivate: true)));
  }

  Future<void> _addVideoDialog(String sectionId) async {
    final titleCtrl = TextEditingController();
    String? videoUrl; String? videoName; bool uploading = false; double progress = 0;
    showDialog(context: context, barrierDismissible: false, builder: (_) => StatefulBuilder(
      builder: (context, setD) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('إضافة فيديو محمي 🔒', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: titleCtrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo'),
              decoration: InputDecoration(hintText: 'عنوان المحاضرة', hintStyle: const TextStyle(fontFamily: 'Cairo'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: uploading ? null : () async {
                setD(() { uploading = true; progress = 0; });
                final result = await UploadService.pickAndUploadVideo(onProgress: (p) => setD(() => progress = p));
                setD(() { uploading = false; if (result != null) { videoUrl = result['url']; videoName = result['name']; } });
                if (result == null && context.mounted) _snack('ما تم رفع الفيديو');
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: videoUrl != null ? const Color(0xFF2E7D32).withOpacity(0.1) : const Color(0xFF16336B).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: (videoUrl != null ? const Color(0xFF2E7D32) : const Color(0xFF16336B)).withOpacity(0.3))),
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    if (uploading) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF16336B)))
                    else Icon(videoUrl != null ? Icons.check_circle : Icons.video_library, color: videoUrl != null ? const Color(0xFF2E7D32) : const Color(0xFF16336B), size: 20),
                    const SizedBox(width: 8),
                    Flexible(child: Text(uploading ? 'جاري الرفع... ${(progress * 100).toInt()}%' : (videoName ?? 'اختر فيديو'),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: videoUrl != null ? const Color(0xFF2E7D32) : const Color(0xFF16336B)))),
                  ]),
                  if (uploading) ...[const SizedBox(height: 8), ClipRRect(borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(value: progress, minHeight: 4, backgroundColor: Colors.grey.withOpacity(0.2), color: const Color(0xFF16336B)))],
                ]),
              ),
            ),
          ]),
          actions: [
            TextButton(onPressed: uploading ? null : () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
            TextButton(onPressed: uploading ? null : () async {
              if (titleCtrl.text.trim().isEmpty) { _snack('اكتب العنوان'); return; }
              if (videoUrl == null) { _snack('ارفع فيديو'); return; }
              await FirestoreService.addPrivateItem(classId: _classId, sectionId: sectionId, type: 'video',
                title: titleCtrl.text.trim(), url: videoUrl, extra: {'protected': true});
              if (context.mounted) Navigator.pop(context);
            }, child: const Text('إضافة', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w700))),
          ],
        ),
      ),
    ));
  }

  Future<void> _addPdfDialog(String sectionId) async {
    final titleCtrl = TextEditingController();
    String? fileUrl; String? fileName; bool uploading = false;
    showDialog(context: context, builder: (_) => StatefulBuilder(
      builder: (context, setD) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('إضافة ملف PDF', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: titleCtrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo'),
              decoration: InputDecoration(hintText: 'عنوان الملف', hintStyle: const TextStyle(fontFamily: 'Cairo'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: uploading ? null : () async {
                setD(() => uploading = true);
                final result = await UploadService.pickAndUploadFile();
                setD(() { uploading = false; if (result != null) { fileUrl = result['url']; fileName = result['name']; } });
                if (result == null && context.mounted) _snack('ما تم رفع الملف');
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: fileUrl != null ? const Color(0xFF2E7D32).withOpacity(0.1) : const Color(0xFF16336B).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: (fileUrl != null ? const Color(0xFF2E7D32) : const Color(0xFF16336B)).withOpacity(0.3))),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  if (uploading) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF16336B)))
                  else Icon(fileUrl != null ? Icons.check_circle : Icons.upload_file, color: fileUrl != null ? const Color(0xFF2E7D32) : const Color(0xFF16336B), size: 20),
                  const SizedBox(width: 8),
                  Flexible(child: Text(uploading ? 'جاري الرفع...' : (fileName ?? 'اختر ملف PDF'),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: fileUrl != null ? const Color(0xFF2E7D32) : const Color(0xFF16336B)))),
                ]),
              ),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
            TextButton(onPressed: () async {
              if (titleCtrl.text.trim().isEmpty) { _snack('اكتب العنوان'); return; }
              if (fileUrl == null) { _snack('ارفع ملف'); return; }
              await FirestoreService.addPrivateItem(classId: _classId, sectionId: sectionId, type: 'pdf',
                title: titleCtrl.text.trim(), url: fileUrl, extra: {'fileName': fileName});
              if (context.mounted) Navigator.pop(context);
            }, child: const Text('إضافة', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w700))),
          ],
        ),
      ),
    ));
  }
}
