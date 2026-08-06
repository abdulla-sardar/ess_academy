import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_design.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/schools_data.dart';
import '../../../core/constants/subject_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../services/storage_service.dart';
import '../../../services/firestore_service.dart';
import '../../../services/gamification_service.dart';
import '../../shared/notifications_screen.dart';
import '../widgets/exam_countdown.dart';
import 'subjects_screen.dart';
import 'subject_detail_screen.dart';
import 'internal_class_screen.dart';
import 'profile_screen.dart';
import 'leaderboard_screen.dart';
import 'search_screen.dart';
import 'lecture_player_screen.dart';
import 'achievements_screen.dart';
import 'pomodoro_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  int _currentIndex = 2; // يبدأ بالرئيسية (بالنص)
  final PageController _pageController = PageController(initialPage: 2);
  bool _handingOff = false;

  // الترتيب: حسابي | المراتب | الرئيسية | المواد | الصف الداخلي
  final List<Widget> _screens = [
    const ProfileScreen(),
    const LeaderboardScreen(),
    const _HomeTab(),
    const SubjectsScreen(),
    const InternalClassScreen(),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNavTap(int i) {
    setState(() => _currentIndex = i);
    _pageController.animateToPage(i, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
  }

  /// تنقّل عام (يُستدعى من الأبناء مثل زر "عرض الكل")
  void goToTab(int i) => _onNavTap(i);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      extendBody: true,
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: NotificationListener<OverscrollNotification>(
          onNotification: (notif) {
            // لما تابات داخلية توصل حافتها وتسحب أكثر، ننقّل الصفحة الخارجية
            if (notif.dragDetails != null && notif.overscroll.abs() > 0 && !_handingOff) {
              final delta = notif.overscroll;
              int target = _currentIndex;
              // في RTL: overscroll موجب = نهاية التابات (يسار) → صفحة بعدها
              if (delta > 0 && _currentIndex < _screens.length - 1) {
                target = _currentIndex + 1;
              } else if (delta < 0 && _currentIndex > 0) {
                target = _currentIndex - 1;
              }
              if (target != _currentIndex) {
                _handingOff = true;
                _pageController.animateToPage(target,
                  duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic).then((_) {
                  _handingOff = false;
                });
              }
            }
            return false;
          },
          child: PageView(
            controller: _pageController,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            children: _screens,
          ),
        ),
      ),
      bottomNavigationBar: _GlassNavBar(
        currentIndex: _currentIndex,
        pageController: _pageController,
        isDark: isDark,
        onTap: _onNavTap,
      ),
    );
  }
}

class _GlassNavBar extends StatelessWidget {
  final int currentIndex;
  final PageController pageController;
  final bool isDark;
  final ValueChanged<int> onTap;
  const _GlassNavBar({required this.currentIndex, required this.pageController, required this.isDark, required this.onTap});

  // نفس ترتيب الصفحات: حسابي | المراتب | الرئيسية | المواد | الاختبارات
  static const _items = [
    {'icon': Icons.person_outline, 'active': Icons.person, 'label': 'حسابي'},
    {'icon': Icons.leaderboard_outlined, 'active': Icons.leaderboard, 'label': 'المراتب'},
    {'icon': Icons.home_outlined, 'active': Icons.home, 'label': 'الرئيسية'},
    {'icon': Icons.book_outlined, 'active': Icons.book, 'label': 'المواد'},
    {'icon': Icons.lock_outline, 'active': Icons.lock, 'label': 'الصف الداخلي'},
  ];

