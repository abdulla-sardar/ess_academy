import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/schools_data.dart';
import '../../../core/utils/validators.dart';
import '../../../services/auth_service.dart';
import '../widgets/aurora_background.dart';
import '../widgets/auth_text_field.dart';
import '../../student/screens/settings/privacy_policy_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _subjectController = TextEditingController();
  final _newSchoolController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _agreedToTerms = false;

  String _role = 'student';
  String _gender = 'ذكر';
  String _branch = 'علمي';
  String _religion = 'مسلم';
  DateTime? _birthDate;
  String _selectedCity = 'أربيل';
  String _schoolType = 'الكل';
  String? _selectedSchool;
  bool _addingNewSchool = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _subjectController.dispose();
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

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Directionality(textDirection: TextDirection.rtl,
          child: Text('الرجاء الموافقة على سياسة الخصوصية للمتابعة',
            style: TextStyle(fontFamily: 'Cairo'))),
          backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
      return;
    }
    if (_role == 'student' && _birthDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء اختيار تاريخ الميلاد'), backgroundColor: AppColors.error));
      return;
    }
    setState(() => _isLoading = true);

    final school = _addingNewSchool ? _newSchoolController.text.trim() : (_selectedSchool ?? '');
    final extra = <String, dynamic>{
      if (_role == 'student') ...{
        'gender': _gender,
        'branch': _branch,
        'religion': _religion,
        'birthDate': _birthDate?.toIso8601String(),
        'age': _age,
        'city': _selectedCity,
        'school': school,
      },
    };

    final error = await AuthService.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      role: _role,
      extraData: extra,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Directionality(textDirection: TextDirection.rtl,
          child: Text(error, style: const TextStyle(fontFamily: 'Cairo'))),
        backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
      return;
    }

    final msg = _role == 'teacher'
        ? 'تم إرسال طلبك! بانتظار موافقة الإدارة ⏳'
        : 'تم إنشاء الحساب بنجاح! 🎉';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70, height: 70,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                  shape: BoxShape.circle,
                ),
                child: Icon(_role == 'teacher' ? Icons.hourglass_top : Icons.check, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              Text(msg, textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w600)),
              if (_role == 'student') ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFF16336B).withOpacity(0.08), borderRadius: BorderRadius.circular(10)),
                  child: Text('راح تشوف مواد فرع $_branch',
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Color(0xFF16336B), fontWeight: FontWeight.w600)),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                if (_role == 'teacher') {
                  AuthService.logout();
                  Navigator.pop(context);
                } else {
                  Navigator.pushNamedAndRemoveUntil(context, '/student/home', (_) => false);
                }
              },
              child: const Text('حسناً', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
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
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 42, height: 42,
                          decoration: BoxDecoration(color: fieldBg, borderRadius: BorderRadius.circular(14)),
                          child: Icon(Icons.arrow_forward, color: textColor, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Align(alignment: Alignment.centerRight,
                      child: Text('إنشاء حساب جديد', style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w800, color: textColor))),
                    const SizedBox(height: 4),
                    Align(alignment: Alignment.centerRight,
                      child: Text('انضم لـ ESS Academy', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: subColor))),
                    const SizedBox(height: 20),

                    // Role
                    _label('نوع الحساب', textColor),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(child: _roleCard('student', 'طالب', Icons.school, isDark)),
                      const SizedBox(width: 12),
                      Expanded(child: _roleCard('teacher', 'مدرس', Icons.cast_for_education, isDark)),
                    ]),
                    const SizedBox(height: 18),

                    AuthTextField(hint: 'الاسم الكامل', controller: _nameController, icon: Icons.person_outline, iconColor: const Color(0xFF06B6D4), validator: Validators.name),
                    const SizedBox(height: 14),
                    AuthTextField(hint: 'البريد الإلكتروني', controller: _emailController, icon: Icons.mail_outline, iconColor: const Color(0xFF6E8FC9), keyboardType: TextInputType.emailAddress, validator: Validators.email),
                    const SizedBox(height: 14),
                    AuthTextField(hint: 'كلمة المرور', controller: _passwordController, icon: Icons.lock_outline, iconColor: const Color(0xFF5B82C9), isPassword: _obscurePassword, onToggle: () => setState(() => _obscurePassword = !_obscurePassword), validator: Validators.password),
                    const SizedBox(height: 14),

                    // Gender
                    _label('الجنس', textColor),
                    const SizedBox(height: 8),
                    Row(children: [
                      _chip(_gender == 'ذكر', 'ذكر', Icons.male, () => setState(() => _gender = 'ذكر'), isDark),
                      const SizedBox(width: 8),
                      _chip(_gender == 'أنثى', 'أنثى', Icons.female, () => setState(() => _gender = 'أنثى'), isDark),
                    ]),
                    const SizedBox(height: 14),

                    // STUDENT-specific
                    if (_role == 'student') ...[
                      // Birth date
                      _label('تاريخ الميلاد', textColor),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: _pickBirthDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                          decoration: BoxDecoration(color: fieldBg, border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(18)),
                          child: Row(children: [
                            const Icon(Icons.cake, color: Color(0xFF2C5AAB), size: 22),
                            const SizedBox(width: 12),
                            Expanded(child: Text(
                              _birthDate == null ? 'اختر تاريخ ميلادك' : '${_birthDate!.year}/${_birthDate!.month}/${_birthDate!.day}',
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: _birthDate == null ? subColor : textColor),
                            )),
                            if (_age != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: const Color(0xFF16336B).withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                                child: Text('$_age سنة', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF16336B))),
                              ),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Branch
                      _label('الفرع', textColor),
                      const SizedBox(height: 8),
                      Row(children: [
                        _chip(_branch == 'علمي', 'علمي', Icons.science, () => setState(() => _branch = 'علمي'), isDark),
                        const SizedBox(width: 8),
                        _chip(_branch == 'أدبي', 'أدبي', Icons.menu_book, () => setState(() => _branch = 'أدبي'), isDark),
                      ]),
                      const SizedBox(height: 14),

                      // Religion
                      _label('الدين (لمادة التربية)', textColor),
                      const SizedBox(height: 8),
                      _dropdown(
                        value: _religion, items: SchoolsData.religions,
                        icon: Icons.mosque, iconColor: const Color(0xFF06B6D4),
                        onChanged: (v) => setState(() => _religion = v!),
                        isDark: isDark, textColor: textColor, fieldBg: fieldBg, borderColor: borderColor,
                      ),
                      const SizedBox(height: 14),

                      // Subjects preview
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16336B).withOpacity(0.06),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF16336B).withOpacity(0.2)),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          Row(children: [
                            const Icon(Icons.auto_stories, color: Color(0xFF16336B), size: 18),
                            const SizedBox(width: 8),
                            Text('موادك (فرع $_branch):', style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF16336B))),
                          ]),
                          const SizedBox(height: 10),
                          Wrap(spacing: 6, runSpacing: 6, children:
                            SchoolsData.getSubjectsForStudent(branch: _branch, religion: _religion).map((s) =>
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(color: const Color(0xFF16336B).withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                                child: Text(s, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF16336B))),
                              )).toList(),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // City
                    _label('المدينة', textColor),
                    const SizedBox(height: 8),
                    _dropdown(value: _selectedCity, items: SchoolsData.cities, icon: Icons.location_city, iconColor: const Color(0xFF06B6D4),
                      onChanged: (v) => setState(() { _selectedCity = v!; _selectedSchool = null; }),
                      isDark: isDark, textColor: textColor, fieldBg: fieldBg, borderColor: borderColor),
                    const SizedBox(height: 14),

                    // School type
                    _label('نوع المدرسة', textColor),
                    const SizedBox(height: 8),
                    Row(children: [
                      _typeChip('الكل', isDark),
                      const SizedBox(width: 8),
                      _typeChip('حكومي', isDark),
                      const SizedBox(width: 8),
                      _typeChip('أهلي', isDark),
                    ]),
                    const SizedBox(height: 14),

                    // School
                    _label('المدرسة', textColor),
                    const SizedBox(height: 8),
                    if (!_addingNewSchool) ...[
                      _schoolDropdown(isDark, textColor, subColor, fieldBg, borderColor),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => setState(() => _addingNewSchool = true),
                        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.add_circle_outline, color: Color(0xFF16336B), size: 18),
                          SizedBox(width: 6),
                          Text('مدرستي مو موجودة؟ أضفها', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF16336B))),
                        ]),
                      ),
                    ] else ...[
                      AuthTextField(hint: 'اكتب اسم مدرستك', controller: _newSchoolController, icon: Icons.add_business, iconColor: const Color(0xFF16336B)),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => setState(() { _addingNewSchool = false; _newSchoolController.clear(); }),
                        child: const Text('← اختيار من القائمة', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF16336B)), textAlign: TextAlign.center),
                      ),
                    ],
                    const SizedBox(height: 14),

                    // TEACHER subject
                    if (_role == 'teacher') ...[
                      _label('المادة اللي تدرسها (اختياري)', textColor),
                      const SizedBox(height: 8),
                      AuthTextField(hint: 'مثال: الرياضيات', controller: _subjectController, icon: Icons.menu_book, iconColor: const Color(0xFF2C5AAB)),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2C5AAB).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF2C5AAB).withOpacity(0.3)),
                        ),
                        child: const Row(children: [
                          Icon(Icons.info_outline, color: Color(0xFF2C5AAB), size: 18),
                          SizedBox(width: 8),
                          Expanded(child: Text('حساب المدرس يحتاج موافقة الإدارة قبل التفعيل',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Color(0xFF2C5AAB), fontWeight: FontWeight.w600))),
                        ]),
                      ),
                      const SizedBox(height: 14),
                    ],

                    const SizedBox(height: 6),

                    // موافقة على سياسة الخصوصية
                    GestureDetector(
                      onTap: () => setState(() => _agreedToTerms = !_agreedToTerms),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 24, height: 24,
                          decoration: BoxDecoration(
                            gradient: _agreedToTerms
                                ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
                            color: _agreedToTerms ? null : Colors.transparent,
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(color: _agreedToTerms ? Colors.transparent : const Color(0xFF6E8FC9), width: 1.5),
                          ),
                          child: _agreedToTerms
                              ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                            Text('أوافق على ', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: subColor)),
                            GestureDetector(
                              onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen())),
                              child: const Text('سياسة الخصوصية',
                                style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800,
                                  color: Color(0xFF6E8FC9), decoration: TextDecoration.underline)),
                            ),
                          ]),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 14),

                    GestureDetector(
                      onTap: (_isLoading || !_agreedToTerms) ? null : _register,
                      child: Opacity(
                        opacity: _agreedToTerms ? 1.0 : 0.5,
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
                                : Text(_role == 'teacher' ? 'إرسال الطلب' : 'إنشاء الحساب',
                                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('عندك حساب؟ ', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: subColor)),
                      GestureDetector(onTap: () => Navigator.pop(context),
                        child: const Text('سجّل دخول', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF6E8FC9)))),
                    ]),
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

  Widget _roleCard(String role, String label, IconData icon, bool isDark) {
    final selected = _role == role;
    return GestureDetector(
      onTap: () => setState(() => _role = role),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: selected ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
          color: selected ? null : (isDark ? Colors.white.withOpacity(0.04) : Colors.white),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? Colors.transparent : (isDark ? Colors.white12 : const Color(0xFFEDE9FE)), width: 1.5),
          boxShadow: selected ? [BoxShadow(color: const Color(0xFF16336B).withOpacity(0.4), blurRadius: 16)] : null,
        ),
        child: Column(children: [
          Icon(icon, color: selected ? Colors.white : const Color(0xFF6E8FC9), size: 28),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700,
            color: selected ? Colors.white : (isDark ? Colors.white : AppColors.textPrimary))),
        ]),
      ),
    );
  }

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
