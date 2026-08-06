import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/firestore_service.dart';
import '../../../services/upload_service.dart';

/// أنواع الأسئلة
/// mcq: اختيار من متعدد | truefalse: صح/خطأ | text: إجابة نصية | multi: اختيار متعدد الإجابات
class QuizBuilderScreen extends StatefulWidget {
  final String courseId;
  final String sectionId;
  final String subject;
  final bool isPrivate;

  const QuizBuilderScreen({
    super.key,
    required this.courseId,
    required this.sectionId,
    required this.subject,
    this.isPrivate = false,
  });

  @override
  State<QuizBuilderScreen> createState() => _QuizBuilderScreenState();
}

class _QuizBuilderScreenState extends State<QuizBuilderScreen> {
  final _titleCtrl = TextEditingController();
  final List<_QuestionDraft> _questions = [_QuestionDraft()];
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    for (final q in _questions) { q.dispose(); }
    super.dispose();
  }

  int get _totalPoints => _questions.fold(0, (s, q) => s + q.points);

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) { _snack('اكتب عنوان الكويز'); return; }
    for (int i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      if (q.questionCtrl.text.trim().isEmpty) { _snack('السؤال ${i + 1} فارغ'); return; }
      if (q.type == 'mcq' || q.type == 'multi') {
        final used = q.optionCtrls.take(q.optionCount);
        if (used.any((c) => c.text.trim().isEmpty)) { _snack('أكمل خيارات السؤال ${i + 1}'); return; }
        if (q.type == 'multi' && !q.multiCorrect.contains(true)) { _snack('اختر إجابة صحيحة للسؤال ${i + 1}'); return; }
      }
      if (q.type == 'text' && q.answerCtrl.text.trim().isEmpty) { _snack('اكتب جواب السؤال ${i + 1}'); return; }
    }
    setState(() => _saving = true);

    final questions = <Map<String, dynamic>>[];
    for (final q in _questions) {
      final map = <String, dynamic>{
        'type': q.type,
        'q': q.questionCtrl.text.trim(),
        'points': q.points,
        'image': q.imageUrl,
      };
      switch (q.type) {
        case 'mcq':
          map['options'] = q.optionCtrls.take(q.optionCount).map((c) => c.text.trim()).toList();
          map['correct'] = q.correctIndex;
          break;
        case 'truefalse':
          map['options'] = ['صح', 'خطأ'];
          map['correct'] = q.correctIndex; // 0=صح 1=خطأ
          break;
        case 'multi':
          map['options'] = q.optionCtrls.take(q.optionCount).map((c) => c.text.trim()).toList();
          map['correctList'] = [for (int i = 0; i < q.optionCount; i++) if (q.multiCorrect[i]) i];
          break;
        case 'text':
          map['answer'] = q.answerCtrl.text.trim();
          break;
      }
      questions.add(map);
    }

    if (widget.isPrivate) {
      await FirestoreService.addPrivateQuiz(
        classId: widget.courseId,
        sectionId: widget.sectionId,
        title: _titleCtrl.text.trim(),
        subject: widget.subject,
        questions: questions,
      );
    } else {
      await FirestoreService.addQuiz(
        courseId: widget.courseId,
        sectionId: widget.sectionId,
        title: _titleCtrl.text.trim(),
        subject: widget.subject,
        questions: questions,
      );
    }
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context);
  }

  void _snack(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Directionality(textDirection: TextDirection.rtl, child: Text(m, style: const TextStyle(fontFamily: 'Cairo'))),
      backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: const Text('إنشاء كويز', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
          actions: [
            Center(child: Padding(padding: const EdgeInsets.only(left: 12),
              child: Text('$_totalPoints نقطة', style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)))),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _titleCtrl, textAlign: TextAlign.right,
              style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, color: textColor),
              decoration: InputDecoration(
                hintText: 'عنوان الكويز (مثلاً: اختبار الفصل الأول)',
                hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
                filled: true, fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
            ),
            const SizedBox(height: 16),
            ...List.generate(_questions.length, (i) => _questionCard(i, isDark, textColor)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => setState(() => _questions.add(_QuestionDraft())),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF16336B).withOpacity(0.1), borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF16336B).withOpacity(0.3))),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.add, color: Color(0xFF16336B)),
                  SizedBox(width: 6),
                  Text('إضافة سؤال', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, color: Color(0xFF16336B))),
                ]),
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _saving ? null : _save,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                  borderRadius: BorderRadius.circular(16)),
                child: Center(child: _saving
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                  : const Text('حفظ الكويز', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _questionCard(int index, bool isDark, Color textColor) {
    final q = _questions[index];
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 8)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('السؤال ${index + 1}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF16336B))),
          const Spacer(),
          Text('النقاط:', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: textColor.withOpacity(0.6))),
          const SizedBox(width: 4),
          _pointStepper(q),
          if (_questions.length > 1)
            IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(),
              icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
              onPressed: () => setState(() { _questions.removeAt(index); })),
        ]),
        const SizedBox(height: 10),
        // اختيار نوع السؤال
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            _typeChip(q, 'mcq', 'اختيار', Icons.radio_button_checked, isDark, textColor),
            _typeChip(q, 'truefalse', 'صح/خطأ', Icons.check_circle_outline, isDark, textColor),
            _typeChip(q, 'text', 'نصي', Icons.text_fields, isDark, textColor),
            _typeChip(q, 'multi', 'متعدد', Icons.checklist, isDark, textColor),
          ]),
        ),
        const SizedBox(height: 12),
        // نص السؤال
        TextField(
          controller: q.questionCtrl, textAlign: TextAlign.right,
          style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: textColor),
          decoration: InputDecoration(
            hintText: 'نص السؤال', hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
            filled: true, fillColor: isDark ? Colors.white.withOpacity(0.04) : const Color(0xFFF7F5FF),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
        ),
        const SizedBox(height: 10),
        // صورة السؤال
        _imageSection(q, isDark, textColor),
        const SizedBox(height: 10),
        // المحتوى حسب النوع
        _typeContent(q, isDark, textColor),
      ]),
    );
  }

  Widget _typeChip(_QuestionDraft q, String type, String label, IconData icon, bool isDark, Color textColor) {
    final selected = q.type == type;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: GestureDetector(
        onTap: () => setState(() => q.type = type),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: selected ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
            color: selected ? null : (isDark ? Colors.white.withOpacity(0.05) : const Color(0xFFF0EDF9)),
            borderRadius: BorderRadius.circular(10)),
          child: Row(children: [
            Icon(icon, size: 15, color: selected ? Colors.white : textColor.withOpacity(0.7)),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700,
              color: selected ? Colors.white : textColor.withOpacity(0.7))),
          ]),
        ),
      ),
    );
  }

  Widget _imageSection(_QuestionDraft q, bool isDark, Color textColor) {
    if (q.imageUrl != null) {
      return Stack(children: [
        ClipRRect(borderRadius: BorderRadius.circular(12),
          child: Image.network(q.imageUrl!, height: 120, width: double.infinity, fit: BoxFit.cover)),
        Positioned(top: 4, left: 4, child: GestureDetector(
          onTap: () => setState(() => q.imageUrl = null),
          child: Container(padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
            child: const Icon(Icons.close, color: Colors.white, size: 16)),
        )),
      ]);
    }
    return GestureDetector(
      onTap: q.uploading ? null : () => _pickImage(q),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.04) : const Color(0xFFF7F5FF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF16336B).withOpacity(0.2))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (q.uploading)
            const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF16336B)))
          else
            const Icon(Icons.add_photo_alternate_outlined, size: 18, color: Color(0xFF16336B)),
          const SizedBox(width: 6),
          Text(q.uploading ? 'جاري الرفع...' : 'إضافة صورة (اختياري)',
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF16336B))),
        ]),
      ),
    );
  }

  Future<void> _pickImage(_QuestionDraft q) async {
    final file = await UploadService.pickImage();
    if (file == null) return;
    setState(() => q.uploading = true);
    final url = await UploadService.uploadQuizImage(file);
    if (!mounted) return;
    setState(() {
      q.uploading = false;
      if (url != null) { q.imageUrl = url; } else { _snack('فشل رفع الصورة'); }
    });
  }

  Widget _typeContent(_QuestionDraft q, bool isDark, Color textColor) {
    switch (q.type) {
      case 'text':
        return TextField(
          controller: q.answerCtrl, textAlign: TextAlign.right,
          style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: textColor),
          decoration: InputDecoration(
            hintText: 'الجواب الصحيح (يُقارَن نصياً)', hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
            filled: true, fillColor: isDark ? Colors.white.withOpacity(0.04) : const Color(0xFFEDFBF0),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)),
        );
      case 'truefalse':
        return Row(children: [
          _tfOption(q, 0, 'صح', isDark, textColor),
          const SizedBox(width: 10),
          _tfOption(q, 1, 'خطأ', isDark, textColor),
        ]);
      case 'multi':
        return Column(children: [
          Align(alignment: Alignment.centerRight, child: Text('اختر كل الإجابات الصحيحة:',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: textColor.withOpacity(0.5)))),
          const SizedBox(height: 6),
          ...List.generate(q.optionCount, (oi) => _optionRow(q, oi, isDark, textColor, multi: true)),
          _addOptionBtn(q),
        ]);
      default: // mcq
        return Column(children: [
          Align(alignment: Alignment.centerRight, child: Text('اختر الإجابة الصحيحة:',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: textColor.withOpacity(0.5)))),
          const SizedBox(height: 6),
          ...List.generate(q.optionCount, (oi) => _optionRow(q, oi, isDark, textColor, multi: false)),
          _addOptionBtn(q),
        ]);
    }
  }

  Widget _tfOption(_QuestionDraft q, int idx, String label, bool isDark, Color textColor) {
    final selected = q.correctIndex == idx;
    final color = idx == 0 ? const Color(0xFF2E7D32) : AppColors.error;
    return Expanded(child: GestureDetector(
      onTap: () => setState(() => q.correctIndex = idx),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.15) : (isDark ? Colors.white.withOpacity(0.04) : const Color(0xFFF7F5FF)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? color : Colors.transparent, width: 2)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(selected ? Icons.check_circle : Icons.circle_outlined, color: selected ? color : textColor.withOpacity(0.4), size: 18),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700,
            color: selected ? color : textColor)),
        ]),
      ),
    ));
  }

  Widget _optionRow(_QuestionDraft q, int oi, bool isDark, Color textColor, {required bool multi}) {
    final labels = ['أ', 'ب', 'ج', 'د', 'هـ', 'و'];
    final selected = multi ? q.multiCorrect[oi] : q.correctIndex == oi;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        GestureDetector(
          onTap: () => setState(() {
            if (multi) { q.multiCorrect[oi] = !q.multiCorrect[oi]; }
            else { q.correctIndex = oi; }
          }),
          child: Container(
            width: 30, height: 30,
            decoration: BoxDecoration(
              gradient: selected ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
              color: selected ? null : (isDark ? Colors.white.withOpacity(0.06) : const Color(0xFFF0EDF9)),
              borderRadius: multi ? BorderRadius.circular(8) : null,
              shape: multi ? BoxShape.rectangle : BoxShape.circle),
            child: Center(child: selected
              ? const Icon(Icons.check, color: Colors.white, size: 16)
              : Text(labels[oi], style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: textColor.withOpacity(0.6)))),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: TextField(
          controller: q.optionCtrls[oi], textAlign: TextAlign.right,
          style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: textColor),
          decoration: InputDecoration(
            hintText: 'الخيار ${labels[oi]}', hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
            isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            filled: true, fillColor: isDark ? Colors.white.withOpacity(0.04) : const Color(0xFFF7F5FF),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)),
        )),
        if (q.optionCount > 2)
          IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 32),
            icon: Icon(Icons.remove_circle_outline, color: textColor.withOpacity(0.3), size: 18),
            onPressed: () => setState(() => q.removeOption(oi))),
      ]),
    );
  }

  Widget _addOptionBtn(_QuestionDraft q) {
    if (q.optionCount >= 6) return const SizedBox.shrink();
    return Align(alignment: Alignment.centerRight, child: TextButton.icon(
      onPressed: () => setState(() => q.addOption()),
      icon: const Icon(Icons.add, size: 16, color: Color(0xFF16336B)),
      label: const Text('إضافة خيار', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Color(0xFF16336B))),
    ));
  }

  Widget _pointStepper(_QuestionDraft q) {
    return Row(children: [
      _miniBtn(Icons.remove, () => setState(() { if (q.points > 1) q.points--; })),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Text('${q.points}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF16336B)))),
      _miniBtn(Icons.add, () => setState(() => q.points++)),
    ]);
  }

  Widget _miniBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(width: 24, height: 24,
      decoration: BoxDecoration(color: const Color(0xFF16336B).withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
      child: Icon(icon, size: 16, color: const Color(0xFF16336B))),
  );
}

class _QuestionDraft {
  String type = 'mcq';
  final questionCtrl = TextEditingController();
  final answerCtrl = TextEditingController(); // للنصي
  final List<TextEditingController> optionCtrls = List.generate(6, (_) => TextEditingController());
  int optionCount = 4;
  int correctIndex = 0;
  List<bool> multiCorrect = List.filled(6, false);
  int points = 1;
  String? imageUrl;
  bool uploading = false;

  void addOption() { if (optionCount < 6) optionCount++; }
  void removeOption(int i) {
    if (optionCount <= 2) return;
    // أزح القيم
    for (int j = i; j < optionCount - 1; j++) {
      optionCtrls[j].text = optionCtrls[j + 1].text;
      multiCorrect[j] = multiCorrect[j + 1];
    }
    optionCtrls[optionCount - 1].clear();
    multiCorrect[optionCount - 1] = false;
    optionCount--;
    if (correctIndex >= optionCount) correctIndex = 0;
  }

  void dispose() {
    questionCtrl.dispose();
    answerCtrl.dispose();
    for (final c in optionCtrls) { c.dispose(); }
  }
}
