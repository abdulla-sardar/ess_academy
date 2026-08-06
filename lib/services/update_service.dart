import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// خدمة فحص تحديثات التطبيق
/// تخزّن الإعدادات في: config/appVersion
///   { latestCode: 2, minCode: 2, storeUrl: "...", message: "..." }
/// latestCode  = أحدث نسخة (للتنبيه)
/// minCode     = أقل نسخة مسموحة (إجباري إذا أقل منها)
class UpdateService {
  static final _db = FirebaseFirestore.instance;

  /// يرجّع معلومات التحديث إذا لازم يحدّث، أو null إذا محدّث
  /// {force: bool, storeUrl: String, message: String}
  static Future<Map<String, dynamic>?> checkUpdate() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final currentCode = int.tryParse(info.buildNumber) ?? 1;

      final doc = await _db.collection('config').doc('appVersion').get();
      if (!doc.exists) return null;
      final data = doc.data()!;
      final latestCode = (data['latestCode'] ?? 1) as int;
      final minCode = (data['minCode'] ?? 1) as int;
      final storeUrl = (data['storeUrl'] ?? '').toString();
      final message = (data['message'] ?? 'يتوفر إصدار جديد من التطبيق').toString();

      if (currentCode < minCode) {
        // تحديث إجباري
        return {'force': true, 'storeUrl': storeUrl, 'message': message};
      } else if (currentCode < latestCode) {
        // تحديث اختياري
        return {'force': false, 'storeUrl': storeUrl, 'message': message};
      }
      return null; // محدّث
    } catch (e) {
      return null; // عند أي خطأ، لا توقف المستخدم
    }
  }
}
