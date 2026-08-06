import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/schools_data.dart';
import '../../../services/admin_service.dart';
import '../../../services/firestore_service.dart';
import '../../teacher/screens/private_class_detail_screen.dart';
import '../../teacher/screens/quiz_builder_screen.dart';

/// إدارة المحتوى — الأدمن يشوف كل الكورسات والصفوف السرية ويحذف أي شي
class ManageContentScreen extends StatelessWidget {
  const ManageContentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white60 : AppColors.textSecondary;
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
          appBar: AppBar(
            title: const Text('إدارة المحتوى', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
            flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
            foregroundColor: Colors.white, elevation: 0,
            bottom: const TabBar(
              indicatorColor: Colors.white, indicatorWeight: 3,
              labelStyle: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 14),
              tabs: [Tab(text: 'المواد والكورسات'), Tab(text: 'الصفوف السرية')],
            ),
          ),
          body: TabBarView(children: [
            _coursesTab(cardBg, textColor, subColor, isDark),
            _privateTab(cardBg, textColor, subColor, isDark),
          ]),
          floatingActionButton: Builder(
            builder: (ctx) => FloatingActionButton.extended(
              backgroundColor: const Color(0xFF16336B),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('أضف محتوى', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, color: Colors.white)),
              onPressed: () => _addChooser(ctx, isDark),
            ),
          ),
        ),
      ),
    );
  }

  void _addChooser(BuildContext context, bool isDark) {
    showModalBottomSheet(context: context, backgroundColor: Colors.transparent, builder: (_) {
      final bg = isDark ? AppColors.darkSurface : Colors.white;
      final textColor = isDark ? Colors.white : AppColors.textPrimary;
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          decoration: BoxDecoration(color: bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Text('شنو تريد تضيف؟', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: textColor)),
            const SizedBox(height: 16),
            _chooserItem(Icons.menu_book, 'مادة / كورس (تختار الأستاذ)', const Color(0xFF16336B), () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const _AdminCreateCourseScreen(isPrivate: false)));
            }, textColor),
            _chooserItem(Icons.lock, 'صف سري جديد (تختار الأستاذ)', const Color(0xFF06B6D4), () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const _AdminCreateCourseScreen(isPrivate: true)));
            }, textColor),
            const SizedBox(height: 8),
          ]),
        ),
      );
    });
  }

  Widget _chooserItem(IconData icon, String label, Color color, VoidCallback onTap, Color textColor) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Row(children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 22)),
        const SizedBox(width: 14),
        Expanded(child: Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w600, color: textColor))),
        Icon(Icons.chevron_left, color: textColor.withOpacity(0.4)),
      ]),
    ),
  );

  // ===== تاب الكورسات =====
  Widget _coursesTab(Color cardBg, Color textColor, Color subColor, bool isDark) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: AdminService.allCourses(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
        }
        final courses = snap.data ?? [];
        if (courses.isEmpty) {
          return Center(child: Text('ما كو كورسات بعد', style: TextStyle(fontFamily: 'Cairo', color: subColor)));
        }
        courses.sort((a, b) => (a['subject'] ?? '').toString().compareTo((b['subject'] ?? '').toString()));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: courses.length,
          itemBuilder: (_, i) {
            final c = courses[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 8)]),
              child: ListTile(
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => _AdminCourseDetail(courseId: c['id'], subject: (c['subject'] ?? 'كورس').toString()))),
                leading: Container(width: 44, height: 44,
                  decoration: BoxDecoration(color: const Color(0xFF16336B).withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.menu_book, color: Color(0xFF16336B))),
                title: Text((c['subject'] ?? '').toString(), style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
                subtitle: Text('${c['teacherName'] ?? ''} • ${c['track'] ?? 'مشترك'}',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: subColor)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                  onPressed: () => _confirmDelete(context, 'كورس ${c['subject'] ?? ''}', () => AdminService.deleteCourse(c['id'])),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ===== تاب الصفوف السرية =====
  Widget _privateTab(Color cardBg, Color textColor, Color subColor, bool isDark) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: AdminService.allPrivateClasses(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
        }
        final classes = snap.data ?? [];
        if (classes.isEmpty) {
          return Center(child: Text('ما كو صفوف سرية بعد', style: TextStyle(fontFamily: 'Cairo', color: subColor)));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: classes.length,
          itemBuilder: (_, i) {
            final c = classes[i];
            final approved = c['approved'] == true;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 8)]),
              child: ListTile(
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => PrivateClassDetailScreen(classData: c))),
                leading: Container(width: 44, height: 44,
                  decoration: BoxDecoration(color: const Color(0xFF06B6D4).withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.lock, color: Color(0xFF06B6D4))),
                title: Row(children: [
                  Flexible(child: Text((c['title'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: textColor))),
                  const SizedBox(width: 6),
                  if (!approved) Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(color: AppColors.warning.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                    child: const Text('معلّق', style: TextStyle(fontFamily: 'Cairo', fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.warning))),
                ]),
                subtitle: Text('${c['teacherName'] ?? ''} • كود: ${c['code'] ?? ''}',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: subColor)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (!approved)
                    IconButton(icon: const Icon(Icons.check_circle, color: Color(0xFF2E7D32)),
                      onPressed: () => AdminService.approvePrivateClass(c['id'])),
                  IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.error),
                    onPressed: () => _confirmDelete(context, 'صف ${c['title'] ?? ''}', () => AdminService.deletePrivateClass(c['id']))),
                ]),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, String what, Future<void> Function() onDelete) {
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'Cairo', fontSize: 17, fontWeight: FontWeight.w800)),
        content: Text('متأكد تريد حذف "$what" مع كل محتواه؟ ما يمكن التراجع.',
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, height: 1.6)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(onPressed: () async {
            Navigator.pop(context);
            await onDelete();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Directionality(textDirection: TextDirection.rtl, child: Text('تم الحذف 🗑️', style: TextStyle(fontFamily: 'Cairo'))),
                backgroundColor: Color(0xFF16336B), behavior: SnackBarBehavior.floating));
            }
          }, child: const Text('حذف', style: TextStyle(fontFamily: 'Cairo', color: AppColors.error, fontWeight: FontWeight.w800))),
        ],
      ),
    ));
  }
}


