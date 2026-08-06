import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/schools_data.dart';
import '../../../services/admin_service.dart';

/// إدارة المستخدمين — صلاحيات الأدمن الكاملة (بحث، تعديل، إيقاف، حذف)
class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  String _query = '';
  String _filter = 'الكل'; // الكل | طلاب | مدرسون

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white60 : AppColors.textSecondary;
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final fieldBg = isDark ? Colors.white.withOpacity(0.05) : Colors.white;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: const Text('إدارة المستخدمين', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        body: Column(children: [
          // بحث
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              textAlign: TextAlign.right,
              onChanged: (v) => setState(() => _query = v.trim()),
              style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: textColor),
              decoration: InputDecoration(
                hintText: 'ابحث بالاسم أو الإيميل...',
                hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.grey),
                filled: true, fillColor: fieldBg,
                prefixIcon: const Icon(Icons.search, color: Color(0xFF16336B)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: isDark ? Colors.white12 : const Color(0xFFEDE9FE))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF16336B), width: 1.5)),
              ),
            ),
          ),
          // فلتر
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              _filterChip('الكل', isDark),
              const SizedBox(width: 8),
              _filterChip('طلاب', isDark),
              const SizedBox(width: 8),
              _filterChip('مدرسون', isDark),
            ]),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: AdminService.allUsers(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
                }
                var users = snap.data ?? [];
                // فلتر النوع
                if (_filter == 'طلاب') users = users.where((u) => u['role'] == 'student').toList();
                if (_filter == 'مدرسون') users = users.where((u) => u['role'] == 'teacher').toList();
                // بحث
                if (_query.isNotEmpty) {
                  final q = _query.toLowerCase();
                  users = users.where((u) =>
                    (u['name'] ?? '').toString().toLowerCase().contains(q) ||
                    (u['email'] ?? '').toString().toLowerCase().contains(q)).toList();
                }
                // ترتيب بالاسم
                users.sort((a, b) => (a['name'] ?? '').toString().compareTo((b['name'] ?? '').toString()));

                if (users.isEmpty) {
                  return Center(child: Text('ما كو مستخدمين',
                    style: TextStyle(fontFamily: 'Cairo', color: subColor)));
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: users.length,
                  itemBuilder: (_, i) => _userCard(users[i], cardBg, textColor, subColor, isDark),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }

  Widget _filterChip(String label, bool isDark) {
    final selected = _filter == label;
    return GestureDetector(
      onTap: () => setState(() => _filter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          gradient: selected ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
          color: selected ? null : (isDark ? Colors.white10 : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? Colors.transparent : const Color(0xFFEDE9FE)),
        ),
        child: Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700,
          color: selected ? Colors.white : (isDark ? Colors.white70 : AppColors.textSecondary))),
      ),
    );
  }

  Widget _userCard(Map<String, dynamic> u, Color cardBg, Color textColor, Color subColor, bool isDark) {
    final name = (u['name'] ?? 'بدون اسم').toString();
    final email = (u['email'] ?? '').toString();
    final role = (u['role'] ?? 'student').toString();
    final isTeacher = role == 'teacher';
    final suspended = u['suspended'] == true;
    final approved = u['approved'] != false;
    final roleLabel = isTeacher ? 'مدرّس' : 'طالب';
    final extra = isTeacher
        ? (approved ? '' : ' • بانتظار الموافقة')
        : ' • ${(u['city'] ?? '').toString()}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 8)]),
      child: Row(children: [
        CircleAvatar(radius: 24,
          backgroundColor: (isTeacher ? const Color(0xFF2E7D32) : const Color(0xFF16336B)).withOpacity(0.15),
          backgroundImage: (u['avatar'] ?? '').toString().isNotEmpty ? NetworkImage(u['avatar']) : null,
          child: (u['avatar'] ?? '').toString().isEmpty
              ? Text(name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800,
                    color: isTeacher ? const Color(0xFF2E7D32) : const Color(0xFF16336B)))
              : null),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: textColor))),
            const SizedBox(width: 6),
            if (suspended) _tag('موقوف', AppColors.error),
          ]),
          const SizedBox(height: 2),
          Text('$roleLabel$extra', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: subColor)),
          if (email.isNotEmpty) Text(email, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: subColor)),
        ])),
        IconButton(
          icon: Icon(Icons.more_vert, color: subColor),
          onPressed: () => _showActions(u, name, isTeacher, suspended, approved),
        ),
      ]),
    );
  }

  Widget _tag(String t, Color c) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: c.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
    child: Text(t, style: TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w700, color: c)),
  );

  void _showActions(Map<String, dynamic> u, String name, bool isTeacher, bool suspended, bool approved) {
    showModalBottomSheet(context: context, backgroundColor: Colors.transparent, builder: (_) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final bg = isDark ? AppColors.darkSurface : Colors.white;
      final textColor = isDark ? Colors.white : AppColors.textPrimary;
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          decoration: BoxDecoration(color: bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Text(name, style: TextStyle(fontFamily: 'Cairo', fontSize: 17, fontWeight: FontWeight.w800, color: textColor)),
            const SizedBox(height: 16),
            _action(Icons.edit_outlined, 'تعديل المعلومات', const Color(0xFF16336B), () { Navigator.pop(context); _editDialog(u); }),
            if (isTeacher && !approved)
              _action(Icons.verified_outlined, 'موافقة كمدرّس', const Color(0xFF2E7D32), () async {
                Navigator.pop(context); await AdminService.setApproved(u['id'], true); _snack('تمت الموافقة ✅');
              }),
            _action(suspended ? Icons.play_circle_outline : Icons.block,
              suspended ? 'تفعيل الحساب' : 'إيقاف الحساب',
              suspended ? const Color(0xFF2E7D32) : AppColors.warning, () async {
                Navigator.pop(context); await AdminService.setSuspended(u['id'], !suspended);
                _snack(suspended ? 'تم تفعيل الحساب ✅' : 'تم إيقاف الحساب ⛔');
              }),
            _action(Icons.delete_outline, 'حذف الحساب نهائياً', AppColors.error, () { Navigator.pop(context); _confirmDelete(u, name); }),
            const SizedBox(height: 8),
          ]),
        ),
      );
    });
  }

  Widget _action(IconData icon, String label, Color color, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Row(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 20)),
        const SizedBox(width: 14),
        Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w600, color: color)),
      ]),
    ),
  );

  void _confirmDelete(Map<String, dynamic> u, String name) {
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('حذف الحساب', style: TextStyle(fontFamily: 'Cairo', fontSize: 17, fontWeight: FontWeight.w800)),
        content: Text('متأكد تريد حذف حساب "$name" نهائياً؟ ما راح يقدر يدخل التطبيق بعدها.',
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, height: 1.6)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
          TextButton(onPressed: () async {
            Navigator.pop(context);
            await AdminService.deleteUser(u['id']);
            _snack('تم حذف الحساب 🗑️');
          }, child: const Text('حذف', style: TextStyle(fontFamily: 'Cairo', color: AppColors.error, fontWeight: FontWeight.w800))),
        ],
      ),
    ));
  }

  void _editDialog(Map<String, dynamic> u) {
    final nameCtrl = TextEditingController(text: (u['name'] ?? '').toString());
    final isStudent = (u['role'] ?? 'student') == 'student';
    final schoolCtrl = TextEditingController(text: (u['school'] ?? '').toString());
    String city = SchoolsData.cities.contains(u['city']) ? u['city'] : SchoolsData.cities.first;
    String branch = SchoolsData.branches.contains(u['branch']) ? u['branch'] : SchoolsData.branches.first;

    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (context, setD) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('تعديل المعلومات', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800)),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            _editField(nameCtrl, 'الاسم', isDark),
            if (isStudent) ...[
              const SizedBox(height: 12),
              _editDropdown('المدينة', city, SchoolsData.cities, (v) => setD(() => city = v!), isDark),
              const SizedBox(height: 12),
              _editDropdown('الفرع', branch, SchoolsData.branches, (v) => setD(() => branch = v!), isDark),
              const SizedBox(height: 12),
              _editField(schoolCtrl, 'المدرسة', isDark),
            ],
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey))),
            TextButton(onPressed: () async {
              final data = <String, dynamic>{'name': nameCtrl.text.trim()};
              if (isStudent) {
                data['city'] = city;
                data['branch'] = branch;
                data['school'] = schoolCtrl.text.trim();
              }
              Navigator.pop(context);
              await AdminService.updateUser(u['id'], data);
              _snack('تم حفظ التعديلات ✅');
            }, child: const Text('حفظ', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w800))),
          ],
        ),
      );
    }));
  }

  Widget _editField(TextEditingController c, String hint, bool isDark) => TextField(
    controller: c, textAlign: TextAlign.right,
    style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: isDark ? Colors.white : Colors.black87),
    decoration: InputDecoration(
      labelText: hint, labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEDE9FE))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF16336B))),
    ),
  );

  Widget _editDropdown(String label, String value, List<String> items, void Function(String?) onChanged, bool isDark) => InputDecorator(
    decoration: InputDecoration(
      labelText: label, labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEDE9FE))),
    ),
    child: DropdownButtonHideUnderline(child: DropdownButton<String>(
      value: value, isExpanded: true, alignment: Alignment.centerRight,
      dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
      style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: isDark ? Colors.white : Colors.black87),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, textAlign: TextAlign.right))).toList(),
      onChanged: onChanged)),
  );

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Directionality(textDirection: TextDirection.rtl, child: Text(msg, style: const TextStyle(fontFamily: 'Cairo'))),
      backgroundColor: const Color(0xFF16336B), behavior: SnackBarBehavior.floating));
  }
}
