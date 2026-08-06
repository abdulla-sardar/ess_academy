import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/storage_service.dart';
import '../../../services/update_service.dart';
import '../../shared/update_dialog.dart';
import '../../../core/constants/app_constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late VideoPlayerController _videoController;
  late AnimationController _textAnimController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  bool _videoInitialized = false;

  @override
  void initState() {
    super.initState();

    _textAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnim = CurvedAnimation(parent: _textAnimController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _textAnimController, curve: Curves.easeOut));

    _initVideo();
  }

  Future<void> _initVideo() async {
    _videoController = VideoPlayerController.asset('assets/animations/splash_logo.mp4');
    await _videoController.initialize();

    if (mounted) {
      setState(() => _videoInitialized = true);
      _videoController.setLooping(false);
      _videoController.play();

      // شغل أنيميشن النص بعد ثانية
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) _textAnimController.forward();
      });

      // انتقل للصفحة التالية بعد انتهاء الفيديو + ثانية
      _videoController.addListener(() {
        if (_videoController.value.position >= _videoController.value.duration - const Duration(milliseconds: 500)) {
          _navigate();
        }
      });

      // backup: لو الفيديو ما انتهى بـ 5 ثواني
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) _navigate();
      });
    }
  }

  Future<void> _navigate() async {
    if (!mounted) return;
    // فحص التحديث أولاً
    final update = await UpdateService.checkUpdate();
    if (update != null && mounted) {
      await UpdateDialog.show(context, update);
      // إذا إجباري، البوب ما ينسكّر — نوقف هنا
      if (update['force'] == true) return;
    }
    if (!mounted) return;
    if (StorageService.isLoggedIn) {
      final role = StorageService.userRole;
      if (role == AppConstants.roleStudent) {
        Navigator.pushReplacementNamed(context, '/student/home');
      } else if (role == AppConstants.roleTeacher) {
        Navigator.pushReplacementNamed(context, '/teacher/home');
      } else if (role == AppConstants.roleAdmin) {
        Navigator.pushReplacementNamed(context, '/admin/home');
      } else {
        Navigator.pushReplacementNamed(context, '/login');
      }
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  void dispose() {
    _videoController.dispose();
    _textAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D47A1),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0D47A1),
              Color(0xFF1565C0),
              Color(0xFF1E88E5),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Logo Video
              Center(
                child: _videoInitialized
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: SizedBox(
                          width: 220,
                          height: 220,
                          child: VideoPlayer(_videoController),
                        ),
                      )
                    : Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          color: AppColors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(color: AppColors.white),
                        ),
                      ),
              ),

              const SizedBox(height: 32),

              // Text Animation
              FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Column(
                    children: [
                      const Text(
                        'ESS Academy',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Elegant Senior Students',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14,
                          color: AppColors.white.withOpacity(0.85),
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'إقليم كوردستان',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          color: AppColors.white.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // Loading indicator
              FadeTransition(
                opacity: _fadeAnim,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 120,
                        child: LinearProgressIndicator(
                          backgroundColor: AppColors.white.withOpacity(0.2),
                          color: AppColors.white,
                          minHeight: 3,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'جاري التحميل...',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          color: AppColors.white.withOpacity(0.6),
                        ),
                      ),
                    ],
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