/// تفاصيل كورس للأدمن — يضيف أقسام/أسابيع + فيديو/PDF/كويز ويحذف أي شي
class _AdminCourseDetail extends StatelessWidget {
  final String courseId;
  final String subject;
  const _AdminCourseDetail({required this.courseId, required this.subject});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white60 : AppColors.textSecondary;
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: Text('كورس $subject', style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color(0xFF16336B),
          icon: const Icon(Icons.create_new_folder_outlined, color: Colors.white),
          label: const Text('أضف قسم / أسبوع', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, color: Colors.white)),
          onPressed: () => _addSectionDialog(context),
        ),
        body: StreamBuilder<List<Map<String, dynamic>>>(
          stream: FirestoreService.sections(courseId),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
            }
            final sections = snap.data ?? [];
            if (sections.isEmpty) {
              return Center(child: Text('ما كو أقسام بعد — أضف قسم من الزر تحت',
                style: TextStyle(fontFamily: 'Cairo', color: subColor), textAlign: TextAlign.center));
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: sections.map((sec) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 8)]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.folder_outlined, color: Color(0xFF16336B), size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text((sec['title'] ?? '').toString(),
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: textColor))),
                    IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                      onPressed: () => FirestoreService.deleteSection(courseId, sec['id'])),
                  ]),
                  const Divider(),
                  StreamBuilder<List<Map<String, dynamic>>>(
                    stream: FirestoreService.items(courseId, sec['id']),
                    builder: (context, isnap) {
                      final items = isnap.data ?? [];
                      return Column(children: [
                        ...items.map((it) {
                          final type = (it['type'] ?? '').toString();
                          final icon = type == 'quiz' ? Icons.quiz : (type == 'pdf' ? Icons.picture_as_pdf : Icons.play_circle_outline);
                          final color = type == 'quiz' ? const Color(0xFF880E4F) : (type == 'pdf' ? AppColors.error : const Color(0xFF06B6D4));
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(children: [
                              Icon(icon, color: color, size: 18),
                              const SizedBox(width: 8),
                              Expanded(child: Text((it['title'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: textColor))),
                              IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                                icon: Icon(Icons.close, color: subColor, size: 18),
                                onPressed: () => FirestoreService.deleteItem(courseId: courseId, sectionId: sec['id'], itemId: it['id'])),
                            ]),
                          );
                        }),
                        const SizedBox(height: 8),
                        Row(children: [
                          _addBtn('فيديو', Icons.videocam, const Color(0xFF06B6D4),
                            () => _addMediaDialog(context, sec['id'], 'video')),
                          const SizedBox(width: 8),
                          _addBtn('PDF', Icons.picture_as_pdf, AppColors.error,
                            () => _addMediaDialog(context, sec['id'], 'pdf')),
                          const SizedBox(width: 8),
                          _addBtn('كويز', Icons.quiz, const Color(0xFF880E4F),
                            () => Navigator.push(context, MaterialPageRoute(
                              builder: (_) => QuizBuilderScreen(courseId: courseId, sectionId: sec['id'], subject: subject)))),
                        ]),
                      ]);
                    },
                  ),
                ]),
              )).toList(),
            );
          },
        ),
      ),
    );
  }

  Widget _addBtn(String label, IconData icon, Color color, VoidCallback onTap) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Column(children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ]),
      ),
    ),
  );

  Future<void> _addSectionDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    final title = await showDialog<String>(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('قسم / أسبوع / فصل جديد', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800)),
        content: TextField(controller: ctrl, textAlign: TextAlign.right, autofocus: true,
          style: const TextStyle(fontFamily: 'Cairo'),
          decoration: InputDecoration(hintText: 'مثلاً: الأسبوع 1 أو الفصل الأول',
            hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            child: const Text('إضافة', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w800))),
        ],
      ),
    ));
    if (title != null && title.isNotEmpty) {
      await FirestoreService.addSection(courseId, title, DateTime.now().millisecondsSinceEpoch);
    }
  }

  Future<void> _addMediaDialog(BuildContext context, String sectionId, String type) async {
    final titleCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    final isVideo = type == 'video';
    final ok = await showDialog<bool>(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(isVideo ? 'إضافة فيديو' : 'إضافة ملف PDF', style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: titleCtrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo'),
            decoration: InputDecoration(labelText: 'العنوان', labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          const SizedBox(height: 12),
          TextField(controller: urlCtrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo'),
            decoration: InputDecoration(labelText: isVideo ? 'رابط الفيديو (YouTube مثلاً)' : 'رابط الملف',
              labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(onPressed: () => Navigator.pop(context, true),
            child: const Text('إضافة', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w800))),
        ],
      ),
    ));
    if (ok == true && titleCtrl.text.trim().isNotEmpty) {
      await FirestoreService.addItem(
        courseId: courseId, sectionId: sectionId, type: type,
        title: titleCtrl.text.trim(), url: urlCtrl.text.trim(),
        order: DateTime.now().millisecondsSinceEpoch);
    }
  }
}

