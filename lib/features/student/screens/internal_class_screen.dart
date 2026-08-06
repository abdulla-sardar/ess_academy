import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/firestore_service.dart';
import 'internal_class_view_screen.dart';

/// صفحة الصف الداخلي للطالب
class InternalClassScreen extends StatefulWidget {
  const InternalClassScreen({super.key});

  @override
  State<InternalClassScreen> createState() => _InternalClassScreenState();
}

class _InternalClassScreenState extends State<InternalClassScreen> {
  final _codeCtrl = TextEditingController();
  bool _joining = false;
  bool _loading = true;
  List<Map<String, dynamic>> _classes = [];

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadClasses() async {
    setState(() => _loading = true);
    final list = await FirestoreService.myJoinedClasses();
    if (!mounted) return;
    setState(() { _classes = list; _loading = false; });
  }

  Future<void> _join() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) return;
    setState(() => _joining = true);
    final result = await FirestoreService.joinPrivateClass(code);
    if (!mounted) return;
    setState(() => _joining = false);
    String msg; Color color;
    switch (result) {
      case 'sent': msg = 'تم إرسال طلبك! بانتظار موافقة الأستاذ'; color = const Color(0xFF2E7D32); _codeCtrl.clear(); break;
      case 'already': msg = 'أنت منضم لهذا الصف مسبقاً'; color = const Color(0xFF16336B); break;
      case 'pending': msg = 'طلبك قيد المراجعة'; color = AppColors.warning; break;
      default: msg = 'الكود غير صحيح'; color = AppColors.error;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Directionality(textDirection: TextDirection.rtl, child: Text(msg, style: const TextStyle(fontFamily: 'Cairo'))),
      backgroundColor: color, behavior: SnackBarBehavior.floating));
    if (result == 'sent') _loadClasses();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadClasses,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 8),
                // العنوان
                Row(children: [
                  Container(width: 48, height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF06B6D4)]),
                      borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.lock, color: Colors.white, size: 26)),
                  const SizedBox(width: 12),
                  Text('الصف الداخلي', style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w800, color: textColor)),
                ]),
                const SizedBox(height: 12),
                // الكابشن الرسمي
                Text(
                  'انضم إلى الصفوف الخاصة بأساتذتك عبر إدخال الرمز المخصّص. بعد موافقة الأستاذ، يمكنك الوصول إلى المحتوى التعليمي الحصري للصف من محاضرات وملفات واختبارات.',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 13, height: 1.7, color: textColor.withValues(alpha: 0.6)),
                ),
                const SizedBox(height: 20),
                // خانة الكود
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05), blurRadius: 10)]),
                  child: Column(children: [
                    TextField(
                      controller: _codeCtrl, textAlign: TextAlign.center, textCapitalization: TextCapitalization.characters,
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 4, color: textColor),
                      decoration: InputDecoration(
                        hintText: 'أدخل الرمز',
                        hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 16, letterSpacing: 1, color: textColor.withValues(alpha: 0.3)),
                        filled: true, fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF7F5FF),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
                      onPressed: _joining ? null : _join,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16336B),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0),
                      child: _joining
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                        : const Text('انضمام', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                    )),
                  ]),
                ),
                const SizedBox(height: 24),
                // صفوفي
                if (_loading)
                  const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator(color: Color(0xFF16336B))))
                else if (_classes.isNotEmpty) ...[
                  Text('صفوفي', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
                  const SizedBox(height: 10),
                  ..._classes.map((c) => _classCard(c, isDark, textColor)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _classCard(Map<String, dynamic> c, bool isDark, Color textColor) {
    final approved = c['memberStatus'] == 'approved';
    return GestureDetector(
      onTap: approved
        ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => InternalClassViewScreen(classData: c)))
        : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)]),
        child: Row(children: [
          Container(width: 48, height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: approved
                ? [const Color(0xFF16336B), const Color(0xFF2C5AAB)]
                : [Colors.grey, Colors.grey.shade400]),
              borderRadius: BorderRadius.circular(12)),
            child: Icon(approved ? Icons.lock_open : Icons.hourglass_top, color: Colors.white, size: 24)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c['title'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
            Text('${c['teacherName'] ?? ''} • ${c['subject'] ?? ''}',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: textColor.withValues(alpha: 0.6))),
          ])),
          if (approved)
            const Icon(Icons.arrow_back_ios, size: 16, color: Color(0xFF16336B))
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
              child: const Text('بانتظار الموافقة', style: TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFB25000)))),
        ]),
      ),
    );
  }
}