  @override
  Widget build(BuildContext context) {
    const count = 5;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 74,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.07) : Colors.white.withValues(alpha: 0.62),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: isDark ? Colors.white.withValues(alpha: 0.10) : AppColors.accent.withValues(alpha: 0.20),
                width: 1.2),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.10), blurRadius: 24, offset: const Offset(0, 8))],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final slotWidth = constraints.maxWidth / count;
                const pillW = 58.0;
                const pillH = 56.0;
                return AnimatedBuilder(
                  animation: pageController,
                  builder: (context, _) {
                    double page = currentIndex.toDouble();
                    if (pageController.hasClients && pageController.position.haveDimensions) {
                      page = pageController.page ?? currentIndex.toDouble();
                    }
                    // RTL: الفهرس 0 على أقصى اليمين. مركز الخانة من اليمين = (page+0.5)*slot
                    final centerFromRight = (page + 0.5) * slotWidth;
                    final pillLeft = constraints.maxWidth - centerFromRight - pillW / 2;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // الحبة المنزلقة — كحلي ملكي بحافة ذهبية
                        Positioned(
                          top: (74 - pillH) / 2,
                          left: pillLeft,
                          width: pillW,
                          height: pillH,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft, end: Alignment.bottomRight,
                                colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.accent.withValues(alpha: 0.55), width: 1),
                              boxShadow: [BoxShadow(color: const Color(0xFF16336B).withValues(alpha: 0.45), blurRadius: 16, offset: const Offset(0, 4))],
                            ),
                          ),
                        ),
                        // الأيقونات + الأسماء (الاسم تحت الأيقونة)
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Row(
                            children: List.generate(count, (i) {
                              final distance = (page - i).abs().clamp(0.0, 1.0);
                              final t = 1 - distance; // 1 = مفعّل
                              final item = _items[i];
                              final iconColor = Color.lerp(
                                isDark ? Colors.white60 : AppColors.textHint,
                                AppColors.accentLight, t);
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => onTap(i),
                                  behavior: HitTestBehavior.opaque,
                                  child: SizedBox(
                                    height: 74,
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(t > 0.5 ? item['active'] as IconData : item['icon'] as IconData,
                                          color: iconColor, size: 23),
                                        // الاسم يظهر تدريجياً تحت الأيقونة
                                        ClipRect(
                                          child: Align(
                                            alignment: Alignment.topCenter,
                                            heightFactor: t,
                                            child: Padding(
                                              padding: const EdgeInsets.only(top: 3),
                                              child: Text(item['label'] as String,
                                                maxLines: 1, overflow: TextOverflow.visible, softWrap: false,
                                                style: TextStyle(fontFamily: 'Cairo', fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.accentLight.withValues(alpha: t))),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  const _HomeTab();

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Future<Map<String, dynamic>> _homeFuture;
  late Future<GamiState> _gamiFuture;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
    _dismissedAnn = StorageService.getString('dismissedAnnouncement');
    _homeFuture = FirestoreService.homeData();
    _gamiFuture = GamificationService.load();
    _loadSubjects();
  }

  List<Map<String, dynamic>> _subjects = [];
  String _branch = 'علمي';
  String _dismissedAnn = ''; // معرّف آخر إعلان أُغلق

  static const Map<String, Map<String, dynamic>> _subjectStyle = {
    'الرياضيات': {'icon': Icons.calculate, 'color': Color(0xFF16336B)},
    'الفيزياء': {'icon': Icons.science, 'color': Color(0xFF5B3A8C)},
    'الكيمياء': {'icon': Icons.biotech, 'color': Color(0xFF1B6E5F)},
    'الأحياء': {'icon': Icons.eco, 'color': Color(0xFF2E7D32)},
    'التاريخ': {'icon': Icons.history_edu, 'color': Color(0xFF6D4C41)},
    'الجغرافية': {'icon': Icons.public, 'color': Color(0xFF00838F)},
    'الاقتصاد': {'icon': Icons.trending_up, 'color': Color(0xFF455A64)},
    'علم الاجتماع': {'icon': Icons.groups, 'color': Color(0xFF5D4037)},
    'اللغة العربية': {'icon': Icons.translate, 'color': Color(0xFFB23A3A)},
    'اللغة الإنجليزية': {'icon': Icons.language, 'color': Color(0xFF2C5AAB)},
    'اللغة الكردية': {'icon': Icons.menu_book, 'color': Color(0xFFC9621A)},
    'التربية الإسلامية': {'icon': Icons.mosque, 'color': Color(0xFF1B6E5F)},
    'التربية المسيحية': {'icon': Icons.church, 'color': Color(0xFF3F3A8C)},
    'التربية الوطنية': {'icon': Icons.flag, 'color': Color(0xFF16336B)},
  };

  Future<void> _loadSubjects() async {
    final data = await FirestoreService.getCurrentUserData();
    final branch = (data?['branch'] ?? 'علمي').toString();
    final religion = (data?['religion'] ?? 'مسلم').toString();
    final names = SchoolsData.getSubjectsForStudent(branch: branch, religion: religion);
    final subs = names.map((name) {
      final style = _subjectStyle[name] ?? {'icon': Icons.book, 'color': AppColors.primary};
      return {'title': name, 'icon': style['icon'], 'color': style['color']};
    }).toList();
    if (mounted) setState(() { _subjects = subs; _branch = branch; });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = StorageService.userName;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: SafeArea(
        bottom: false,
        child: FadeTransition(
          opacity: _fadeAnim,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              // ===== الترويسة الأنيقة (Large Title) =====
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                  child: _Header(name: name),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                  child: FutureBuilder<Map<String, dynamic>>(
                    future: _homeFuture,
                    builder: (context, snap) {
                      final data = snap.data;
                      final points = (data?['points'] ?? 0).toString();
                      final quizCount = (data?['quizCount'] ?? 0).toString();
                      final subjectsCount = (data?['subjectsCount'] ?? 0).toString();
                      final announcement = data?['announcement'] as Map<String, dynamic>?;
                      final top3 = (data?['top3'] as List?)?.cast<Map<String, dynamic>>() ?? [];
                      final lastLecture = data?['lastLecture'] as Map<String, dynamic>?;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 14),
                          // شريط البحث
                          _SearchBar(),
                          const SizedBox(height: 16),

                          // كارت التحفيز البطل
                          _GamiStrip(future: _gamiFuture),
                          const SizedBox(height: 18),

                          // الإحصائيات
                          Row(children: [
                            _StatCard(title: 'المواد', value: subjectsCount, icon: Icons.menu_book_rounded, color: AppColors.primary, delay: 0),
                            const SizedBox(width: 11),
                            _StatCard(title: 'الاختبارات', value: quizCount, icon: Icons.task_alt_rounded, color: AppColors.success, delay: 90),
                            const SizedBox(width: 11),
                            _StatCard(title: 'نقاطي', value: points, icon: Icons.star_rounded, color: AppColors.accentDark, delay: 180),
                          ]),
                          const SizedBox(height: 18),

                          // أكمل من وين وقفت
                          if (lastLecture != null) ...[
                            _ContinueLectureCard(data: lastLecture),
                            const SizedBox(height: 18),
                          ],

                          // إعلان (يختفي بعد قراءته/إغلاقه)
                          if (announcement != null && (announcement['id'] ?? '').toString() != _dismissedAnn) ...[
                            _AnnouncementBanner(
                              title: (announcement['title'] ?? 'إعلان').toString(),
                              body: (announcement['body'] ?? '').toString(),
                              onDismiss: () {
                                final id = (announcement['id'] ?? '').toString();
                                StorageService.setString('dismissedAnnouncement', id);
                                setState(() => _dismissedAnn = id);
                              },
                            ),
                            const SizedBox(height: 18),
                          ],

                          // عداد الامتحان الوزاري
                          const ExamCountdownCard(),
                          const SizedBox(height: 18),

                          // مؤقّت التركيز (بومودورو)
                          const _PomodoroCard(),
                          const SizedBox(height: 18),

                          // قروب التليجرام الرسمي
                          const _TelegramCard(),
                          const SizedBox(height: 22),

                          // المواد الدراسية
                          _SectionHeader(
                            title: 'المواد الدراسية',
                            actionLabel: 'عرض الكل',
                            onAction: () {
                              final st = context.findAncestorStateOfType<_StudentHomeScreenState>();
                              st?.goToTab(3);
                            },
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 132,
                            child: _subjects.isEmpty
                              ? const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)))
                              : ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: _subjects.length,
                                  itemBuilder: (context, i) {
                                    final s = _subjects[i];
                                    return _SubjectChip(
                                      title: s['title'].toString(),
                                      icon: s['icon'] as IconData,
                                      color: s['color'] as Color,
                                      onTap: () => Navigator.push(context, MaterialPageRoute(
                                        builder: (_) => SubjectDetailScreen(
                                          title: s['title'].toString(),
                                          color: s['color'] as Color,
                                          icon: s['icon'] as IconData,
                                          branch: _branch))),
                                    );
                                  },
                                ),
                          ),
                          const SizedBox(height: 22),

                          // المراتب العليا
                          const _SectionHeader(title: 'المراتب العليا'),
                          const SizedBox(height: 12),
                          _LeaderboardPreview(top3: top3),
                          const SizedBox(height: 120),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ترويسة أنيقة: تحية + اسم كبير + جرس الإشعارات + أفاتار.
class _Header extends StatelessWidget {
  final String name;
  const _Header({required this.name});

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'صباح الخير ☀️';
    if (h < 18) return 'مساء الخير 🌤️';
    return 'مساء الخير 🌙';
  }

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greeting, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textHint)),
              const SizedBox(height: 2),
              Text(name.isEmpty ? 'طالب ESS' : name,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: 'Cairo', fontSize: 25, fontWeight: FontWeight.w800, color: onSurface, letterSpacing: -0.5)),
            ],
          ),
        ),
        // جرس الإشعارات
        StreamBuilder<int>(
          stream: FirestoreService.unreadCount(),
          builder: (context, snap) {
            final count = snap.data ?? 0;
            return PressableScale(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
              child: Container(
                width: 44, height: 44,
                margin: const EdgeInsets.only(left: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: AppDesign.softShadow(dark: isDark),
                ),
                child: Stack(alignment: Alignment.center, children: [
                  const Icon(Icons.notifications_none_rounded, color: AppColors.primary, size: 23),
                  if (count > 0)
                    Positioned(
                      top: 9, right: 9,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        decoration: BoxDecoration(color: AppColors.error, shape: BoxShape.circle, border: Border.all(color: Theme.of(context).cardColor, width: 1.5)),
                        child: Text(count > 9 ? '9+' : '$count', textAlign: TextAlign.center,
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 8, fontWeight: FontWeight.w800, color: Colors.white)),
                      ),
                    ),
                ]),
              ),
            );
          },
        ),
        // الأفاتار
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: StorageService.userAvatar.isEmpty ? AppDesign.royal : null,
            image: StorageService.userAvatar.isNotEmpty
              ? DecorationImage(image: NetworkImage(StorageService.userAvatar), fit: BoxFit.cover) : null,
            border: Border.all(color: AppColors.accent.withValues(alpha: 0.7), width: 1.5),
            boxShadow: AppDesign.glowShadow(AppColors.primary, opacity: 0.28),
          ),
          child: StorageService.userAvatar.isEmpty
            ? Center(child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'E',
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.accentLight)))
            : null,
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PressableScale(
      scale: 0.98,
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.18)),
          boxShadow: AppDesign.softShadow(dark: Theme.of(context).brightness == Brightness.dark),
        ),
        child: const Row(children: [
          Icon(Icons.search_rounded, color: AppColors.textHint, size: 21),
          SizedBox(width: 9),
          Text('ابحث عن مادة أو محاضرة…', style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textHint)),
        ]),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  const _SectionHeader({required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(children: [
          Container(width: 4, height: 18, decoration: BoxDecoration(gradient: AppDesign.gold, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 8),
          Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
        ]),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            child: Text(actionLabel!, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
          ),
      ],
    );
  }
}

