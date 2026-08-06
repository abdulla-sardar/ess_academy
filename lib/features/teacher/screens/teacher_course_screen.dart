import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/schools_data.dart';
import '../../../services/firestore_service.dart';
import '../../../services/upload_service.dart';
import 'quiz_builder_screen.dart';

/// شاشة إدارة كورس المدرّس (Moodle-style)
/// المدرّس يختار مادته، يضيف أسابيع/فصول، ويضيف محتوى لكل قسم
class TeacherCourseScreen extends StatefulWidget {
  const TeacherCourseScreen({super.key});

  @override
  State<TeacherCourseScreen> createState() => _TeacherCourseScreenState();
}

class _TeacherCourseScreenState extends State<TeacherCourseScreen> {
  String? _courseId;
  String? _subject;
  String _organizeBy = 'weeks';
  String _track = 'علمي';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMyCourse();
  }

  Future<void> _loadMyCourse() async {
    final courses = await FirestoreService.myCourses().first;
    if (!mounted) return;
    if (courses.isNotEmpty) {
      setState(() {
        _courseId = courses.first['id'];
        _subject = courses.first['subject'];
        _organizeBy = courses.first['organizeBy'] ?? 'weeks';
        _track = courses.first['track'] ?? 'علمي';
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: Text(_subject == null ? 'كورسي' : 'كورس $_subject ($_track)',
            style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)))
            : _courseId == null
                ? _buildSetup(isDark)
                : _buildCourse(isDark),
        floatingActionButton: _courseId == null ? null : FloatingActionButton.extended(
          onPressed: _addSectionDialog,
          backgroundColor: const Color(0xFF16336B),
          icon: const Icon(Icons.add, color: Colors.white),
          label: Text(_organizeBy == 'weeks' ? 'إضافة أسبوع' : 'إضافة فصل',
            style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  // ===== إعداد الكورس أول مرة =====
  Widget _buildSetup(bool isDark) {
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 90, height: 90,
            decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)])),
            child: const Icon(Icons.school, color: Colors.white, size: 44),
          ),
          const SizedBox(height: 20),
          Text('أنشئ كورسك', style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 8),
          Text('اختر مادتك وطريقة التنظيم', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: textColor.withOpacity(0.6))),
          const SizedBox(height: 28),

          // اختيار المادة
          _label('المادة', textColor),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFEDE9FE))),
            child: DropdownButtonHideUnderline(child: DropdownButton<String>(
              value: _subject, isExpanded: true,
              hint: Text('اختر المادة', style: TextStyle(fontFamily: 'Cairo', color: textColor.withOpacity(0.5))),
              dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: textColor),
              items: SchoolsData.allSubjects.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => _subject = v),
            )),
          ),
          const SizedBox(height: 20),

          // طريقة التنظيم
          _label('طريقة التنظيم', textColor),
          Row(children: [
            _orgChip('أسابيع', 'weeks', textColor, isDark),
            const SizedBox(width: 12),
            _orgChip('فصول', 'chapters', textColor, isDark),
          ]),
          const SizedBox(height: 20),

          // الفرع
          _label('الفرع', textColor),
          Row(children: [
            _trackChip('علمي', textColor, isDark),
            const SizedBox(width: 8),
            _trackChip('أدبي', textColor, isDark),
            const SizedBox(width: 8),
            _trackChip('مشترك', textColor, isDark),
          ]),
          const SizedBox(height: 6),
          Align(alignment: Alignment.centerRight, child: Text(
            'مشترك = يظهر لكل الطلاب (مثل اللغات والإسلامية)',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: textColor.withOpacity(0.5)))),
          const SizedBox(height: 30),

          SizedBox(width: double.infinity, child: GestureDetector(
            onTap: _subject == null ? null : _createCourse,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: _subject == null
                  ? [Colors.grey, Colors.grey]
                  : [const Color(0xFF16336B), const Color(0xFF2C5AAB)]),
                borderRadius: BorderRadius.circular(16)),
              child: const Center(child: Text('إنشاء الكورس',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white))),
            ),
          )),
        ]),
      ),
    );
  }

  Widget _orgChip(String label, String value, Color textColor, bool isDark) {
    final selected = _organizeBy == value;
    return Expanded(child: GestureDetector(
      onTap: () => setState(() => _organizeBy = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: selected ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
          color: selected ? null : (isDark ? Colors.white.withOpacity(0.05) : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? Colors.transparent : (isDark ? Colors.white12 : const Color(0xFFEDE9FE)))),
        child: Center(child: Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700,
          color: selected ? Colors.white : textColor))),
      ),
    ));
  }

  Widget _trackChip(String value, Color textColor, bool isDark) {
    final selected = _track == value;
    return Expanded(child: GestureDetector(
      onTap: () => setState(() => _track = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: selected ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
          color: selected ? null : (isDark ? Colors.white.withOpacity(0.05) : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? Colors.transparent : (isDark ? Colors.white12 : const Color(0xFFEDE9FE)))),
        child: Center(child: Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700,
          color: selected ? Colors.white : textColor))),
      ),
    ));
  }

  Future<void> _createCourse() async {
    setState(() => _loading = true);
    final id = await FirestoreService.createCourse(subject: _subject!, organizeBy: _organizeBy, track: _track);
    if (!mounted) return;
    setState(() { _courseId = id; _loading = false; });
  }

  // ===== عرض الكورس (الأقسام والمحتوى) =====
  Widget _buildCourse(bool isDark) {
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: FirestoreService.sections(_courseId!),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
        final sections = snap.data!;
        if (sections.isEmpty) {
          return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.folder_open, size: 60, color: textColor.withOpacity(0.3)),
            const SizedBox(height: 12),
            Text('ما عندك أقسام بعد', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: textColor.withOpacity(0.6))),
            const SizedBox(height: 4),
            Text(_organizeBy == 'weeks' ? 'اضغط "إضافة أسبوع"' : 'اضغط "إضافة فصل"',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: textColor.withOpacity(0.4))),
          ]));
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          itemCount: sections.length,
          itemBuilder: (context, i) => _sectionCard(sections[i], isDark, textColor),
        );
      },
    );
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
          trailing: PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: textColor.withOpacity(0.5), size: 20),
            onSelected: (v) {
              if (v == 'edit') _editSectionDialog(section);
              if (v == 'delete') _deleteSectionConfirm(section);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('تعديل الاسم', style: TextStyle(fontFamily: 'Cairo'))),
              const PopupMenuItem(value: 'delete', child: Text('حذف', style: TextStyle(fontFamily: 'Cairo', color: AppColors.error))),
            ],
          ),
          children: [
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: FirestoreService.items(_courseId!, section['id']),
              builder: (context, snap) {
                final items = snap.data ?? [];
                return Column(children: [
                  ...items.map((it) => _itemRow(it, section['id'], textColor)),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(children: [
                      _addBtn('فيديو', Icons.videocam, () => _addItemDialog(section['id'], 'video')),
                      const SizedBox(width: 8),
                      _addBtn('PDF', Icons.picture_as_pdf, () => _addItemDialog(section['id'], 'pdf')),
                      const SizedBox(width: 8),
                      _addBtn('كويز', Icons.quiz, () => _addItemDialog(section['id'], 'quiz')),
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
    final isQuiz = item['type'] == 'quiz';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(item['title'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: textColor))),
        if (isQuiz)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Text('${item['questionCount'] ?? 0} سؤال', style: TextStyle(fontFamily: 'Cairo', fontSize: 10, color: color))),
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: textColor.withOpacity(0.4), size: 18),
          padding: EdgeInsets.zero,
          onSelected: (v) {
            if (v == 'edit') {
              if (isQuiz) { _snack('لتعديل الكويز احذفه وأنشئ واحد جديد'); }
              else { _editItemDialog(item, sectionId); }
            }
            if (v == 'delete') _deleteItemConfirm(item, sectionId);
          },
          itemBuilder: (_) => [
            if (!isQuiz) const PopupMenuItem(value: 'edit', child: Text('تعديل', style: TextStyle(fontFamily: 'Cairo'))),
            const PopupMenuItem(value: 'delete', child: Text('حذف', style: TextStyle(fontFamily: 'Cairo', color: AppColors.error))),
          ],
        ),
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

  Widget _label(String t, Color c) => Align(alignment: Alignment.centerRight, child: Padding(
    padding: const EdgeInsets.only(bottom: 8, right: 4),
    child: Text(t, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: c))));

  // ===== Dialogs =====
  void _snack(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Directionality(textDirection: TextDirection.rtl, child: Text(m, style: const TextStyle(fontFamily: 'Cairo'))),
      backgroundColor: const Color(0xFF16336B), behavior: SnackBarBehavior.floating));
  }

  Future<void> _editSectionDialog(Map<String, dynamic> section) async {
    final ctrl = TextEditingController(text: section['title'] ?? '');
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تعديل الاسم', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
        content: TextField(controller: ctrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo'),
          decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(onPressed: () async {
            if (ctrl.text.trim().isNotEmpty) {
              await FirestoreService.updateSection(_courseId!, section['id'], ctrl.text.trim());
            }
            if (context.mounted) Navigator.pop(context);
          }, child: const Text('حفظ', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w700))),
        ],
      ),
    ));
  }

  void _deleteSectionConfirm(Map<String, dynamic> section) {
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('حذف القسم', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text('متأكد تريد حذف "${section['title']}" وكل محتواه؟',
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(onPressed: () async {
            await FirestoreService.deleteSection(_courseId!, section['id']);
            if (context.mounted) Navigator.pop(context);
          }, child: const Text('حذف', style: TextStyle(fontFamily: 'Cairo', color: AppColors.error, fontWeight: FontWeight.w700))),
        ],
      ),
    ));
  }

  Future<void> _editItemDialog(Map<String, dynamic> item, String sectionId) async {
    final titleCtrl = TextEditingController(text: item['title'] ?? '');
    final urlCtrl = TextEditingController(text: item['url'] ?? '');
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تعديل', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: titleCtrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo'),
            decoration: InputDecoration(hintText: 'العنوان', hintStyle: const TextStyle(fontFamily: 'Cairo'),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          const SizedBox(height: 12),
          TextField(controller: urlCtrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
            decoration: InputDecoration(hintText: 'الرابط', hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(onPressed: () async {
            await FirestoreService.updateItem(courseId: _courseId!, sectionId: sectionId, itemId: item['id'],
              data: {'title': titleCtrl.text.trim(), 'url': urlCtrl.text.trim()});
            if (context.mounted) Navigator.pop(context);
          }, child: const Text('حفظ', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w700))),
        ],
      ),
    ));
  }

  void _deleteItemConfirm(Map<String, dynamic> item, String sectionId) {
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('حذف', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text('متأكد تريد حذف "${item['title']}"؟', style: const TextStyle(fontFamily: 'Cairo', fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(onPressed: () async {
            await FirestoreService.deleteItem(courseId: _courseId!, sectionId: sectionId, itemId: item['id']);
            if (context.mounted) Navigator.pop(context);
          }, child: const Text('حذف', style: TextStyle(fontFamily: 'Cairo', color: AppColors.error, fontWeight: FontWeight.w700))),
        ],
      ),
    ));
  }

  Future<void> _addSectionDialog() async {
    final controller = TextEditingController();
    final count = (await FirestoreService.sections(_courseId!).first).length;
    final hint = _organizeBy == 'weeks' ? 'الأسبوع ${count + 1}' : 'الفصل ${count + 1}';
    if (!mounted) return;
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(_organizeBy == 'weeks' ? 'إضافة أسبوع' : 'إضافة فصل',
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
        content: TextField(controller: controller, textAlign: TextAlign.right,
          style: const TextStyle(fontFamily: 'Cairo'),
          decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(fontFamily: 'Cairo'),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(onPressed: () async {
            final title = controller.text.trim().isEmpty ? hint : controller.text.trim();
            await FirestoreService.addSection(_courseId!, title, count);
            if (context.mounted) Navigator.pop(context);
          }, child: const Text('إضافة', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w700))),
        ],
      ),
    ));
  }

  Future<void> _addItemDialog(String sectionId, String type) async {
    // الكويز يفتح شاشة بناء الأسئلة
    if (type == 'quiz') {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => QuizBuilderScreen(courseId: _courseId!, sectionId: sectionId, subject: _subject!)));
      return;
    }
    // PDF: رفع ملف من الجهاز
    if (type == 'pdf') {
      _addPdfDialog(sectionId);
      return;
    }
    // فيديو: رفع ملف محمي أو رابط يوتيوب
    if (type == 'video') {
      _addVideoDialog(sectionId);
      return;
    }
    final titleCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    const typeLabel = 'محاضرة فيديو';
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('إضافة $typeLabel', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: titleCtrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo'),
            decoration: InputDecoration(hintText: 'العنوان', hintStyle: const TextStyle(fontFamily: 'Cairo'),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          const SizedBox(height: 12),
          TextField(controller: urlCtrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
            decoration: InputDecoration(
              hintText: 'رابط الفيديو (يوتيوب)',
              hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(onPressed: () async {
            if (titleCtrl.text.trim().isEmpty) return;
            await FirestoreService.addItem(
              courseId: _courseId!, sectionId: sectionId, type: type,
              title: titleCtrl.text.trim(), url: urlCtrl.text.trim());
            if (context.mounted) Navigator.pop(context);
          }, child: const Text('إضافة', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w700))),
        ],
      ),
    ));
  }

  Future<void> _addVideoDialog(String sectionId) async {
    final titleCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    String mode = 'upload'; // upload | youtube
    String? videoUrl;
    String? videoName;
    bool uploading = false;
    double progress = 0;

    showDialog(context: context, barrierDismissible: false, builder: (_) => StatefulBuilder(
      builder: (context, setD) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('إضافة محاضرة فيديو', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: titleCtrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo'),
              decoration: InputDecoration(hintText: 'عنوان المحاضرة', hintStyle: const TextStyle(fontFamily: 'Cairo'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 14),
            // اختيار النوع
            Row(children: [
              Expanded(child: GestureDetector(
                onTap: () => setD(() => mode = 'upload'),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    gradient: mode == 'upload' ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
                    color: mode == 'upload' ? null : const Color(0xFFF0EDF9),
                    borderRadius: BorderRadius.circular(10)),
                  child: Center(child: Text('رفع محمي 🔒', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700,
                    color: mode == 'upload' ? Colors.white : Colors.black54))),
                ))),
              const SizedBox(width: 8),
              Expanded(child: GestureDetector(
                onTap: () => setD(() => mode = 'youtube'),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    gradient: mode == 'youtube' ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
                    color: mode == 'youtube' ? null : const Color(0xFFF0EDF9),
                    borderRadius: BorderRadius.circular(10)),
                  child: Center(child: Text('رابط يوتيوب', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700,
                    color: mode == 'youtube' ? Colors.white : Colors.black54))),
                ))),
            ]),
            const SizedBox(height: 14),
            if (mode == 'youtube')
              TextField(controller: urlCtrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
                decoration: InputDecoration(hintText: 'رابط الفيديو (يوتيوب)', hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))))
            else ...[
              GestureDetector(
                onTap: uploading ? null : () async {
                  setD(() { uploading = true; progress = 0; });
                  final result = await UploadService.pickAndUploadVideo(
                    onProgress: (p) => setD(() => progress = p));
                  setD(() {
                    uploading = false;
                    if (result != null) { videoUrl = result['url']; videoName = result['name']; }
                  });
                  if (result == null && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('ما تم رفع الفيديو', style: TextStyle(fontFamily: 'Cairo')),
                      backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: videoUrl != null ? const Color(0xFF2E7D32).withOpacity(0.1) : const Color(0xFF16336B).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: (videoUrl != null ? const Color(0xFF2E7D32) : const Color(0xFF16336B)).withOpacity(0.3))),
                  child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      if (uploading)
                        const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF16336B)))
                      else
                        Icon(videoUrl != null ? Icons.check_circle : Icons.video_library,
                          color: videoUrl != null ? const Color(0xFF2E7D32) : const Color(0xFF16336B), size: 20),
                      const SizedBox(width: 8),
                      Flexible(child: Text(
                        uploading ? 'جاري الرفع... ${(progress * 100).toInt()}%' : (videoName ?? 'اختر فيديو من جهازك'),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600,
                          color: videoUrl != null ? const Color(0xFF2E7D32) : const Color(0xFF16336B)))),
                    ]),
                    if (uploading) ...[
                      const SizedBox(height: 8),
                      ClipRRect(borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(value: progress, minHeight: 4,
                          backgroundColor: Colors.grey.withOpacity(0.2), color: const Color(0xFF16336B))),
                    ],
                  ]),
                ),
              ),
              const SizedBox(height: 6),
              const Text('الفيديو المرفوع محمي من التسجيل 🔒',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 10, color: Color(0xFF2E7D32))),
            ],
          ]),
          actions: [
            TextButton(onPressed: uploading ? null : () => Navigator.pop(context),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
            TextButton(onPressed: uploading ? null : () async {
              if (titleCtrl.text.trim().isEmpty) { _snack('اكتب عنوان المحاضرة'); return; }
              final url = mode == 'youtube' ? urlCtrl.text.trim() : videoUrl;
              if (url == null || url.isEmpty) { _snack(mode == 'youtube' ? 'حط رابط الفيديو' : 'ارفع فيديو أول'); return; }
              await FirestoreService.addItem(
                courseId: _courseId!, sectionId: sectionId, type: 'video',
                title: titleCtrl.text.trim(), url: url,
                extra: {'source': mode, 'protected': mode == 'upload'});
              if (context.mounted) Navigator.pop(context);
            }, child: const Text('إضافة', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w700))),
          ],
        ),
      ),
    ));
  }

  Future<void> _addPdfDialog(String sectionId) async {
    final titleCtrl = TextEditingController();
    String? fileUrl;
    String? fileName;
    bool uploading = false;

    showDialog(context: context, builder: (_) => StatefulBuilder(
      builder: (context, setDialogState) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('إضافة ملف PDF', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: titleCtrl, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Cairo'),
              decoration: InputDecoration(hintText: 'عنوان الملف', hintStyle: const TextStyle(fontFamily: 'Cairo'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 14),
            // زر رفع الملف
            GestureDetector(
              onTap: uploading ? null : () async {
                setDialogState(() => uploading = true);
                final result = await UploadService.pickAndUploadFile();
                setDialogState(() {
                  uploading = false;
                  if (result != null) {
                    fileUrl = result['url'];
                    fileName = result['name'];
                  }
                });
                if (result == null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('ما تم اختيار/رفع ملف', style: TextStyle(fontFamily: 'Cairo')),
                    backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: fileUrl != null ? const Color(0xFF2E7D32).withOpacity(0.1) : const Color(0xFF16336B).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: (fileUrl != null ? const Color(0xFF2E7D32) : const Color(0xFF16336B)).withOpacity(0.3))),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  if (uploading)
                    const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF16336B)))
                  else
                    Icon(fileUrl != null ? Icons.check_circle : Icons.upload_file,
                      color: fileUrl != null ? const Color(0xFF2E7D32) : const Color(0xFF16336B), size: 20),
                  const SizedBox(width: 8),
                  Flexible(child: Text(
                    uploading ? 'جاري الرفع...' : (fileName ?? 'اختر ملف PDF'),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600,
                      color: fileUrl != null ? const Color(0xFF2E7D32) : const Color(0xFF16336B)))),
                ]),
              ),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
            TextButton(onPressed: () async {
              if (titleCtrl.text.trim().isEmpty) { _snack('اكتب عنوان الملف'); return; }
              if (fileUrl == null) { _snack('ارفع ملف أول'); return; }
              await FirestoreService.addItem(
                courseId: _courseId!, sectionId: sectionId, type: 'pdf',
                title: titleCtrl.text.trim(), url: fileUrl,
                extra: {'fileName': fileName});
              if (context.mounted) Navigator.pop(context);
            }, child: const Text('إضافة', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w700))),
          ],
        ),
      ),
    ));
  }
}
