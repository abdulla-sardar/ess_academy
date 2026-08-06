import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// صفحة "عن ESS" — قصة المشروع كاملة
class AboutEssScreen extends StatelessWidget {
  const AboutEssScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white70 : AppColors.textSecondary;
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: const Text('عن ESS', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          // Hero
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight, end: Alignment.bottomLeft,
                colors: [Color(0xFF16336B), Color(0xFF2C5AAB), Color(0xFF8B5CF6)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(children: [
              Container(
                width: 96, height: 96,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFDEE2E5),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 18, offset: const Offset(0, 6))],
                ),
                child: ClipOval(
                  child: Image.network(
                    'https://firebasestorage.googleapis.com/v0/b/ess-academy.firebasestorage.app/o/Esslogo.jpg?alt=media&token=5af69991-5149-4d71-a108-7d4d72644c42',
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const Icon(Icons.school, color: Color(0xFF16336B), size: 40),
                    loadingBuilder: (c, child, p) => p == null ? child
                      : const Center(child: CircularProgressIndicator(color: Color(0xFF16336B), strokeWidth: 2)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text('ESS Academy', style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 2),
              Text('Elegant Senior Students', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.white.withValues(alpha: 0.85))),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                child: const Text('منذ 2021', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ]),
          ),
          const SizedBox(height: 16),

          _card(cardBg, isDark, [
            _title('البداية — منذ 2021', textColor),
            _body('بدأت ESS في عام 2021 كفكرة بسيطة بين طلاب يطمحون لشيء أكبر: أن لا يواجه طالب السنة المنتهية رحلته وحيداً. ما كان مجرد قروب أو صفحة، بل بذرة رؤية نمت عاماً بعد عام، حتى صارت اليوم منصّة تعليمية متكاملة تخدم طلاب الصف السادس الإعدادي في عموم إقليم كوردستان.', subColor),
          ]),
          _card(cardBg, isDark, [
            _title('رؤيتنا', textColor),
            _body('نؤمن أن كل طالب — مهما كانت مدرسته أو مدينته — يستحق أدوات تعليمية بمستوى احترافي عالمي، بلغته وقريبة منه. هدفنا أن نحوّل السنة الدراسية الأصعب في حياة الطالب إلى تجربة منظّمة، واضحة، ومُلهمة.', subColor),
          ]),
          _card(cardBg, isDark, [
            _title('فكرة التطبيق', textColor),
            _body('لاحظنا عبر السنين أن طلاب السنة المنتهية يتشتّتون بين عشرات المصادر: قروبات متفرقة، روابط ضائعة، وملفات مبعثرة. فجاء ESS Academy ليجمع كل ذلك في مكان واحد منظّم: محاضرات وملفات مرتّبة حسب الفرع، اختبارات تفاعلية بنقاط ومراتب، نظام تحفيزي يكافئ الاجتهاد، عدّاد وجدول للامتحانات الوزارية، وإشعارات فورية بكل جديد.', subColor),
          ]),
          _card(cardBg, isDark, [
            _title('لماذا ESS؟', textColor),
            _body('لأننا كنّا يوماً في مكان الطالب نفسه، وعرفنا حجم الضغط والتشتّت. بنينا ESS بأيدينا لنمنح الجيل القادم ما تمنّينا لو امتلكناه: منصّة موثوقة، أنيقة، ومجانية، تقف إلى جانب الطالب في أهم عام من حياته الدراسية.', subColor),
          ]),
          _card(cardBg, isDark, [
            _title('من نحن', textColor),
            _body('ESS — Elegant Senior Students — فريق طلابي طموح من إقليم كوردستان، انطلق عام 2021 ولم يتوقف عن التطوير منذ ذلك الحين. نسعى لبناء مستقبل تعليمي رقمي يليق بطلابنا، خطوة بخطوة، وعاماً بعد عام.', subColor),
          ]),

          const SizedBox(height: 10),
          const Center(child: _RgbText('من الطلاب… إلى الطلاب', fontSize: 20, weight: FontWeight.w800)),
          const SizedBox(height: 10),
          Center(child: Text('© 2021–2026 ESS · Elegant Senior Students',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: subColor))),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _card(Color bg, bool isDark, List<Widget> children) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
  );

  Widget _title(String text, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      Container(width: 4, height: 18, decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
        borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 8),
      Text(text, style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: color)),
    ]),
  );

  Widget _body(String text, Color color) => Text(text, textAlign: TextAlign.justify,
    style: TextStyle(fontFamily: 'Cairo', fontSize: 14, height: 2.0, color: color));
}

/// نص بألوان RGB متحركة
class _RgbText extends StatefulWidget {
  final String text;
  final double fontSize;
  final FontWeight weight;
  const _RgbText(this.text, {this.fontSize = 14, this.weight = FontWeight.w700});

  @override
  State<_RgbText> createState() => _RgbTextState();
}

class _RgbTextState extends State<_RgbText> with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const colors = [
      Color(0xFFFF0000), Color(0xFFFF00FF), Color(0xFF16336B),
      Color(0xFF0000FF), Color(0xFF00FFFF), Color(0xFF00FF00),
      Color(0xFFFFFF00), Color(0xFFFF0000),
    ];
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        return ShaderMask(
          shaderCallback: (rect) => LinearGradient(
            // الحركة من اليمين لليسار
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: colors,
            // إزاحة الألوان تدريجياً لتعطي إحساس الحركة يمين ← يسار
            transform: _SlideGradient(t),
            tileMode: TileMode.repeated,
          ).createShader(rect),
          child: Text(widget.text, textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Cairo', fontSize: widget.fontSize, fontWeight: widget.weight, color: Colors.white)),
        );
      },
    );
  }
}

/// يحرّك تدرّج الألوان أفقياً (يمين ← يسار)
class _SlideGradient extends GradientTransform {
  final double t;
  const _SlideGradient(this.t);
  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    // إزاحة بعرض الصندوق حسب تقدّم الأنميشن
    return Matrix4.translationValues(-bounds.width * t, 0, 0);
  }
}