/// كارت يحوّل مباشرة لكروب التليجرام الرسمي.
class _TelegramCard extends StatelessWidget {
  const _TelegramCard();

  // رابط كروب ESS الرسمي على تليجرام
  static const String _url = 'https://t.me/ElegantSenior';

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.parse(_url);
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      if (await launchUrl(uri, mode: LaunchMode.platformDefault)) return;
    } catch (_) {}
    messenger.showSnackBar(const SnackBar(
      content: Text('تعذّر فتح الرابط', style: TextStyle(fontFamily: 'Cairo'))));
  }

  @override
  Widget build(BuildContext context) {
    const tg = Color(0xFF229ED9);
    return PressableScale(
      onTap: () => _open(context),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topRight, end: Alignment.bottomLeft,
            colors: [Color(0xFF2AABEE), Color(0xFF229ED9)]),
          borderRadius: BorderRadius.circular(AppDesign.rLg),
          boxShadow: AppDesign.glowShadow(tg, opacity: 0.34),
        ),
        child: Row(children: [
          Container(width: 50, height: 50,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.telegram, color: Colors.white, size: 30)),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('قروبنا الرسمي على تليجرام', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 14.5, fontWeight: FontWeight.w800, color: Colors.white)),
            SizedBox(height: 2),
            Text('انضم إلنا — آخر الأخبار والتحديثات', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: Colors.white70)),
          ])),
          const SizedBox(width: 8),
          Container(width: 38, height: 38,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 24)),
        ]),
      ),
    );
  }
}

