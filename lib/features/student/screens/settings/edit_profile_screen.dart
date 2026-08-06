import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/schools_data.dart';
import '../../../../services/storage_service.dart';
import '../../../../services/firestore_service.dart';
import '../../../../services/upload_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _schoolController;

  String _city = 'أربيل';
  String _branch = 'علمي';
  String _religion = 'مسلم';
  String _gender = 'ذكر';
  DateTime? _birthDate;
  String _avatar = '';

  bool _loading = true;
  bool _saving = false;
  bool _uploadingAvatar = false;

  static const _religions = ['مسلم', 'مسيحي', 'أخرى'];
  static const _genders = ['ذكر', 'أنثى'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: StorageService.userName);
    _emailController = TextEditingController(text: StorageService.userEmail);
    _schoolController = TextEditingController();
    _loadData();
  }

  Future<void> _loadData() async {
    final d = await FirestoreService.getCurrentUserData();
    if (!mounted) return;
    setState(() {
      if (d != null) {
        _nameController.text = (d['name'] ?? StorageService.userName).toString();
        _emailController.text = (d['email'] ?? StorageService.userEmail).toString();
        _schoolController.text = (d['school'] ?? '').toString();
        final city = (d['city'] ?? '').toString();
        if (SchoolsData.cities.contains(city)) _city = city;
        final branch = (d['branch'] ?? '').toString();
        if (SchoolsData.branches.contains(branch)) _branch = branch;
        final rel = (d['religion'] ?? '').toString();
        if (_religions.contains(rel)) _religion = rel;
        final g = (d['gender'] ?? '').toString();
        if (_genders.contains(g)) _gender = g;
        final bd = d['birthDate'];
        if (bd != null) _birthDate = DateTime.tryParse(bd.toString());
        _avatar = (d['avatar'] ?? '').toString();
      }
      _loading = false;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _schoolController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(2008, 1, 1),
      firstDate: DateTime(1995),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: Color(0xFF16336B))),
        child: child!),
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _changeAvatar() async {
    final file = await UploadService.pickImage();
    if (file == null) return;
    setState(() => _uploadingAvatar = true);
    final url = await UploadService.uploadAvatar(file);
    if (url != null) {
      await FirestoreService.updateUserData({'avatar': url});
      await StorageService.setUserAvatar(url);
      if (mounted) setState(() => _avatar = url);
    }
    if (!mounted) return;
    setState(() => _uploadingAvatar = false);
    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Directionality(textDirection: TextDirection.rtl, child: Text('فشل رفع الصورة', style: TextStyle(fontFamily: 'Cairo'))),
        backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
    }
  }

  Future<void> _contactAdminForSchool() async {
    const adminTelegram = 'https://t.me/ElegantSenior';
    final uri = Uri.parse(adminTelegram);
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      if (await launchUrl(uri, mode: LaunchMode.platformDefault)) return;
    } catch (_) {}
    await Clipboard.setData(const ClipboardData(text: adminTelegram));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Directionality(textDirection: TextDirection.rtl,
          child: Text('تم نسخ رابط الإدارة: t.me/ElegantSenior', style: TextStyle(fontFamily: 'Cairo'))),
        backgroundColor: Color(0xFF16336B), behavior: SnackBarBehavior.floating));
    }
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Directionality(textDirection: TextDirection.rtl, child: Text('الرجاء كتابة الاسم', style: TextStyle(fontFamily: 'Cairo'))),
        backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
      return;
    }
    setState(() => _saving = true);
    final name = _nameController.text.trim();
    final data = <String, dynamic>{
      'name': name,
      'city': _city,
      'religion': _religion,
      'gender': _gender,
    };
    if (_birthDate != null) {
      data['birthDate'] = _birthDate!.toIso8601String();
      data['age'] = SchoolsData.calculateAge(_birthDate!);
    }
    try {
      await FirestoreService.updateUserData(data);
      await StorageService.setUserName(name);
    } catch (_) {}
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Directionality(textDirection: TextDirection.rtl, child: Text('تم حفظ التعديلات ✅', style: TextStyle(fontFamily: 'Cairo'))),
      backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white60 : AppColors.textSecondary;
    final fieldBg = isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFEDE9FE);

    final name = _nameController.text;
    final birthText = _birthDate == null ? 'اختر تاريخ ميلادك'
        : '${_birthDate!.year}/${_birthDate!.month}/${_birthDate!.day}'
          '  (${SchoolsData.calculateAge(_birthDate!)} سنة)';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: _appBar('تعديل الملف الشخصي'),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)))
            : ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: GestureDetector(
                onTap: _uploadingAvatar ? null : _changeAvatar,
                child: Stack(children: [
                  Container(
                    width: 100, height: 100,
                    decoration: const BoxDecoration(shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)])),
                    child: _uploadingAvatar
                        ? const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                        : (_avatar.isNotEmpty
                            ? ClipOval(child: Image.network(_avatar, width: 100, height: 100, fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => _letterAvatar(name)))
                            : _letterAvatar(name)),
                  ),
                  Positioned(bottom: 0, left: 0, child: Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(color: const Color(0xFF2C5AAB), shape: BoxShape.circle, border: Border.all(color: isDark ? AppColors.darkBackground : Colors.white, width: 2)),
                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 16))),
                ]),
              ),
            ),
            const SizedBox(height: 28),

            _label('الاسم الكامل', textColor),
            _field(_nameController, Icons.person_outline, fieldBg, borderColor, textColor, onChanged: (_) => setState(() {})),
            const SizedBox(height: 16),

            _label('البريد الإلكتروني', textColor),
            _field(_emailController, Icons.mail_outline, fieldBg, borderColor, textColor, enabled: false),
            Text('ما تقدر تغير الإيميل', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: subColor)),
            const SizedBox(height: 16),

            _label('الجنس', textColor),
            _dropdown(_gender, _genders, Icons.wc, (v) => setState(() => _gender = v!), isDark, textColor, fieldBg, borderColor),
            const SizedBox(height: 16),

            _label('تاريخ الميلاد', textColor),
            GestureDetector(
              onTap: _pickBirthDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(color: fieldBg, border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  const Icon(Icons.cake_outlined, color: Color(0xFF16336B), size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(birthText, style: TextStyle(fontFamily: 'Cairo', fontSize: 14,
                    color: _birthDate == null ? subColor : textColor))),
                  Icon(Icons.calendar_today_outlined, color: subColor, size: 18),
                ]),
              ),
            ),
            const SizedBox(height: 16),

            _label('الفرع', textColor),
            _lockedField(_branch, Icons.science, fieldBg, borderColor, textColor, subColor),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: _contactAdminForSchool,
              child: Row(children: [
                const Icon(Icons.info_outline, size: 14, color: Color(0xFF6E8FC9)),
                const SizedBox(width: 6),
                Expanded(child: RichText(
                  textAlign: TextAlign.right,
                  text: TextSpan(
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: subColor),
                    children: const [
                      TextSpan(text: 'لتغيير فرعك، '),
                      TextSpan(text: 'تواصل مع الإدارة',
                        style: TextStyle(color: Color(0xFF6E8FC9), fontWeight: FontWeight.w800, decoration: TextDecoration.underline)),
                    ],
                  ),
                )),
              ]),
            ),
            const SizedBox(height: 16),

            _label('الدين (المادة التربوية)', textColor),
            _dropdown(_religion, _religions, Icons.menu_book_outlined, (v) => setState(() => _religion = v!), isDark, textColor, fieldBg, borderColor),
            const SizedBox(height: 16),

            _label('المدينة', textColor),
            _dropdown(_city, SchoolsData.cities, Icons.location_city, (v) => setState(() => _city = v!), isDark, textColor, fieldBg, borderColor),
            const SizedBox(height: 16),

            _label('المدرسة', textColor),
            _field(_schoolController, Icons.account_balance_outlined, fieldBg, borderColor, textColor, enabled: false),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: _contactAdminForSchool,
              child: Row(children: [
                const Icon(Icons.info_outline, size: 14, color: Color(0xFF6E8FC9)),
                const SizedBox(width: 6),
                Expanded(child: RichText(
                  textAlign: TextAlign.right,
                  text: TextSpan(
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: subColor),
                    children: const [
                      TextSpan(text: 'لتغيير مدرستك، '),
                      TextSpan(text: 'تواصل مع الإدارة',
                        style: TextStyle(color: Color(0xFF6E8FC9), fontWeight: FontWeight.w800, decoration: TextDecoration.underline)),
                    ],
                  ),
                )),
              ]),
            ),
            const SizedBox(height: 30),

            GestureDetector(
              onTap: _saving ? null : _save,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                  borderRadius: BorderRadius.circular(16)),
                child: Center(child: _saving
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                  : const Text('حفظ التعديلات', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white))),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _letterAvatar(String name) => Center(child: Text(
    name.isNotEmpty ? name[0].toUpperCase() : 'E',
    style: const TextStyle(fontFamily: 'Cairo', fontSize: 40, fontWeight: FontWeight.w800, color: Colors.white)));

  PreferredSizeWidget _appBar(String title) => AppBar(
    title: Text(title, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
    flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
    foregroundColor: Colors.white, elevation: 0,
  );

  Widget _label(String t, Color c) => Padding(padding: const EdgeInsets.only(bottom: 8, right: 4),
    child: Text(t, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: c)));

  // حقل مقفّل للعرض فقط (معلومة حساسة تتغير عبر الإدارة)
  Widget _lockedField(String value, IconData icon, Color bg, Color border, Color textColor, Color subColor) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
    decoration: BoxDecoration(color: bg, border: Border.all(color: border), borderRadius: BorderRadius.circular(16)),
    child: Row(children: [
      Icon(icon, color: const Color(0xFF16336B), size: 20),
      const SizedBox(width: 10),
      Expanded(child: Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: textColor))),
      Icon(Icons.lock_outline, color: subColor, size: 16),
    ]),
  );

  Widget _field(TextEditingController c, IconData icon, Color bg, Color border, Color textColor, {bool enabled = true, void Function(String)? onChanged}) => TextField(
    controller: c, enabled: enabled, onChanged: onChanged, textAlign: TextAlign.right,
    style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: textColor),
    decoration: InputDecoration(
      filled: true, fillColor: bg,
      suffixIcon: Icon(icon, color: const Color(0xFF16336B), size: 20),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF16336B), width: 1.5)),
      disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: border)),
    ),
  );

  Widget _dropdown(String value, List<String> items, IconData icon, void Function(String?) onChanged, bool isDark, Color textColor, Color bg, Color border) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(color: bg, border: Border.all(color: border), borderRadius: BorderRadius.circular(16)),
    child: Row(children: [
      Icon(icon, color: const Color(0xFF16336B), size: 20),
      const SizedBox(width: 10),
      Expanded(child: DropdownButtonHideUnderline(child: DropdownButton<String>(
        value: value, isExpanded: true, alignment: Alignment.centerRight,
        dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
        icon: Icon(Icons.keyboard_arrow_down, color: textColor.withValues(alpha: 0.5)),
        style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: textColor),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, textAlign: TextAlign.right))).toList(),
        onChanged: onChanged))),
    ]),
  );
}
