import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/firestore_service.dart';
import '../../../services/gamification_service.dart';

class LecturePlayerScreen extends StatefulWidget {
  final String title;
  final String type; // 'video' | 'pdf'
  final Color color;
  final String url;
  final bool protected;
  // معلومات إضافية لتسجيل "أكمل من وين وقفت" (اختيارية)
  final String subject;
  final String teacherName;
  final String courseId;

  const LecturePlayerScreen({
    super.key,
    required this.title,
    required this.type,
    required this.color,
    this.url = '',
    this.protected = false,
    this.subject = '',
    this.teacherName = '',
    this.courseId = '',
  });

  @override
  State<LecturePlayerScreen> createState() => _LecturePlayerScreenState();
}

class _LecturePlayerScreenState extends State<LecturePlayerScreen> {
  static const _secureChannel = MethodChannel('ess_academy/secure');

  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _initError = false;

  // PDF
  String? _pdfPath;
  bool _pdfError = false;

  bool get _isYoutube =>
      widget.url.contains('youtube.com') || widget.url.contains('youtu.be');

  @override
  void initState() {
    super.initState();
    if (widget.protected) _enableSecure();
    if (widget.type == 'video' && widget.url.isNotEmpty && !_isYoutube) {
      _initVideo();
    } else if (widget.type == 'pdf' && widget.url.isNotEmpty) {
      _downloadPdf();
    }
    // سجّل آخر محاضرة فتحها الطالب (لكارت "أكمل من وين وقفت")
    if (widget.subject.isNotEmpty) {
      FirestoreService.recordLastLecture(
        title: widget.title,
        type: widget.type,
        url: widget.url,
        protected: widget.protected,
        subject: widget.subject,
        teacherName: widget.teacherName,
        courseId: widget.courseId,
      );
      // التحفيز: سجّل نشاط (XP + سلسلة + تقدّم الهدف) بصمت
      GamificationService.recordActivity(
        type: widget.type == 'pdf' ? 'pdf' : 'lecture',
        subject: widget.subject,
      );
    }
  }

  Future<void> _downloadPdf() async {
    try {
      final dir = await getTemporaryDirectory();
      final fileName = 'pdf_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final path = '${dir.path}/$fileName';
      await Dio().download(widget.url, path);
      if (mounted) setState(() => _pdfPath = path);
    } catch (e) {
      if (mounted) setState(() => _pdfError = true);
    }
  }

  Future<void> _sharePdf() async {
    if (_pdfPath == null) return;
    try {
      final safeName = widget.title.trim().isEmpty ? 'ملف' : widget.title.trim();
      await Share.shareXFiles([XFile(_pdfPath!, name: '$safeName.pdf')],
        text: '$safeName — ESS Academy');
    } catch (_) {}
  }

  Future<void> _enableSecure() async {
    try { await _secureChannel.invokeMethod('enableSecure'); } catch (_) {}
  }

  Future<void> _disableSecure() async {
    try { await _secureChannel.invokeMethod('disableSecure'); } catch (_) {}
  }

  Future<void> _initVideo() async {
    try {
      final c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
      _videoController = c;
      await c.initialize();
      _chewieController = ChewieController(
        videoPlayerController: c,
        autoPlay: true,
        looping: false,
        aspectRatio: c.value.aspectRatio,
        materialProgressColors: ChewieProgressColors(
          playedColor: widget.color,
          handleColor: widget.color,
          bufferedColor: Colors.white30,
          backgroundColor: Colors.white12,
        ),
        placeholder: Container(color: Colors.black),
      );
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) setState(() => _initError = true);
    }
  }

  @override
  void dispose() {
    if (widget.protected) _disableSecure();
    _chewieController?.dispose();
    _videoController?.dispose();
    if (_pdfPath != null) { try { File(_pdfPath!).delete(); } catch (_) {} }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: Text(widget.title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
          backgroundColor: widget.color,
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            if (widget.type == 'pdf' && _pdfPath != null)
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                tooltip: 'مشاركة الملف',
                onPressed: _sharePdf,
              ),
          ],
        ),
        body: widget.type == 'pdf' ? _buildPdf(isDark) : _buildVideo(isDark),
      ),
    );
  }

  Widget _buildVideo(bool isDark) {
    if (widget.url.isEmpty) {
      return _msg('ما في فيديو', Icons.videocam_off, isDark);
    }
    if (_isYoutube) {
      // يوتيوب: نعرض زر فتح بالتطبيق الخارجي (التشغيل المباشر يحتاج مكتبة منفصلة)
      return _msg('فيديو يوتيوب — افتحه من الرابط', Icons.smart_display, isDark);
    }
    if (_initError) {
      return _msg('تعذّر تشغيل الفيديو', Icons.error_outline, isDark);
    }
    if (_chewieController == null) {
      return Center(child: CircularProgressIndicator(color: widget.color));
    }
    return Column(children: [
      AspectRatio(
        aspectRatio: _videoController!.value.aspectRatio,
        child: Chewie(controller: _chewieController!),
      ),
      if (widget.protected)
        const Padding(
          padding: EdgeInsets.all(12),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.lock, size: 14, color: Color(0xFF2E7D32)),
            SizedBox(width: 6),
            Text('هذا الفيديو محمي من التسجيل',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Color(0xFF2E7D32))),
          ]),
        ),
    ]);
  }

  Widget _buildPdf(bool isDark) {
    if (widget.url.isEmpty) {
      return _msg('ما في ملف', Icons.picture_as_pdf, isDark);
    }
    if (_pdfError) {
      return _msg('تعذّر فتح الملف', Icons.error_outline, isDark);
    }
    if (_pdfPath == null) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        CircularProgressIndicator(color: widget.color),
        const SizedBox(height: 12),
        Text('جاري تحميل الملف...', style: TextStyle(fontFamily: 'Cairo', fontSize: 13,
          color: (isDark ? Colors.white : AppColors.textPrimary).withValues(alpha: 0.6))),
      ]));
    }
    return PDFView(
      filePath: _pdfPath!,
      enableSwipe: true,
      swipeHorizontal: false,
      autoSpacing: true,
      pageFling: true,
    );
  }

  Widget _msg(String text, IconData icon, bool isDark) {
    final c = (isDark ? Colors.white : AppColors.textPrimary).withValues(alpha: 0.5);
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, size: 60, color: c),
      const SizedBox(height: 12),
      Text(text, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: c)),
    ]));
  }
}