class _PomodoroCard extends StatelessWidget {
  const _PomodoroCard();

  @override
  Widget build(BuildContext context) {
    const color = AppColors.primary;
    return PressableScale(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PomodoroScreen())),
      child: AppCard(
        padding: const EdgeInsets.all(13),
        child: Row(children: [
          Container(width: 50, height: 50,
            decoration: BoxDecoration(
              gradient: AppDesign.royal,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppDesign.glowShadow(color, opacity: 0.28)),
            child: const Center(child: Text('🍅', style: TextStyle(fontSize: 26)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('مؤقّت التركيز', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
            const SizedBox(height: 2),
            const Text('جلسة تركيز ٢٥ دقيقة + اكسب XP', style: AppTextStyles.bodySmall),
          ])),
          const SizedBox(width: 8),
          Container(width: 38, height: 38,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.play_arrow_rounded, color: AppColors.white, size: 22)),
        ]),
      ),
    );
  }
}

class _GamiStrip extends StatelessWidget {
  final Future<GamiState> future;
  const _GamiStrip({required this.future});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<GamiState>(
      future: future,
      builder: (context, snap) {
        final g = snap.data;
        return PressableScale(
          scale: 0.98,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AchievementsScreen())),
          child: Container(
            padding: const EdgeInsets.all(16),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: AppDesign.royal,
              borderRadius: BorderRadius.circular(AppDesign.rXl),
              boxShadow: AppDesign.glowShadow(AppColors.primaryDark, opacity: 0.40),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // اللوكو الشفاف كعلامة مائية أنيقة بيضاء (هوية ESS)
                Positioned(
                  left: -30, top: -26,
                  child: Image.asset(
                    'assets/images/logo_mark.png',
                    width: 150, height: 150, fit: BoxFit.contain,
                    color: Colors.white.withValues(alpha: 0.12),
                    colorBlendMode: BlendMode.srcIn,
                  ),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.auto_awesome, color: AppColors.accentLight, size: 19),
                    const SizedBox(width: 8),
                    Expanded(child: Text(g?.smartMessage ?? 'يلا نبدي يومنا 💪',
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white, height: 1.4))),
                  ]),
                  const SizedBox(height: 14),
                  Row(children: [
                    _miniStat('🔥', '${g?.streak ?? 0}', 'سلسلة'),
                    _divider(),
                    _miniStat('⭐', '${g?.level ?? 1}', g?.levelTitle ?? 'مبتدئ'),
                    _divider(),
                    _miniStat('🎯', '${g?.dailyProgress ?? 0}/${g?.dailyTarget ?? 30}', 'هدف اليوم'),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.accent.withValues(alpha: 0.45)),
                      ),
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [
                        Text('إنجازاتي', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.accentLight)),
                        SizedBox(width: 2),
                        Icon(Icons.chevron_left, color: AppColors.accentLight, size: 16),
                      ]),
                    ),
                  ]),
                ]),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _miniStat(String emoji, String value, String label) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 4),
        Text(value, style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.accentLight)),
      ]),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: TextStyle(fontFamily: 'Cairo', fontSize: 9, color: Colors.white.withValues(alpha: 0.8))),
    ],
  );

  Widget _divider() => Container(width: 1, height: 28, margin: const EdgeInsets.symmetric(horizontal: 11), color: AppColors.accent.withValues(alpha: 0.3));
}

