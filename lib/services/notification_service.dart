import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_service.dart';
import 'storage_service.dart';

/// خدمة الإشعارات (FCM + إشعارات محلية)
class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// تهيئة الإشعارات — تُستدعى بعد تسجيل الدخول
  static Future<void> init() async {
    // طلب الإذن
    await _fcm.requestPermission(alert: true, badge: true, sound: true);

    // تهيئة الإشعارات المحلية (للعرض وقت التطبيق مفتوح)
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _local.initialize(initSettings);

    // إنشاء قناة أندرويد
    const channel = AndroidNotificationChannel(
      'ess_academy_channel', 'إشعارات ESS Academy',
      description: 'إشعارات المحاضرات والاختبارات والصفوف',
      importance: Importance.high,
    );
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // حفظ التوكن
    await _saveToken();
    _fcm.onTokenRefresh.listen((_) => _saveToken());

    // مزامنة الاشتراك بالمواضيع حسب تفضيلات المستخدم المحفوظة
    await syncTopics({
      'notif_lectures': StorageService.getBool('notif_lectures', def: true),
      'notif_quizzes': StorageService.getBool('notif_quizzes', def: true),
      'notif_results': StorageService.getBool('notif_results', def: true),
      'notif_announce': StorageService.getBool('notif_announce', def: true),
      'notif_leaderboard': StorageService.getBool('notif_leaderboard', def: false),
    });

    // استقبال الإشعارات وقت التطبيق مفتوح → اعرضها محلياً
    FirebaseMessaging.onMessage.listen((message) {
      final notif = message.notification;
      if (notif != null) {
        _local.show(
          notif.hashCode,
          notif.title,
          notif.body,
          const NotificationDetails(android: AndroidNotificationDetails(
            'ess_academy_channel', 'إشعارات ESS Academy',
            importance: Importance.high, priority: Priority.high,
            icon: '@drawable/ic_notification',
          )),
        );
      }
    });
  }

  /// حفظ توكن الجهاز في وثيقة المستخدم
  static Future<void> _saveToken() async {
    final user = AuthService.currentUser;
    if (user == null) return;
    final token = await _fcm.getToken();
    if (token == null) return;
    await _db.collection('users').doc(user.uid).set({
      'fcmToken': token,
    }, SetOptions(merge: true));
  }

  /// حذف التوكن عند الخروج
  static Future<void> clearToken() async {
    final user = AuthService.currentUser;
    if (user == null) return;
    try {
      await _db.collection('users').doc(user.uid).update({'fcmToken': FieldValue.delete()});
    } catch (_) {}
  }

  // ===== التحكم بمواضيع الإشعارات (FCM Topics) =====
  // كل مفتاح إشعار مربوط بموضوع FCM — لما الأدمن/المدرس يدزّ إشعار لموضوع
  // معيّن، يوصل بس للطلاب المشتركين بيه

  static const Map<String, String> topicForKey = {
    'notif_lectures': 'lectures',
    'notif_quizzes': 'quizzes',
    'notif_results': 'results',
    'notif_announce': 'announcements',
    'notif_leaderboard': 'leaderboard',
  };

  /// تفعيل/تعطيل موضوع إشعار واحد (اشتراك أو فك اشتراك) + حفظه بـ Firestore
  static Future<void> setTopic(String prefKey, bool enabled) async {
    final topic = topicForKey[prefKey];
    if (topic == null) return;
    try {
      if (enabled) {
        await _fcm.subscribeToTopic(topic);
      } else {
        await _fcm.unsubscribeFromTopic(topic);
      }
    } catch (_) {}

    // حفظ التفضيل بوثيقة المستخدم (merge حتى ما يمسح الباقي)
    final user = AuthService.currentUser;
    if (user != null) {
      try {
        await _db.collection('users').doc(user.uid).set({
          'notifPrefs': {prefKey: enabled},
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  /// مزامنة كل المواضيع حسب التفضيلات المحفوظة (تُستدعى بعد تسجيل الدخول/init)
  static Future<void> syncTopics(Map<String, bool> prefs) async {
    for (final entry in prefs.entries) {
      await setTopic(entry.key, entry.value);
    }
  }
}
