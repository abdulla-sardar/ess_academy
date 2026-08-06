import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/schools_data.dart';
import '../../../services/auth_service.dart';
import '../../../services/notification_service.dart';
import '../widgets/aurora_background.dart';
import '../widgets/auth_text_field.dart';

/// شاشة إكمال بيانات الطالب — تظهر بعد الدخول بكوكل لأول مرة
class CompleteProfileScreen extends StatefulWidget {
  /// الاسم القادم من حساب كوكل (يُعبّأ تلقائياً ويقدر يعدّله)
  final String initialName;

  const CompleteProfileScreen({super.key, this.initialName = ''});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _newSchoolController = TextEditingController();

  bool _isLoading = false;

  String _gender = 'ذكر';
  String _branch = 'علمي';
  String _religion = 'مسلم';
  DateTime? _birthDate;
  String _selectedCity = 'أربيل';
  String _schoolType = 'الكل';
  String? _selectedSchool;
  bool _addingNewSchool = false;

  @override
  void initState() {
    super.initState();
    final googleName = AuthService.currentUser?.displayName ?? widget.initialName;
    _nameController = TextEditingController(text: googleName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _newSchoolController.dispose();
    super.dispose();
  }

  List<Map<String, String>> get _filteredSchools =>
      SchoolsData.filterSchools(city: _selectedCity, type: _schoolType);

  int? get _age => _birthDate == null ? null : SchoolsData.calculateAge(_birthDate!);

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 17, 1, 1),
      firstDate: DateTime(now.year - 40),
      lastDate: now,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF16336B), onPrimary: Colors.white),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_birthDate == null) {
      _snack('الرجاء اختيار تاريخ الميلاد');
      return;
    }
    final school = _addingNewSchool ? _newSchoolController.text.trim() : (_selectedSchool ?? '');
    if (school.isEmpty) {
      _snack('الرجاء اختيار مدرستك أو إضافتها');
      return;
    }

    setState(() => _isLoading = true);

    final extra = <String, dynamic>{
      'gender': _gender,
      'branch': _branch,
      'religion': _religion,
      'birthDate': _birthDate?.toIso8601String(),
      'age': _age,
      'city': _selectedCity,
      'school': school,
    };

    final error = await AuthService.completeGoogleProfile(
      name: _nameController.text.trim(),
      extraData: extra,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      _snack(error);
      return;
    }

    // تهيئة الإشعارات بعد اكتمال الحساب
    NotificationService.init();
    Navigator.pushNamedAndRemoveUntil(context, '/student/home', (_) => false);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Directionality(
        textDirection: TextDirection.rtl,
        child: Text(msg, style: const TextStyle(fontFamily: 'Cairo')),
      ),
      backgroundColor: AppColors.error,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white60 : AppColors.textSecondary;
    final fieldBg = isDark ? Colors.white.withOpacity(0.04) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFEDE9FE);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: AuroraBackground(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(26),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),
                    Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.person_add_alt_1, color: Colors.white, size: 36),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('أكمل بياناتك', textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w800, color: textColor)),
                    const SizedBox(height: 6),
                    Text('خطوة أخيرة حتى نجهّز حسابك ونعرض لك موادك',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: subColor)),
                    const SizedBox(height: 26),

                    // الاسم
                    _label('الاسم الكامل', textColor),
                    const SizedBox(height: 8),
                    AuthTextField(
                      hint: 'اسمك الكامل',
                      controller: _nameController,
                      icon: Icons.person_outline,
                      iconColor: const Color(0xFF6E8FC9),
                      validator: (v) => (v == null || v.trim().length < 3) ? 'الرجاء كتابة اسمك' : null,
                    ),
                    const SizedBox(height: 18),

                    // الجنس
                    _label('الجنس', textColor),
                    const SizedBox(height: 8),
                    Row(children: [
                      _chip(_gender == 'ذكر', 'ذكر', Icons.male, () => setState(() => _gender = 'ذكر'), isDark),
                      const SizedBox(width: 10),
                      _chip(_gender == 'أنثى', 'أنثى', Icons.female, () => setState(() => _gender = 'أنثى'), isDark),
                    ]),
                    const SizedBox(height: 18),

                    // الفرع
                    _label('الفرع', textColor),
                    const SizedBox(height: 8),
                    Row(children: [
                      _chip(_branch == 'علمي', 'علمي', Icons.science_outlined, () => setState(() => _branch = 'علمي'), isDark),
                      const SizedBox(width: 10),
                      _chip(_branch == 'أدبي', 'أدبي', Icons.menu_book_outlined, () => setState(() => _branch = 'أدبي'), isDark),
                    ]),
                    const SizedBox(height: 18),

                    // الديانة
                    _label('الديانة (لمادة التربية)', textColor),
                    const SizedBox(height: 8),
                    _dropdown(
                      value: _religion, items: SchoolsData.religions,
                      icon: Icons.brightness_4_outlined, iconColor: const Color(0xFF6E8FC9),
                      onChanged: (v) => setState(() => _religion = v ?? _religion),
                      isDark: isDark, textColor: textColor, fieldBg: fieldBg, borderColor: borderColor,
                    ),
                    const SizedBox(height: 18),

                    // تاريخ الميلاد
                    _label('تاريخ الميلاد', textColor),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _pickBirthDate,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: fieldBg, border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(18)),
                        child: Row(children: [
                          const Icon(Icons.cake_outlined, color: Color(0xFF2C5AAB), size: 22),
                          const SizedBox(width: 12),
                          Text(
                            _birthDate == null
                                ? 'اختر تاريخ ميلادك'
                                : '${_birthDate!.year}/${_birthDate!.month}/${_birthDate!.day}  (العمر: $_age)',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 14,
                              color: _birthDate == null ? subColor : textColor),
                          ),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // المدينة
                    _label('المدينة', textColor),
                    const SizedBox(height: 8),
                    _dropdown(
                      value: _selectedCity, items: SchoolsData.cities,
                      icon: Icons.location_city_outlined, iconColor: const Color(0xFF6E8FC9),
                      onChanged: (v) => setState(() { _selectedCity = v ?? _selectedCity; _selectedSchool = null; }),
                      isDark: isDark, textColor: textColor, fieldBg: fieldBg, borderColor: borderColor,
                    ),
                    const SizedBox(height: 18),

                    // المدرسة
                    _label('المدرسة', textColor),
                    const SizedBox(height: 8),
                    Row(children: [
                      _typeChip('الكل', isDark),
                      const SizedBox(width: 8),
                      _typeChip('حكومي', isDark),
                      const SizedBox(width: 8),
                      _typeChip('أهلي', isDark),
                    ]),
                    const SizedBox(height: 10),
                    if (!_addingNewSchool) _schoolDropdown(isDark, textColor, subColor, fieldBg, borderColor),
                    if (_addingNewSchool)
                      AuthTextField(
                        hint: 'اكتب اسم مدرستك',
                        controller: _newSchoolController,
                        icon: Icons.account_balance,
                        iconColor: const Color(0xFF2C5AAB),
                      ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => setState(() {
                          _addingNewSchool = !_addingNewSchool;
                          _selectedSchool = null;
                        }),
                        icon: Icon(_addingNewSchool ? Icons.list : Icons.add, size: 18, color: const Color(0xFF6E8FC9)),
                        label: Text(_addingNewSchool ? 'اختيار من القائمة' : 'مدرستي مو موجودة؟ أضفها',
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF6E8FC9))),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // زر الحفظ
                    GestureDetector(
                      onTap: _isLoading ? null : _save,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [BoxShadow(color: const Color(0xFF16336B).withOpacity(0.5), blurRadius: 24, offset: const Offset(0, 10))],
                        ),
                        child: Center(
                          child: _isLoading
                              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                              : const Text('حفظ ومتابعة ←', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text, Color color) => Align(
    alignment: Alignment.centerRight,
    child: Text(text, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: color)),
  );

  Widget _chip(bool selected, String label, IconData icon, VoidCallback onTap, bool isDark) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: selected ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
            color: selected ? null : (isDark ? Colors.white.withOpacity(0.04) : Colors.white),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? Colors.transparent : (isDark ? Colors.white12 : const Color(0xFFEDE9FE))),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 18, color: selected ? Colors.white : const Color(0xFF6E8FC9)),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700,
              color: selected ? Colors.white : (isDark ? Colors.white70 : AppColors.textSecondary))),
          ]),
        ),
      ),
    );
  }

  Widget _typeChip(String type, bool isDark) {
    final selected = _schoolType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() { _schoolType = type; _selectedSchool = null; }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: selected ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
            color: selected ? null : (isDark ? Colors.white.withOpacity(0.04) : Colors.white),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? Colors.transparent : (isDark ? Colors.white12 : const Color(0xFFEDE9FE))),
          ),
          child: Center(child: Text(type, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700,
            color: selected ? Colors.white : (isDark ? Colors.white70 : AppColors.textSecondary)))),
        ),
      ),
    );
  }

  Widget _dropdown({required String value, required List<String> items, required IconData icon, required Color iconColor, required void Function(String?) onChanged, required bool isDark, required Color textColor, required Color fieldBg, required Color borderColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(color: fieldBg, border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(18)),
      child: Row(children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value, isExpanded: true, alignment: Alignment.centerRight,
              dropdownColor: isDark ? const Color(0xFF1A1D27) : Colors.white,
              icon: Icon(Icons.keyboard_arrow_down, color: textColor.withOpacity(0.5)),
              style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: textColor),
              items: items.map((c) => DropdownMenuItem(value: c, child: Text(c, textAlign: TextAlign.right))).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ]),
    );
  }

  Widget _schoolDropdown(bool isDark, Color textColor, Color subColor, Color fieldBg, Color borderColor) {
    final schools = _filteredSchools;
    if (schools.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: fieldBg, border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(18)),
        child: Text('لا توجد مدارس بهذا الفلتر، أضف مدرستك',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: subColor), textAlign: TextAlign.center),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(color: fieldBg, border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(18)),
      child: Row(children: [
        const Icon(Icons.account_balance, color: Color(0xFF2C5AAB), size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedSchool,
              hint: Text('اختر مدرستك', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: subColor)),
              isExpanded: true, alignment: Alignment.centerRight,
              dropdownColor: isDark ? const Color(0xFF1A1D27) : Colors.white,
              icon: Icon(Icons.keyboard_arrow_down, color: textColor.withOpacity(0.5)),
              style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: textColor),
              items: schools.map((s) => DropdownMenuItem(
                value: s['name'],
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Flexible(child: Text(s['name']!, overflow: TextOverflow.ellipsis)),
                  Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: s['type'] == 'حكومي' ? const Color(0xFF06B6D4).withOpacity(0.15) : const Color(0xFF2C5AAB).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(s['type']!, style: TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w600,
                      color: s['type'] == 'حكومي' ? const Color(0xFF06B6D4) : const Color(0xFF2C5AAB))),
                  ),
                ]),
              )).toList(),
              onChanged: (v) => setState(() => _selectedSchool = v),
            ),
          ),
        ),
      ]),
    );
  }
}