class _StatCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final int delay;

  const _StatCard({required this.title, required this.value, required this.icon, required this.color, required this.delay});

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack);
    Future.delayed(Duration(milliseconds: widget.delay), () { if (mounted) _ctrl.forward(); });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ScaleTransition(
        scale: _scale,
        child: AppCard(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Container(width: 40, height: 40,
                decoration: BoxDecoration(color: widget.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(13)),
                child: Icon(widget.icon, color: widget.color, size: 21)),
              const SizedBox(height: 9),
              Text(widget.value, style: TextStyle(fontFamily: 'Cairo', fontSize: 21, fontWeight: FontWeight.w800, color: widget.color)),
              Text(widget.title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textHint)),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnnouncementBanner extends StatelessWidget {
  final String title;
  final String body;
  final VoidCallback? onDismiss;
  const _AnnouncementBanner({required this.title, required this.body, this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppDesign.royal,
        borderRadius: BorderRadius.circular(AppDesign.rLg),
        boxShadow: AppDesign.glowShadow(AppColors.primary, opacity: 0.32),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 46, height: 46,
            decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(13), border: Border.all(color: AppColors.accent.withValues(alpha: 0.4))),
            child: const Icon(Icons.campaign_rounded, color: AppColors.accentLight, size: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('إعلان مهم', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.accentLight)),
                const SizedBox(height: 3),
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.white)),
                const SizedBox(height: 2),
                Text(body, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white70)),
              ],
            ),
          ),
          // زر الإغلاق — يختفي الإعلان بعد قراءته
          if (onDismiss != null)
            PressableScale(
              onTap: onDismiss,
              child: Container(
                width: 28, height: 28,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), shape: BoxShape.circle),
                child: const Icon(Icons.close_rounded, color: Colors.white, size: 17),
              ),
            ),
        ],
      ),
    );
  }
}

