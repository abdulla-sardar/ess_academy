import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/firestore_service.dart';
import '../../../services/gamification_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // فلتر الطلاب: شامل / مدينتي / مدرستي
  String _studentScope = 'شامل';
  // فلتر الفرع: الكل / علمي / أدبي
  String _branchFilter = 'الكل';

  // فلتر المادة
  String _selectedSubject = 'الرياضيات';
  final List<String> _subjects = ['الرياضيات', 'الفيزياء', 'الكيمياء', 'الأحياء', 'اللغة العربية', 'اللغة الإنجليزية'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadStudents();
    _loadSubject();
    _loadAgg();
  }

  // الطلاب الحقيقيون من Firestore
  List<Map<String, dynamic>> _realStudents = [];
  bool _loadingStudents = true;
  String? _myCity;
  String? _mySchool;
  String? _myId;

  Future<void> _loadStudents() async {
    setState(() => _loadingStudents = true);
    try {
      final me = await FirestoreService.getCurrentUserData();
      _myCity = me?['city'];
      _mySchool = me?['school'];
      _myId = me?['id'];
      final scope = _studentScope == 'مدينتي' ? 'city' : (_studentScope == 'مدرستي' ? 'school' : 'all');
      final branch = _branchFilter == 'الكل' ? null : _branchFilter;
      final list = await FirestoreService.leaderboard(scope: scope, city: _myCity, school: _mySchool, branch: branch);
      if (!mounted) return;
      setState(() {
        _realStudents = list.map((u) => {
          'name': u['name'] ?? 'طالب',
          'points': ((u['points'] ?? 0) as num).round(),
          'school': u['school'] ?? '',
          'city': u['city'] ?? '',
          'avatar': u['avatar'] ?? '',
          'isMe': u['id'] == _myId,
        }).toList();
        _loadingStudents = false;
      });
      // حدّث أفضل مرتبة عامة (للأوسمة الاجتماعية) — فقط بالترتيب الشامل لكل الفروع
      if (_studentScope == 'شامل' && _branchFilter == 'الكل') {
        final idx = list.indexWhere((u) => u['id'] == _myId);
        if (idx >= 0) GamificationService.updateBestRank(idx + 1);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingStudents = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('خطأ بالمراتب: $e', style: const TextStyle(fontFamily: 'Cairo', fontSize: 11)),
        backgroundColor: AppColors.error, duration: const Duration(seconds: 6)));
    }
  }

  // المادة
  List<Map<String, dynamic>> _realSubjectLeaders = [];
  bool _loadingSubject = false;
  Future<void> _loadSubject() async {
    setState(() => _loadingSubject = true);
    final list = await FirestoreService.leaderboardBySubject(_selectedSubject);
    if (!mounted) return;
    setState(() {
      _realSubjectLeaders = list.map((u) => {
        'name': u['name'] ?? 'طالب',
        'points': ((u['subjectScore'] ?? 0) as num).round(),
        'school': u['school'] ?? '', 'city': u['city'] ?? '',
        'isMe': u['id'] == _myId,
      }).toList();
      _loadingSubject = false;
    });
  }

  // المدارس والمدن
  List<Map<String, dynamic>> _realSchools = [];
  List<Map<String, dynamic>> _realCities = [];
  bool _loadingAgg = false;
  Future<void> _loadAgg() async {
    setState(() => _loadingAgg = true);
    final schools = await FirestoreService.leaderboardSchools();
    final cities = await FirestoreService.leaderboardCities();
    if (!mounted) return;
    setState(() {
      _realSchools = schools.map((s) => {
        'name': s['name'], 'points': (s['points'] as num).round(),
        'city': s['city'] ?? '', 'students': s['students'] ?? 0,
      }).toList();
      _realCities = cities.map((c) => {
        'name': c['name'], 'points': (c['points'] as num).round(),
        'schools': c['schools'] ?? 0,
      }).toList();
      _loadingAgg = false;
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _currentStudents => _realStudents;

  List<Map<String, dynamic>> get _currentSubjectLeaders => _realSubjectLeaders;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.background;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.only(top: 50),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight, end: Alignment.bottomLeft,
                colors: [Color(0xFF16336B), Color(0xFF2C5AAB), Color(0xFF8B5CF6)],
              ),
            ),
            child: Column(
              children: [
                const Text('لوحة المراتب', style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 4),
                Text('ESS Academy - إقليم كوردستان', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withValues(alpha: 0.8))),
                const SizedBox(height: 12),
                TabBar(
                  controller: _tabController,
                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white.withValues(alpha: 0.6),
                  labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700),
                  unselectedLabelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14),
                  isScrollable: true,
                  tabAlignment: TabAlignment.center,
                  tabs: const [Tab(text: 'الطلاب'), Tab(text: 'المادة'), Tab(text: 'المدارس'), Tab(text: 'المدن')],
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              color: bg,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildStudentsTab(isDark),
                  _buildSubjectTab(isDark),
                  _loadingAgg
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)))
                    : (_realSchools.isEmpty
                      ? Center(child: Text('ما في بيانات بعد', style: TextStyle(fontFamily: 'Cairo', color: (isDark ? Colors.white : AppColors.textPrimary).withValues(alpha: 0.5))))
                      : _buildRankList(_realSchools, isDark, isSchool: true)),
                  _loadingAgg
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)))
                    : (_realCities.isEmpty
                      ? Center(child: Text('ما في بيانات بعد', style: TextStyle(fontFamily: 'Cairo', color: (isDark ? Colors.white : AppColors.textPrimary).withValues(alpha: 0.5))))
                      : _buildRankList(_realCities, isDark, isCity: true)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // تاب الطلاب مع فلتر
  Widget _buildStudentsTab(bool isDark) {
    return Column(
      children: [
        // فلتر الفرع
        Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Row(children: [
            _branchChip('الكل', Icons.groups, isDark),
            const SizedBox(width: 8),
            _branchChip('علمي', Icons.science, isDark),
            const SizedBox(width: 8),
            _branchChip('أدبي', Icons.menu_book, isDark),
          ]),
        ),
        // فلتر النطاق
        Container(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            _scopeChip('شامل', Icons.public, isDark),
            const SizedBox(width: 8),
            _scopeChip('مدينتي', Icons.location_city, isDark),
            const SizedBox(width: 8),
            _scopeChip('مدرستي', Icons.account_balance, isDark),
          ]),
        ),
        Expanded(child: _loadingStudents
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)))
          : _currentStudents.isEmpty
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.leaderboard_outlined, size: 60, color: (isDark ? Colors.white : AppColors.textPrimary).withValues(alpha: 0.3)),
                const SizedBox(height: 12),
                Text('ما في طلاب بعد', style: TextStyle(fontFamily: 'Cairo', fontSize: 15,
                  color: (isDark ? Colors.white : AppColors.textPrimary).withValues(alpha: 0.5))),
              ]))
            : _buildRankList(_currentStudents, isDark, isStudent: true)),
      ],
    );
  }

  // تاب المادة مع قائمة منسدلة
  Widget _buildSubjectTab(bool isDark) {
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? Colors.white12 : AppColors.divider;
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
          child: Row(children: [
            const Icon(Icons.menu_book, color: Color(0xFF2C5AAB), size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedSubject, isExpanded: true, alignment: Alignment.centerRight,
                  dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
                  icon: Icon(Icons.keyboard_arrow_down, color: textColor.withValues(alpha: 0.5)),
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w600, color: textColor),
                  items: _subjects.map((s) => DropdownMenuItem(value: s, child: Text(s, textAlign: TextAlign.right))).toList(),
                  onChanged: (v) { setState(() => _selectedSubject = v!); _loadSubject(); },
                ),
              ),
            ),
          ]),
        ),
        Expanded(child: _loadingSubject
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)))
          : _currentSubjectLeaders.isEmpty
            ? Center(child: Text('ما في نتائج بهذه المادة بعد', style: TextStyle(fontFamily: 'Cairo', fontSize: 14,
                color: (isDark ? Colors.white : AppColors.textPrimary).withValues(alpha: 0.5))))
            : _buildRankList(_currentSubjectLeaders, isDark, isStudent: true)),
      ],
    );
  }

  Widget _branchChip(String branch, IconData icon, bool isDark) {
    final selected = _branchFilter == branch;
    return Expanded(
      child: GestureDetector(
        onTap: () { setState(() => _branchFilter = branch); _loadStudents(); },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: selected ? const LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF16336B)]) : null,
            color: selected ? null : (isDark ? AppColors.darkSurface : Colors.white),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? Colors.transparent : (isDark ? Colors.white12 : AppColors.divider)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 16, color: selected ? Colors.white : const Color(0xFF06B6D4)),
            const SizedBox(width: 4),
            Text(branch, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700,
              color: selected ? Colors.white : (isDark ? Colors.white70 : AppColors.textSecondary))),
          ]),
        ),
      ),
    );
  }

  Widget _scopeChip(String scope, IconData icon, bool isDark) {
    final selected = _studentScope == scope;
    return Expanded(
      child: GestureDetector(
        onTap: () { setState(() => _studentScope = scope); _loadStudents(); },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: selected ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
            color: selected ? null : (isDark ? AppColors.darkSurface : Colors.white),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? Colors.transparent : (isDark ? Colors.white12 : AppColors.divider)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 16, color: selected ? Colors.white : const Color(0xFF6E8FC9)),
            const SizedBox(width: 4),
            Text(scope, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700,
              color: selected ? Colors.white : (isDark ? Colors.white70 : AppColors.textSecondary))),
          ]),
        ),
      ),
    );
  }

  Widget _buildRankList(List<Map<String, dynamic>> data, bool isDark, {bool isStudent = false, bool isSchool = false, bool isCity = false}) {
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white54 : AppColors.textSecondary;
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;

    // كم عنصر بالمنصة (0 إذا أقل من 3، وإلا 3)
    final podiumCount = data.length >= 3 ? 3 : 0;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // منصة Top 3 (تظهر فقط إذا أكو 3 أو أكثر)
        if (podiumCount == 3) _buildPodium(data, isDark, isStudent: isStudent, isSchool: isSchool, isCity: isCity),
        if (podiumCount == 3) const SizedBox(height: 16),
        // باقي القائمة (إذا أكو منصة، نبدأ من 4؛ وإلا نعرض الكل)
        ...data.asMap().entries.where((e) => e.key >= podiumCount).map((entry) {
          final i = entry.key;
          final item = entry.value;
          final isMe = item['isMe'] == true;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: isMe ? const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]) : null,
              color: isMe ? null : cardBg,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)],
            ),
            child: Row(children: [
              SizedBox(width: 28, child: Text('${i + 1}', textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700,
                  color: isMe ? Colors.white : subColor))),
              const SizedBox(width: 8),
              Container(width: 44, height: 44,
                decoration: BoxDecoration(
                  color: isMe ? Colors.white.withValues(alpha: 0.2) : const Color(0xFF16336B).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12)),
                clipBehavior: Clip.antiAlias,
                child: (isStudent && (item['avatar'] ?? '').toString().isNotEmpty)
                  ? Image.network(item['avatar'].toString(), width: 44, height: 44, fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Icon(Icons.person, color: isMe ? Colors.white : const Color(0xFF16336B), size: 22))
                  : Icon(isStudent ? Icons.person : isSchool ? Icons.account_balance : Icons.location_city,
                      color: isMe ? Colors.white : const Color(0xFF16336B), size: 22)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item['name'].toString() + (isMe ? ' (أنت)' : ''),
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700,
                    color: isMe ? Colors.white : textColor)),
                const SizedBox(height: 2),
                Text(
                  isStudent ? '${item['school']} • ${item['city']}'
                  : isSchool ? '${item['city']} • ${item['students']} طالب'
                  : '${item['schools']} مدرسة',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 11,
                    color: isMe ? Colors.white70 : subColor)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isMe ? Colors.white.withValues(alpha: 0.2) : const Color(0xFF16336B).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10)),
                child: Text('${item['points']}',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700,
                    color: isMe ? Colors.white : const Color(0xFF16336B))),
              ),
            ]),
          );
        }),
      ],
    );
  }

  Widget _buildPodium(List<Map<String, dynamic>> data, bool isDark, {bool isStudent = false, bool isSchool = false, bool isCity = false}) {
    final icon = isStudent ? Icons.person : isSchool ? Icons.account_balance : Icons.location_city;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _podiumItem(data[1], 2, 90, const Color(0xFFB0BEC5), icon, isDark),
        const SizedBox(width: 10),
        _podiumItem(data[0], 1, 110, const Color(0xFFFFD700), icon, isDark, crown: true),
        const SizedBox(width: 10),
        _podiumItem(data[2], 3, 80, const Color(0xFFCD7F32), icon, isDark),
      ],
    );
  }

  Widget _podiumItem(Map<String, dynamic> item, int rank, double size, Color color, IconData icon, bool isDark, {bool crown = false}) {
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white54 : AppColors.textSecondary;
    return Column(
      children: [
        if (crown) const Text('👑', style: TextStyle(fontSize: 24)),
        if (crown) const SizedBox(height: 4),
        Container(
          width: size, height: size,
          decoration: BoxDecoration(
            color: color, shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: crown ? 24 : 12)],
          ),
          clipBehavior: Clip.antiAlias,
          child: (item['avatar'] ?? '').toString().isNotEmpty
            ? Image.network(item['avatar'].toString(), width: size, height: size, fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Icon(icon, color: Colors.white, size: size * 0.35))
            : Icon(icon, color: Colors.white, size: size * 0.35),
        ),
        const SizedBox(height: 6),
        Container(
          width: 28, height: 28,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Center(child: Text('$rank', style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white))),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: size + 10,
          child: Text(item['name'].toString(), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: textColor)),
        ),
        Text('${item['points']} نقطة', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: subColor)),
      ],
    );
  }
}
