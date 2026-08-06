import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'auth_service.dart';

/// خدمة رفع الصور إلى Firebase Storage
class UploadService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static final ImagePicker _picker = ImagePicker();

  /// اختيار صورة من المعرض
  static Future<File?> pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 80,
    );
    if (picked == null) return null;
    return File(picked.path);
  }

  /// رفع صورة سؤال كويز وإرجاع رابط التحميل
  static Future<String?> uploadQuizImage(File file) async {
    try {
      final uid = AuthService.currentUser?.uid ?? 'unknown';
      final ts = DateTime.now().millisecondsSinceEpoch;
      final ref = _storage.ref().child('quiz_images/$uid/$ts.jpg');
      final task = await ref.putFile(file);
      return await task.ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  /// رفع صورة الملف الشخصي (Avatar)
  static Future<String?> uploadAvatar(File file) async {
    try {
      final uid = AuthService.currentUser?.uid ?? 'unknown';
      final ref = _storage.ref().child('avatars/$uid.jpg');
      final task = await ref.putFile(file);
      return await task.ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  /// رفع ملف (PDF أو غيره) وإرجاع الرابط
  /// يرجّع خريطة فيها {url, name, size}
  static Future<Map<String, dynamic>?> uploadCourseFile(File file, String fileName) async {
    try {
      final uid = AuthService.currentUser?.uid ?? 'unknown';
      final ts = DateTime.now().millisecondsSinceEpoch;
      final ref = _storage.ref().child('course_files/$uid/${ts}_$fileName');
      final task = await ref.putFile(file);
      final url = await task.ref.getDownloadURL();
      final size = await file.length();
      return {'url': url, 'name': fileName, 'size': size};
    } catch (e) {
      return null;
    }
  }

  /// اختيار + رفع بخطوة وحدة
  static Future<String?> pickAndUpload() async {
    final file = await pickImage();
    if (file == null) return null;
    return uploadQuizImage(file);
  }

  /// اختيار ملف PDF
  static Future<Map<String, dynamic>?> pickAndUploadFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.single.path == null) return null;
    final picked = result.files.single;
    final file = File(picked.path!);
    return uploadCourseFile(file, picked.name);
  }

  /// اختيار + رفع فيديو
  static Future<Map<String, dynamic>?> pickAndUploadVideo({
    void Function(double)? onProgress,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.video,
    );
    if (result == null || result.files.single.path == null) return null;
    final picked = result.files.single;
    final file = File(picked.path!);
    try {
      final uid = AuthService.currentUser?.uid ?? 'unknown';
      final ts = DateTime.now().millisecondsSinceEpoch;
      final ref = _storage.ref().child('course_videos/$uid/$ts.mp4');
      final task = ref.putFile(file);
      if (onProgress != null) {
        task.snapshotEvents.listen((s) {
          if (s.totalBytes > 0) onProgress(s.bytesTransferred / s.totalBytes);
        });
      }
      final done = await task;
      final url = await done.ref.getDownloadURL();
      return {'url': url, 'name': picked.name, 'size': await file.length()};
    } catch (e) {
      return null;
    }
  }
}