class _ContinueLectureCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _ContinueLectureCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final title = (data['title'] ?? '').toString();
    final subject = (data['subject'] ?? '').toString();
    final teacher = (data['teacherName'] ?? '').toString();
    final isPdf = (data['type'] ?? '') == 'pdf';
    final color = SubjectStyles.colorFor(subject);

    return PressableScale(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => LecturePlayerScreen(
          title: title,
          type: isPdf ? 'pdf' : 'video',
          color: color,
          url: (data['url'] ?? '').toString(),
          protected: data['protected'] == true,
          subject: subject,
          teacherName: teacher,
          courseId: (data['courseId'] ?? '').toString(),
        ))),
      child: AppCard(
        padding: const EdgeInsets.all(13),
        accent: color,
        child: Row(children: [
          Container(width: 50, height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [color, color.withValues(alpha: 0.72)]),
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppDesign.glowShadow(color, opacity: 0.28)),
            child: Icon(isPdf ? Icons.picture_as_pdf_rounded : Icons.play_arrow_rounded, color: AppColors.white, size: 26)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.history_rounded, size: 13, color: color),
              const SizedBox(width: 4),
              Text('أكمل من وين وقفت', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: color)),
            ]),
            const SizedBox(height: 3),
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
            Text('$subject${teacher.isNotEmpty ? ' • $teacher' : ''}', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall),
          ])),
          const SizedBox(width: 8),
          Container(width: 38, height: 38,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.chevron_left_rounded, color: AppColors.white, size: 24)),
        ]),
      ),
    );
  }
}

class _SubjectChip extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _SubjectChip({required this.title, required this.icon, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        width: 112,
        margin: const EdgeInsets.only(left: 11),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
            colors: [color, Color.lerp(color, Colors.black, 0.18)!]),
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppDesign.glowShadow(color, opacity: 0.30),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(width: 38, height: 38,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: AppColors.white, size: 21)),
            Row(children: [
              Expanded(child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.white, height: 1.2))),
              const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 11),
            ]),
          ],
        ),
      ),
    );
  }
}

class _LeaderboardPreview extends StatelessWidget {
  final List<Map<String, dynamic>> top3;
  const _LeaderboardPreview({required this.top3});

  @override
  Widget build(BuildContext context) {
    if (top3.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.all(20),
        child: Center(child: Text('لا توجد مراتب بعد',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)))),
      );
    }
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
      child: Column(
        children: List.generate(top3.length, (i) {
          final item = top3[i];
          final rank = i + 1;
          final colors = [const Color(0xFFC9A227), const Color(0xFF9AA6B2), const Color(0xFFB07B4F)];
          final rankColor = colors[i];
          final name = (item['name'] ?? '').toString();
          final city = (item['city'] ?? '').toString();
          final points = (item['points'] ?? 0).toString();
          final avatar = (item['avatar'] ?? '').toString();
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                Container(width: 28, height: 28,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: rankColor,
                    boxShadow: [BoxShadow(color: rankColor.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 2))]),
                  child: Center(child: Text('$rank',
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white)))),
                const SizedBox(width: 11),
                CircleAvatar(radius: 16, backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                  backgroundImage: avatar.isNotEmpty ? NetworkImage(avatar) : null,
                  child: avatar.isEmpty ? Text(name.isNotEmpty ? name[0] : '?',
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)) : null),
                const SizedBox(width: 11),
                Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface))),
                if (city.isNotEmpty) Text(city, style: AppTextStyles.bodySmall),
                const SizedBox(width: 8),
                Text('$points نقطة',
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primary)),
              ],
            ),
          );
        }),
      ),
    );
  }
}