/// شاشة إنشاء كورس/صف سري للأدمن — يختار الأستاذ والمادة
class _AdminCreateCourseScreen extends StatefulWidget {
  final bool isPrivate;
  const _AdminCreateCourseScreen({required this.isPrivate});

  @override
  State<_AdminCreateCourseScreen> createState() => _AdminCreateCourseScreenState();
}

class _AdminCreateCourseScreenState extends State<_AdminCreateCourseScreen> {
  List<Map<String, dynamic>>? _teachers;
  String? _teacherId;
  String? _teacherName;
  String? _subject;
  String _track = 'علمي';
  final _titleCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final t = await AdminService.teachersOnce();
    if (mounted) setState(() => _teachers = t);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_teacherId == null || _subject == null) {
      _snack('اختر الأستاذ والمادة أول');
      return;
    }
    if (widget.isPrivate && _titleCtrl.text.trim().isEmpty) {
      _snack('اكتب عنوان الصف');
      return;
    }
    setState(() => _saving = true);
    try {
      if (widget.isPrivate) {
        final id = await AdminService.createPrivateClassForTeacher(
          teacherId: _teacherId!, teacherName: _teacherName!, subject: _subject!, title: _titleCtrl.text.trim());
        if (!mounted) return;
        Navigator.pop(context);
        Navigator.push(context, MaterialPageRoute(builder: (_) =>
          PrivateClassDetailScreen(classData: {'id': id, 'title': _titleCtrl.text.trim(), 'subject': _subject, 'organizeBy': 'weeks'})));
      } else {
        final id = await AdminService.createCourseForTeacher(
          teacherId: _teacherId!, teacherName: _teacherName!, subject: _subject!, track: _track);
        if (!mounted) return;
        Navigator.pop(context);
        Navigator.push(context, MaterialPageRoute(builder: (_) => _AdminCourseDetail(courseId: id, subject: _subject!)));
      }
    } catch (e) {
      if (mounted) { setState(() => _saving = false); _snack('خطأ: $e'); }
    }
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Directionality(textDirection: TextDirection.rtl, child: Text(m, style: const TextStyle(fontFamily: 'Cairo'))),
      backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final border = isDark ? Colors.white12 : const Color(0xFFEDE9FE);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: Text(widget.isPrivate ? 'صف سري جديد' : 'كورس جديد', style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        body: _teachers == null
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)))
            : ListView(padding: const EdgeInsets.all(20), children: [
                _label('الأستاذ', textColor),
                _box(border, cardBg, child: DropdownButtonHideUnderline(child: DropdownButton<String>(
                  value: _teacherId, isExpanded: true, alignment: Alignment.centerRight,
                  hint: Text(_teachers!.isEmpty ? 'ما كو مدرسين بعد' : 'اختر الأستاذ', style: const TextStyle(fontFamily: 'Cairo', fontSize: 14)),
                  dropdownColor: cardBg,
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: textColor),
                  items: _teachers!.map((t) => DropdownMenuItem<String>(
                    value: t['id'] as String,
                    child: Text('${t['name'] ?? 'أستاذ'}', textAlign: TextAlign.right))).toList(),
                  onChanged: (v) => setState(() {
                    _teacherId = v;
                    _teacherName = _teachers!.firstWhere((t) => t['id'] == v)['name']?.toString() ?? 'أستاذ';
                  }),
                ))),
                const SizedBox(height: 16),

                _label('المادة', textColor),
                _box(border, cardBg, child: DropdownButtonHideUnderline(child: DropdownButton<String>(
                  value: _subject, isExpanded: true, alignment: Alignment.centerRight,
                  hint: const Text('اختر المادة', style: TextStyle(fontFamily: 'Cairo', fontSize: 14)),
                  dropdownColor: cardBg,
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: textColor),
                  items: SchoolsData.allSubjects.map((s) => DropdownMenuItem<String>(
                    value: s, child: Text(s, textAlign: TextAlign.right))).toList(),
                  onChanged: (v) => setState(() => _subject = v),
                ))),
                const SizedBox(height: 16),

                if (widget.isPrivate) ...[
                  _label('عنوان الصف', textColor),
                  TextField(controller: _titleCtrl, textAlign: TextAlign.right,
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: textColor),
                    decoration: InputDecoration(filled: true, fillColor: cardBg,
                      hintText: 'مثلاً: مراجعة الكيمياء المكثفة',
                      hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.grey),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: border)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF16336B), width: 1.5)))),
                  const SizedBox(height: 16),
                ] else ...[
                  _label('الفرع', textColor),
                  Row(children: [
                    _trackChip('علمي', isDark),
                    const SizedBox(width: 8),
                    _trackChip('أدبي', isDark),
                    const SizedBox(width: 8),
                    _trackChip('مشترك', isDark),
                  ]),
                  const SizedBox(height: 20),
                ],

                GestureDetector(
                  onTap: _saving ? null : _create,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]), borderRadius: BorderRadius.circular(16)),
                    child: Center(child: _saving
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                      : const Text('إنشاء ثم إضافة المحتوى', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white))),
                  ),
                ),
              ]),
      ),
    );
  }

  Widget _label(String t, Color c) => Padding(padding: const EdgeInsets.only(bottom: 8, right: 4),
    child: Text(t, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: c)));

  Widget _box(Color border, Color bg, {required Widget child}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(color: bg, border: Border.all(color: border), borderRadius: BorderRadius.circular(14)),
    child: child,
  );

  Widget _trackChip(String value, bool isDark) {
    final selected = _track == value;
    return GestureDetector(
      onTap: () => setState(() => _track = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          gradient: selected ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
          color: selected ? null : (isDark ? Colors.white10 : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? Colors.transparent : const Color(0xFFEDE9FE)),
        ),
        child: Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700,
          color: selected ? Colors.white : (isDark ? Colors.white70 : AppColors.textSecondary))),
      ),
    );
  }
}
