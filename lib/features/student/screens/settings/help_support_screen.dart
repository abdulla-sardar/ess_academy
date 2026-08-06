import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';

/// صفحة المساعدة والدعم — دليل كامل للتطبيق + أسئلة شائعة + تواصل
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const String groupTelegram = 'https://t.me/ElegantSenior';
  static const String devTelegram = 'https://t.me/abdusardar';
  static const String supportEmail = 'admin@esskrd.com';

  // دليل استخدام التطبيق (شرح كامل لكل قسم)
  static const guide = [
    {
      'icon': '🏠', 'title': 'الصفحة الرئيسية',
      'body': 'أول ما تفتح التطبيق تشوف نقاطك، ترتيبك بين الطلاب، آخر الإعلانات، وأفضل 3 طلاب. ومن هنا توصل بسرعة لكل أقسام التطبيق.'
    },
    {
      'icon': '📚', 'title': 'المواد والمحاضرات',
      'body': 'من تاب "المواد" تلقى موادك حسب فرعك (علمي/أدبي) ودينك. ادخل أي مادة وتشوف محاضرات الأساتذة: فيديوهات، ملفات PDF، واختبارات — كلها مرتّبة بأسابيع أو فصول.'
    },
    {
      'icon': '📝', 'title': 'الاختبارات (الكويزات)',
      'body': 'كل مادة بيها اختبارات. اختر الاختبار واضغط ابدأ، جاوب الأسئلة، وبالنهاية تشوف نتيجتك فوراً. كل اختبار تخلّصه يزيد نقاطك ويرفع ترتيبك.'
    },
    {
      'icon': '🏆', 'title': 'النقاط والمراتب',
      'body': 'كل ما تحل اختبارات تجمع نقاط. تقدر تشوف ترتيبك على مستوى مدرستك، مدينتك، أو الإقليم كامل — وحتى ترتيب حسب كل مادة. اجمع نقاط وافتح الإنجازات بصفحة حسابك.'
    },
    {
      'icon': '🔐', 'title': 'الصفوف الخاصة',
      'body': 'لو أستاذك سوّى صف خاص، يعطيك كود. ادخله بتاب الصفوف وأرسل طلب انضمام. بعد ما يوافق الأستاذ، توصل لكل محتوى الصف.'
    },
    {
      'icon': '📅', 'title': 'جدول الامتحانات الوزارية',
      'body': 'بالصفحة الرئيسية تلقى عدّاد للامتحان الجاي والأيام المتبقية، مع الجدول الكامل لامتحاناتك الوزارية حسب فرعك.'
    },
    {
      'icon': '🔔', 'title': 'الإشعارات',
      'body': 'يوصلك إشعار فوري بكل جديد: محاضرة، اختبار، موافقة على صف، أو إعلان عام من الإدارة. تلقى كل إشعاراتك بمركز الإشعارات.'
    },
    {
      'icon': '👤', 'title': 'حسابي',
      'body': 'من صفحة حسابي تشوف معلوماتك، إحصائياتك، وإنجازاتك. وتقدر تعدّل ملفك الشخصي، تغيّر صورتك، كلمة المرور، اللغة، والمظهر (فاتح/داكن).'
    },
  ];

  static const faqs = [
    {'q': 'كيف أبدأ اختبار؟', 'a': 'ادخل المادة من تاب المواد، اختر اختبار من المتاح واضغط ابدأ.'},
    {'q': 'كيف أشوف المحاضرات؟', 'a': 'من تاب المواد، اختر المادة وبعدها تشوف كل المحاضرات مرتّبة.'},
    {'q': 'كيف أرتقي بالمراتب؟', 'a': 'كل ما تحل اختبارات تجمع نقاط وترتفع بالترتيب تلقائياً.'},
    {'q': 'نسيت كلمة المرور، شأسوي؟', 'a': 'بصفحة الدخول اضغط "نسيت كلمة المرور" وأدخل إيميلك، يوصلك رابط إعادة التعيين.'},
    {'q': 'كيف أغيّر الفرع أو المدرسة؟', 'a': 'من حسابي ← تعديل الملف الشخصي.'},
    {'q': 'كيف أدخل صف خاص؟', 'a': 'خذ الكود من أستاذك، وادخله بقسم الصفوف وأرسل طلب انضمام.'},
    {'q': 'ما تطلع مدرستي بالقائمة؟', 'a': 'وقت التسجيل اضغط "أضف مدرستك" واكتب اسمها يدوياً.'},
    {'q': 'كيف أبدّل الوضع الليلي؟', 'a': 'من حسابي ← المظهر (فاتح/داكن).'},
  ];

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      if (await launchUrl(uri, mode: LaunchMode.platformDefault)) return;
    } catch (_) {}
    await Clipboard.setData(ClipboardData(text: url));
  }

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
          title: const Text('المساعدة والدعم', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          // intro
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight, end: Alignment.bottomLeft,
                colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(children: [
              const Icon(Icons.support_agent, color: Colors.white, size: 40),
              const SizedBox(height: 10),
              const Text('كيف نقدر نساعدك؟', textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 6),
              Text('دليل كامل لاستخدام ESS Academy + أجوبة لأكثر الأسئلة',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.white.withValues(alpha: 0.9))),
            ]),
          ),
          const SizedBox(height: 24),

          // ===== دليل التطبيق =====
          _heading('📖 دليل استخدام التطبيق', textColor),
          const SizedBox(height: 12),
          ...guide.map((g) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)]),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 44, height: 44, alignment: Alignment.center,
                decoration: BoxDecoration(color: const Color(0xFF16336B).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Text(g['icon']!, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(g['title']!, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
                const SizedBox(height: 4),
                Text(g['body']!, textAlign: TextAlign.justify,
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 13, height: 1.8, color: subColor)),
              ])),
            ]),
          )),

          const SizedBox(height: 12),
          // ===== الأسئلة الشائعة =====
          _heading('❓ الأسئلة الشائعة', textColor),
          const SizedBox(height: 12),
          ...faqs.map((f) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14)),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                iconColor: const Color(0xFF16336B), collapsedIconColor: subColor,
                title: Text(f['q']!, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [Align(alignment: Alignment.centerRight, child: Text(f['a']!,
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: subColor, height: 1.7)))],
              ),
            ),
          )),

          const SizedBox(height: 16),
          // ===== تواصل معنا =====
          _heading('💬 تواصل معنا', textColor),
          const SizedBox(height: 6),
          Text('ما لقيت جوابك؟ تواصل ويانا مباشرة',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: subColor)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _contactCard('كروب ESS', Icons.telegram, const Color(0xFF16336B), () => _open(groupTelegram))),
            const SizedBox(width: 12),
            Expanded(child: _contactCard('تلكرام الدعم', Icons.support_agent, const Color(0xFF2C5AAB), () => _open(devTelegram))),
          ]),
          const SizedBox(height: 12),
          _contactCardWide('راسلنا على الإيميل', supportEmail, Icons.mail_outline, () => _open('mailto:$supportEmail?subject=دعم ESS Academy'), cardBg, textColor, subColor, isDark),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _heading(String text, Color color) => Text(text,
    style: TextStyle(fontFamily: 'Cairo', fontSize: 17, fontWeight: FontWeight.w800, color: color));

  Widget _contactCard(String title, IconData icon, Color color, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Column(children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: color)),
      ]),
    ),
  );

  Widget _contactCardWide(String title, String subtitle, IconData icon, VoidCallback onTap,
      Color cardBg, Color textColor, Color subColor, bool isDark) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)]),
      child: Row(children: [
        Container(width: 44, height: 44,
          decoration: BoxDecoration(color: const Color(0xFF2C5AAB).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.mail_outline, color: Color(0xFF2C5AAB), size: 22)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: subColor)),
        ])),
        Icon(Icons.chevron_left, color: subColor, size: 22),
      ]),
    ),
  );
}
