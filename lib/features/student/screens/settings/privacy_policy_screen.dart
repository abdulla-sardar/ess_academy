import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// صفحة سياسة الخصوصية — داخل التطبيق
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
          title: const Text('سياسة الخصوصية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(children: [
              const Icon(Icons.privacy_tip_outlined, color: Colors.white, size: 38),
              const SizedBox(height: 8),
              const Text('خصوصيتك تهمنا', textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Cairo', fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 4),
              Text('آخر تحديث: 2026',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withValues(alpha: 0.9))),
            ]),
          ),
          const SizedBox(height: 16),

          _card(cardBg, isDark, [
            _t('مقدمة', textColor),
            _b('في تطبيق ESS Academy نحترم خصوصيتك ونلتزم بحماية بياناتك الشخصية. توضّح هذه السياسة ما البيانات التي نجمعها، وكيف نستخدمها ونحميها.', subColor),
          ]),
          _card(cardBg, isDark, [
            _t('البيانات التي نجمعها', textColor),
            _b('• معلومات الحساب: الاسم، البريد الإلكتروني، كلمة المرور (مشفّرة).\n• المعلومات الدراسية: الفرع، المدرسة، المدينة، تاريخ الميلاد، والديانة (لتحديد مادة التربية).\n• بيانات الاستخدام: النقاط، نتائج الاختبارات، والمحتوى الذي تتصفّحه.\n• صورة الملف الشخصي (اختيارية) إذا قمت برفعها.', subColor),
          ]),
          _card(cardBg, isDark, [
            _t('كيف نستخدم بياناتك', textColor),
            _b('• لإنشاء حسابك وتسجيل دخولك بأمان.\n• لعرض المواد والمحتوى المناسب لفرعك ومرحلتك.\n• لحساب نقاطك وترتيبك بين الطلاب.\n• لإرسال إشعارات بالمحتوى الجديد والإعلانات.\n• لتحسين التطبيق وتجربة الاستخدام.', subColor),
          ]),
          _card(cardBg, isDark, [
            _t('تخزين البيانات وحمايتها', textColor),
            _b('تُخزَّن بياناتك بأمان على خوادم Google Firebase، وهي منصّة عالمية موثوقة تستخدم التشفير لحماية المعلومات. كلمات المرور لا تُحفظ كنص صريح أبداً، بل تُشفّر بالكامل.', subColor),
          ]),
          _card(cardBg, isDark, [
            _t('مشاركة البيانات', textColor),
            _b('نحن لا نبيع بياناتك الشخصية لأي طرف ثالث. تبقى معلوماتك ضمن التطبيق وتُستخدم فقط للأغراض التعليمية الموضّحة أعلاه. قد يظهر اسمك ونقاطك في قوائم الترتيب (المراتب) للطلاب الآخرين.', subColor),
          ]),
          _card(cardBg, isDark, [
            _t('حقوقك', textColor),
            _b('• يمكنك تعديل بياناتك في أي وقت من صفحة "تعديل الملف الشخصي".\n• يمكنك تغيير كلمة مرورك متى شئت.\n• يمكنك طلب حذف حسابك وبياناتك بالتواصل معنا.', subColor),
          ]),
          _card(cardBg, isDark, [
            _t('خصوصية الطلاب القاصرين', textColor),
            _b('تطبيقنا موجّه لطلاب المرحلة الإعدادية. نحرص على جمع الحد الأدنى من البيانات اللازمة للخدمة التعليمية فقط، ولا نستخدمها لأي غرض تجاري.', subColor),
          ]),
          _card(cardBg, isDark, [
            _t('التواصل معنا', textColor),
            _b('لأي استفسار حول خصوصيتك أو بياناتك، تواصل معنا عبر:\n• البريد الإلكتروني: admin@esskrd.com\n• تلكرام: @ElegantSenior', subColor),
          ]),

          const SizedBox(height: 8),
          Center(child: Text('© 2021–2026 ESS · Elegant Senior Students',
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

  Widget _t(String text, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      Container(width: 4, height: 18, decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
        borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 8),
      Text(text, style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: color)),
    ]),
  );

  Widget _b(String text, Color color) => Text(text, textAlign: TextAlign.justify,
    style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, height: 2.0, color: color));
}
