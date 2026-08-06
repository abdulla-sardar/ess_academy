import 'package:cloud_firestore/cloud_firestore.dart';

/// خدمة الأدمن — صلاحيات كاملة على المستخدمين والإحصائيات
class AdminService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// كل المستخدمين (طلاب + مدرسين) — بث حيّ
  static Stream<List<Map<String, dynamic>>> allUsers() {
    return _db
        .collection('users')
        .where('role', whereIn: ['student', 'teacher'])
        .snapshots()
        .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  /// تعديل بيانات أي مستخدم (الأدمن)
  static Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
  }

  /// إيقاف / تفعيل حساب
  static Future<void> setSuspended(String uid, bool suspended) async {
    await _db.collection('users').doc(uid).update({'suspended': suspended});
  }

  /// موافقة / إلغاء موافقة مدرس
  static Future<void> setApproved(String uid, bool approved) async {
    await _db.collection('users').doc(uid).update({'approved': approved});
  }

  /// حذف حساب (يمسح بياناته فيتوقف وصوله للتطبيق)
  static Future<void> deleteUser(String uid) async {
    await _db.collection('users').doc(uid).delete();
  }

  // ===== إدارة المحتوى =====

  /// كل الكورسات (المواد) — بث حيّ
  static Stream<List<Map<String, dynamic>>> allCourses() {
    return _db.collection('courses').snapshots()
        .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  /// كل الصفوف السرية — بث حيّ
  static Stream<List<Map<String, dynamic>>> allPrivateClasses() {
    return _db.collection('privateClasses').snapshots()
        .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  /// حذف كورس كامل مع كل أقسامه ومحتواه
  static Future<void> deleteCourse(String courseId) async {
    final sections = await _db.collection('courses').doc(courseId).collection('sections').get();
    for (final sec in sections.docs) {
      final items = await sec.reference.collection('items').get();
      for (final it in items.docs) {
        await it.reference.delete();
      }
      await sec.reference.delete();
    }
    await _db.collection('courses').doc(courseId).delete();
  }

  /// حذف صف سري كامل مع محتواه
  static Future<void> deletePrivateClass(String classId) async {
    final sections = await _db.collection('privateClasses').doc(classId).collection('sections').get();
    for (final sec in sections.docs) {
      final items = await sec.reference.collection('items').get();
      for (final it in items.docs) {
        await it.reference.delete();
      }
      await sec.reference.delete();
    }
    await _db.collection('privateClasses').doc(classId).delete();
  }

  /// الموافقة على صف سري
  static Future<void> approvePrivateClass(String classId) async {
    await _db.collection('privateClasses').doc(classId).update({'approved': true});
  }

  /// كل المدرسين (لاختيار الأستاذ) — مرة واحدة
  static Future<List<Map<String, dynamic>>> teachersOnce() async {
    final snap = await _db.collection('users').where('role', isEqualTo: 'teacher').get();
    final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
    list.sort((a, b) => (a['name'] ?? '').toString().compareTo((b['name'] ?? '').toString()));
    return list;
  }

  /// إنشاء كورس باسم أستاذ معيّن (الأدمن)
  static Future<String> createCourseForTeacher({
    required String teacherId,
    required String teacherName,
    required String subject,
    required String track,
    String organizeBy = 'weeks',
  }) async {
    final ref = await _db.collection('courses').add({
      'subject': subject,
      'track': track,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'organizeBy': organizeBy,
      'studentCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// إنشاء صف سري باسم أستاذ معيّن (الأدمن) — معتمد مباشرة
  static Future<String> createPrivateClassForTeacher({
    required String teacherId,
    required String teacherName,
    required String subject,
    required String title,
    String organizeBy = 'weeks',
  }) async {
    final chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    var seed = DateTime.now().millisecondsSinceEpoch;
    var code = '';
    for (var i = 0; i < 6; i++) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      code += chars[seed % chars.length];
    }
    final ref = await _db.collection('privateClasses').add({
      'teacherId': teacherId,
      'teacherName': teacherName,
      'subject': subject,
      'title': title,
      'code': code,
      'approved': true,
      'organizeBy': organizeBy,
      'memberCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// إحصائيات حقيقية للوحة الأدمن
  static Future<Map<String, int>> stats() async {
    int students = 0, teachers = 0, pending = 0, courses = 0, lectures = 0, quizzes = 0, privateClasses = 0;
    try {
      final s = await _db.collection('users').where('role', isEqualTo: 'student').count().get();
      students = s.count ?? 0;
    } catch (_) {}
    try {
      final t = await _db.collection('users').where('role', isEqualTo: 'teacher').where('approved', isEqualTo: true).count().get();
      teachers = t.count ?? 0;
    } catch (_) {}
    try {
      final p = await _db.collection('users').where('role', isEqualTo: 'teacher').where('approved', isEqualTo: false).count().get();
      pending = p.count ?? 0;
    } catch (_) {}
    try {
      final c = await _db.collection('courses').count().get();
      courses = c.count ?? 0;
    } catch (_) {}
    try {
      final pc = await _db.collection('privateClasses').count().get();
      privateClasses = pc.count ?? 0;
    } catch (_) {}
    try {
      final items = await _db.collectionGroup('items').get();
      for (final d in items.docs) {
        final type = (d.data()['type'] ?? '').toString();
        if (type == 'quiz') {
          quizzes++;
        } else {
          lectures++;
        }
      }
    } catch (_) {}
    return {
      'students': students,
      'teachers': teachers,
      'pending': pending,
      'courses': courses,
      'lectures': lectures,
      'quizzes': quizzes,
      'privateClasses': privateClasses,
    };
  }
}
