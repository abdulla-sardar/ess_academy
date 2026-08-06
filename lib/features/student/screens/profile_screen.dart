import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/schools_data.dart';
import '../../../services/storage_service.dart';
import '../../../services/firestore_service.dart';
import '../../../services/upload_service.dart';
import '../widgets/rgb_border_card.dart';
import '../widgets/sky_background.dart';
import 'settings/edit_profile_screen.dart';
import 'settings/notifications_settings_screen.dart';
import 'settings/change_password_screen.dart';
import 'settings/theme_settings_screen.dart';
import 'settings/language_settings_screen.dart';
import 'settings/help_support_screen.dart';
import 'settings/about_ess_screen.dart';
import 'settings/privacy_policy_screen.dart';
import 'achievements_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const String devTelegram = 'https://t.me/abdusardar';
  static const String devEmail = 'abdu.sardar26@gmail.com';
  static const String appWebsite = 'https://ess-study.online';

  Map<String, dynamic>? _userData;
  bool _uploadingAvatar = false;
  int _quizzesDone = 0;
  int _subjectsCount = 0;
  int _rank = 0;
  String _appVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) setState(() => _appVersion = info.version);
    } catch (_) {}
  }

  Future<void> _loadUser() async {
    final data = await FirestoreService.getCurrentUserData();
    final quizzes = await FirestoreService.countMyQuizzes();
    final rankData = await FirestoreService.myRank();
    if (!mounted) return;
    final branch = (data?['branch'] ?? 'علمي').toString();
    final religion = (data?['religion'] ?? '').toString();
    setState(() {
      _userData = data;
      _quizzesDone = quizzes;
      _rank = (rankData['rank'] ?? 0) as int;
      _subjectsCount = SchoolsData.getSubjectsForStudent(
        branch: branch, religion: religion).length;
    });
  }

  Future<void> _changeAvatar() async {
    final file = await UploadService.pickImage();
    if (file == null) return;
    setState(() => _uploadingAvatar = true);
    final url = await UploadService.uploadAvatar(file);
    if (url != null) {
      await FirestoreService.updateUserData({'avatar': url});
      await StorageService.setUserAvatar(url);
      await _loadUser();
    }
    if (!mounted) return;
    setState(() => _uploadingAvatar = false);
    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('فشل رفع الصورة', style: TextStyle(fontFamily: 'Cairo')),
        backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (ok) return;
      // جرّب وضع المتصفح داخل التطبيق
      if (await launchUrl(uri, mode: LaunchMode.platformDefault)) return;
    } catch (_) {}
    // لو فشل كلشي — انسخ الرابط للطالب
    await Clipboard.setData(ClipboardData(text: url));
    _snack('تم نسخ الرابط: $url');
  }

  Future<void> _openEmail(String email) async {
    final uri = Uri(scheme: 'mailto', path: email, query: 'subject=ESS Academy');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      await Clipboard.setData(ClipboardData(text: email));
      _snack('تم نسخ الإيميل: $email');
    }
  }

  void _go(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Directionality(textDirection: TextDirection.rtl,
          child: Text(msg, style: const TextStyle(fontFamily: 'Cairo'))),
        backgroundColor: const Color(0xFF16336B),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showEmailDialog() {
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.mail, color: Color(0xFF16336B)),
          SizedBox(width: 8),
          Text('إيميل المطور', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
        ]),
        content: const SelectableText(devEmail, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: Color(0xFF16336B))),
        actions: [
          TextButton(
            onPressed: () { Clipboard.setData(const ClipboardData(text: devEmail)); Navigator.pop(context); _snack('تم نسخ الإيميل'); },
            child: const Text('نسخ', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () { Navigator.pop(context); _openEmail(devEmail); },
            child: const Text('فتح', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF2C5AAB), fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    ));
  }

  void _confirmLogout() {
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تسجيل الخروج', style: TextStyle(fontFamily: 'Cairo', fontSize: 17, fontWeight: FontWeight.w700)),
        content: const Text('متأكد تريد تسجيل الخروج؟', style: TextStyle(fontFamily: 'Cairo', fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(
            onPressed: () async {
              await StorageService.clearAll();
              if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
            },
            child: const Text('خروج', style: TextStyle(fontFamily: 'Cairo', color: AppColors.error, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.background;
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white54 : AppColors.textSecondary;

    final name = StorageService.userName.isEmpty ? 'طالب ESS' : StorageService.userName;
    final email = StorageService.userEmail.isEmpty ? 'student@esskrd.com' : StorageService.userEmail;

    // بيانات حقيقية من Firestore
    final d = _userData ?? {};
    final branch = (d['branch'] ?? 'علمي').toString();
    final city = (d['city'] ?? '—').toString();
    final school = (d['school'] ?? '—').toString();
    final religion = (d['religion'] ?? '').toString();
    final age = d['age'] != null ? '${d['age']} سنة' : '—';
    final points = (d['points'] ?? 0).toString();
    final avatar = (d['avatar'] ?? '').toString();
    final tarbiya = religion == 'مسلم' ? 'إسلامية' : (religion == 'مسيحي' ? 'مسيحية' : 'وطنية');
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        color: bg,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Header background changes with time of day (sun/moon/stars/clouds)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
              child: Stack(children: [
                const Positioned.fill(child: SkyBackground()),
                // تعتيم خفيف لقراءة النص فوق السماء
                Positioned.fill(child: Container(decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.black.withValues(alpha: 0.10), Colors.black.withValues(alpha: 0.30)])))),
                Padding(
                  padding: const EdgeInsets.only(top: 50, bottom: 28),
                  child: Column(children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    IconButton(onPressed: () => _go(const EditProfileScreen()), icon: const Icon(Icons.edit_outlined, color: Colors.white)),
                    const Text('حسابي', style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(width: 48),
                  ]),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _uploadingAvatar ? null : _changeAvatar,
                  child: Stack(children: [
                    Container(
                      width: 90, height: 90,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white,
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 16)],
                        border: Border.all(color: Colors.white, width: 3)),
                      child: _uploadingAvatar
                        ? const Center(child: CircularProgressIndicator(color: Color(0xFF16336B), strokeWidth: 2.5))
                        : (avatar.isNotEmpty
                          ? ClipOval(child: Image.network(avatar, width: 90, height: 90, fit: BoxFit.cover,
                              errorBuilder: (c, e, s) => Center(child: Text(name[0].toUpperCase(),
                                style: const TextStyle(fontFamily: 'Cairo', fontSize: 36, fontWeight: FontWeight.w800, color: Color(0xFF16336B))))))
                          : Center(child: Text(name[0].toUpperCase(),
                              style: const TextStyle(fontFamily: 'Cairo', fontSize: 36, fontWeight: FontWeight.w800, color: Color(0xFF16336B))))),
                    ),
                    Positioned(
                      bottom: 0, right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                          shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                Text(name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 4),
                Text(email, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.white.withValues(alpha: 0.85))),
                const SizedBox(height: 10),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _headerBadge('طالب', Icons.school),
                  const SizedBox(width: 8),
                  _headerBadge(branch, Icons.science),
                ]),
              ]),
                ),
              ]),
            ),

            // Stats
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                _stat('$_subjectsCount', 'المواد', const Color(0xFF16336B), cardBg, subColor),
                const SizedBox(width: 10),
                _stat('$_quizzesDone', 'الاختبارات', const Color(0xFF06B6D4), cardBg, subColor),
                const SizedBox(width: 10),
                _stat(points, 'النقاط', const Color(0xFF2C5AAB), cardBg, subColor),
              ]),
            ),

            // Info
            _section('معلوماتي', Icons.person_outline, cardBg, textColor, isDark, [
              _infoRow(Icons.cake_outlined, 'العمر', age, subColor, textColor),
              _infoRow(Icons.account_balance_outlined, 'المدرسة', school, subColor, textColor),
              _infoRow(Icons.location_city_outlined, 'المدينة', city, subColor, textColor),
              _infoRow(Icons.science_outlined, 'الفرع', branch, subColor, textColor),
              _infoRow(Icons.mosque_outlined, 'التربية', tarbiya, subColor, textColor, isLast: true),
            ]),

            // Achievements
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.military_tech, color: Color(0xFF2C5AAB), size: 20),
                  const SizedBox(width: 8),
                  Text('إنجازاتي', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
                  const Spacer(),
                  TextButton(
                    onPressed: () => _go(const AchievementsScreen()),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    child: const Text('عرض الكل', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Color(0xFF16336B), fontWeight: FontWeight.w700)),
                  ),
                ]),
                const SizedBox(height: 16),
                Builder(builder: (_) {
                  final pts = int.tryParse(points) ?? 0;
                  return Wrap(spacing: 12, runSpacing: 12, children: [
                    _badge('🎯', 'أول اختبار', const Color(0xFF2E7D32), _quizzesDone >= 1),
                    _badge('🔥', '5 اختبارات', const Color(0xFF2C5AAB), _quizzesDone >= 5),
                    _badge('⭐', '100 نقطة', const Color(0xFF16336B), pts >= 100),
                    _badge('💎', '500 نقطة', const Color(0xFF00897B), pts >= 500),
                    _badge('🏆', '1000 نقطة', const Color(0xFFFFD700), pts >= 1000),
                    _badge('🥇', 'المركز الأول', const Color(0xFFB0BEC5), _rank == 1 && pts > 0),
                    _badge('👑', 'أسطورة • 2000', const Color(0xFF9C27B0), pts >= 2000),
                  ]);
                }),
              ]),
            ),

            // Settings
            _section('الإعدادات', Icons.settings_outlined, cardBg, textColor, isDark, [
              _settingRow(Icons.person_outline, 'تعديل الملف الشخصي', subColor, textColor, () => _go(const EditProfileScreen())),
              _settingRow(Icons.notifications_outlined, 'الإشعارات', subColor, textColor, () => _go(const NotificationsSettingsScreen())),
              _settingRow(Icons.lock_outline, 'تغيير كلمة المرور', subColor, textColor, () => _go(const ChangePasswordScreen())),
              _settingRow(Icons.dark_mode_outlined, 'المظهر (فاتح/داكن)', subColor, textColor, () => _go(const ThemeSettingsScreen())),
              _settingRow(Icons.language_outlined, 'اللغة', subColor, textColor, () => _go(const LanguageSettingsScreen())),
              _settingRow(Icons.help_outline, 'المساعدة والدعم', subColor, textColor, () => _go(const HelpSupportScreen()), isLast: true),
            ]),

            // About
            _section('عن التطبيق', Icons.info_outline, cardBg, textColor, isDark, [
              _infoRow(Icons.verified_outlined, 'الإصدار', 'v$_appVersion', subColor, textColor),
              _settingRow(Icons.auto_stories_outlined, 'عن ESS', subColor, textColor, () => _go(const AboutEssScreen())),
              _settingRow(Icons.public, 'الموقع الرسمي', subColor, textColor, () => _openUrl(appWebsite)),
              _settingRow(Icons.star_outline, 'قيّم التطبيق', subColor, textColor, () => _snack('شكراً! التقييم متاح بعد النشر على Play Store')),
              _settingRow(Icons.share_outlined, 'شارك التطبيق', subColor, textColor, () => Share.share('حمّل تطبيق ESS Academy - منصة طلاب صف 12 في كوردستان 🦁\n$appWebsite')),
              _settingRow(Icons.privacy_tip_outlined, 'سياسة الخصوصية', subColor, textColor, () => _go(const PrivacyPolicyScreen()), isLast: true),
            ]),

            // Developer card with RGB border
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: RgbBorderCard(
                borderRadius: 20,
                borderWidth: 3,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF15131F) : const Color(0xFF1A1A2E),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Column(children: [
                    Text('تطوير وبرمجة', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withValues(alpha: 0.7))),
                    const SizedBox(height: 10),
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(shape: BoxShape.circle,
                        gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                        boxShadow: [BoxShadow(color: const Color(0xFF16336B).withValues(alpha: 0.5), blurRadius: 16)]),
                      child: const Center(child: Icon(Icons.code, color: Colors.white, size: 30)),
                    ),
                    const SizedBox(height: 12),
                    const Text('Abdullah Sardar',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                    const SizedBox(height: 2),
                    Text('مهندس برمجيات • Software Engineer',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withValues(alpha: 0.7))),
                    const SizedBox(height: 16),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      _devButton(Icons.telegram, 'تلكرام', () => _openUrl(devTelegram)),
                      const SizedBox(width: 12),
                      _devButton(Icons.mail_outline, 'إيميل', _showEmailDialog),
                    ]),
                  ]),
                ),
              ),
            ),

            // Logout
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: GestureDetector(
                onTap: _confirmLogout,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.error.withValues(alpha: 0.3))),
                  child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.logout, color: AppColors.error, size: 20),
                    SizedBox(width: 8),
                    Text('تسجيل الخروج', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.error)),
                  ]),
                ),
              ),
            ),

            // Copyright
            Padding(
              padding: const EdgeInsets.only(bottom: 100, top: 4),
              child: Column(children: [
                Text('© 2026 ESS - Elegant Senior Students',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600, color: subColor)),
                const SizedBox(height: 2),
                Text('جميع الحقوق محفوظة لكروب ESS',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: subColor.withValues(alpha: 0.7))),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerBadge(String text, IconData icon) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: Colors.white, size: 14),
      const SizedBox(width: 4),
      Text(text, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
    ]),
  );

  Widget _stat(String value, String label, Color color, Color cardBg, Color subColor) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)]),
      child: Column(children: [
        Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w800, color: color)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: subColor)),
      ]),
    ),
  );

  Widget _section(String title, IconData icon, Color cardBg, Color textColor, bool isDark, List<Widget> children) => Container(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(18),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, color: const Color(0xFF16336B), size: 20),
        const SizedBox(width: 8),
        Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
      ]),
      const SizedBox(height: 8),
      ...children,
    ]),
  );

  Widget _infoRow(IconData icon, String label, String value, Color subColor, Color textColor, {bool isLast = false}) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(border: isLast ? null : Border(bottom: BorderSide(color: subColor.withValues(alpha: 0.1)))),
    child: Row(children: [
      Icon(icon, size: 20, color: subColor),
      const SizedBox(width: 12),
      Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: subColor)),
      const Spacer(),
      Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
    ]),
  );

  Widget _settingRow(IconData icon, String label, Color subColor, Color textColor, VoidCallback onTap, {bool isLast = false}) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(border: isLast ? null : Border(bottom: BorderSide(color: subColor.withValues(alpha: 0.1)))),
      child: Row(children: [
        Container(width: 38, height: 38,
          decoration: BoxDecoration(color: const Color(0xFF16336B).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 20, color: const Color(0xFF16336B))),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w600, color: textColor))),
        Icon(Icons.chevron_left, color: subColor, size: 22),
      ]),
    ),
  );

  Widget _badge(String emoji, String label, Color color, bool unlocked) => Opacity(
    opacity: unlocked ? 1 : 0.4,
    child: Column(children: [
      Container(
        width: 58, height: 58,
        decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: unlocked ? 0.5 : 0.2), width: 2)),
        child: Center(child: Text(emoji, style: const TextStyle(fontSize: 26))),
      ),
      const SizedBox(height: 4),
      SizedBox(width: 64, child: Text(label, textAlign: TextAlign.center, maxLines: 2,
        style: TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w600, color: color))),
    ]),
  );

  Widget _devButton(IconData icon, String label, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: Colors.white, size: 18),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
      ]),
    ),
  );
}
