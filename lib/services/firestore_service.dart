import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_service.dart';
import '../core/constants/schools_data.dart';

/// خدمة قاعدة البيانات - تتعامل مع الكورسات والمحتوى
///
/// الهيكل (Moodle-style):
/// users/{uid}                          → بيانات المستخدم
/// courses/{courseId}                   → كورس أستاذ بمادة معينة
///   { subject, teacherId, teacherName, organizeBy: 'weeks'|'chapters', createdAt }
/// courses/{courseId}/sections/{secId}  → أسبوع أو فصل
///   { title, order }
/// courses/{courseId}/sections/{secId}/items/{itemId} → محتوى
///   { type: 'video'|'pdf'|'quiz', title, url, ..., order }
class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ===== المواد =====

  /// كل الكورسات (الأساتذة) اللي يدرّسون مادة معينة لفرع الطالب
  /// تُرجع الكورسات المطابقة لفرع الطالب + الكورسات المشتركة
  static Stream<List<Map<String, dynamic>>> coursesForSubject(String subject, {String? track}) {
    return _db
        .collection('courses')
        .where('subject', isEqualTo: subject)
        .snapshots()
        .map((snap) {
          var list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
          if (track != null) {
            list = list.where((c) {
              final t = c['track'] ?? 'مشترك';
              return t == track || t == 'مشترك';
            }).toList();
          }
          return list;
        });
  }

  // ===== آخر محاضرة (أكمل من وين وقفت) =====

  /// سجّل آخر محاضرة/ملف فتحه الطالب — تنعرض بالرئيسية
  static Future<void> recordLastLecture({
    required String title,
    required String type, // 'video' | 'pdf'
    required String url,
    required bool protected,
    required String subject,
    required String teacherName,
    required String courseId,
  }) async {
    final user = AuthService.currentUser;
    if (user == null || title.isEmpty) return;
    try {
      await _db.collection('users').doc(user.uid).set({
        'lastLecture': {
          'title': title,
          'type': type,
          'url': url,
          'protected': protected,
          'subject': subject,
          'teacherName': teacherName,
          'courseId': courseId,
          'viewedAt': Timestamp.now(),
        },
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  // ===== البحث العام =====

  /// بحث عام بالمحتوى: يرجّع الكورسات (مطابقة بالمادة أو اسم المدرّس)
  /// والمحاضرات/الملفات (مطابقة بالعنوان).
  /// النتيجة: { 'courses': [...], 'lectures': [...] }
  static Future<Map<String, List<Map<String, dynamic>>>> searchContent(String query) async {
    final q = query.trim();
    if (q.isEmpty) return {'courses': [], 'lectures': []};

    // كل الكورسات مرة وحدة (نستعملها للبحث + لإغناء نتائج المحاضرات)
    final coursesSnap = await _db.collection('courses').get();
    final courseMap = <String, Map<String, dynamic>>{
      for (final d in coursesSnap.docs) d.id: {'id': d.id, ...d.data()},
    };

    // 1) كورسات: تطابق المادة أو اسم المدرّس
    final courses = courseMap.values.where((c) {
      final subject = (c['subject'] ?? '').toString();
      final teacher = (c['teacherName'] ?? '').toString();
      return subject.contains(q) || teacher.contains(q);
    }).toList();

    // 2) محاضرات/ملفات: تطابق العنوان (عبر collectionGroup)
    final lectures = <Map<String, dynamic>>[];
    try {
      final itemsSnap = await _db.collectionGroup('items').get();
      for (final d in itemsSnap.docs) {
        final data = d.data();
        final type = (data['type'] ?? '').toString();
        if (type == 'quiz') continue; // الكويزات مو ضمن البحث
        final title = (data['title'] ?? '').toString();
        if (!title.contains(q)) continue;
        // المسار: courses/{cid}/sections/{sid}/items/{iid}
        final segs = d.reference.path.split('/');
        if (segs.isEmpty || segs.first != 'courses') continue; // الكورسات العامة فقط
        final cid = segs.length > 1 ? segs[1] : '';
        final course = courseMap[cid];
        if (course == null) continue;
        lectures.add({
          'itemId': d.id,
          'courseId': cid,
          'title': title,
          'type': type,
          'url': data['url'] ?? '',
          'protected': data['protected'] == true,
          'subject': course['subject'] ?? '',
          'teacherName': course['teacherName'] ?? '',
        });
      }
    } catch (_) {}

    return {'courses': courses, 'lectures': lectures};
  }

  // ===== كورس الأستاذ =====

  /// إنشاء كورس جديد للأستاذ (أو إرجاع الموجود)
  static Future<String> createCourse({
    required String subject,
    required String organizeBy, // 'weeks' or 'chapters'
    required String track, // 'علمي' | 'أدبي' | 'مشترك'
  }) async {
    final user = AuthService.currentUser;
    if (user == null) throw Exception('غير مسجل دخول');

    // تحقق إذا عنده كورس بنفس المادة والفرع
    final existing = await _db
        .collection('courses')
        .where('teacherId', isEqualTo: user.uid)
        .where('subject', isEqualTo: subject)
        .where('track', isEqualTo: track)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) return existing.docs.first.id;

    // جلب اسم الأستاذ
    final userDoc = await _db.collection('users').doc(user.uid).get();
    final teacherName = userDoc.data()?['name'] ?? 'أستاذ';

    final ref = await _db.collection('courses').add({
      'subject': subject,
      'track': track,
      'teacherId': user.uid,
      'teacherName': teacherName,
      'organizeBy': organizeBy,
      'studentCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// كورسات الأستاذ الحالي
  static Stream<List<Map<String, dynamic>>> myCourses() {
    final user = AuthService.currentUser;
    if (user == null) return const Stream.empty();
    return _db
        .collection('courses')
        .where('teacherId', isEqualTo: user.uid)
        .snapshots()
        .map((snap) => snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  // ===== الأقسام (أسابيع/فصول) =====

  static Stream<List<Map<String, dynamic>>> sections(String courseId) {
    return _db
        .collection('courses').doc(courseId)
        .collection('sections')
        .snapshots()
        .map((snap) {
          final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
          list.sort((a, b) => ((a['order'] ?? 0) as num).compareTo((b['order'] ?? 0) as num));
          return list;
        });
  }

  static Future<void> addSection(String courseId, String title, int order) async {
    await _db.collection('courses').doc(courseId).collection('sections').add({
      'title': title,
      'order': order,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ===== المحتوى (فيديو/PDF/كويز) =====

  static Stream<List<Map<String, dynamic>>> items(String courseId, String sectionId) {
    return _db
        .collection('courses').doc(courseId)
        .collection('sections').doc(sectionId)
        .collection('items')
        .snapshots()
        .map((snap) {
          final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
          list.sort((a, b) => ((a['order'] ?? 0) as num).compareTo((b['order'] ?? 0) as num));
          return list;
        });
  }

  static Future<void> addItem({
    required String courseId,
    required String sectionId,
    required String type, // 'video' | 'pdf' | 'quiz'
    required String title,
    String? url,
    int order = 0,
    Map<String, dynamic>? extra,
  }) async {
    await _db
        .collection('courses').doc(courseId)
        .collection('sections').doc(sectionId)
        .collection('items').add({
      'type': type,
      'title': title,
      'url': url,
      'order': order,
      'createdAt': FieldValue.serverTimestamp(),
      ...?extra,
    });
  }

  /// تعديل عنوان/رابط عنصر
  static Future<void> updateItem({
    required String courseId,
    required String sectionId,
    required String itemId,
    required Map<String, dynamic> data,
  }) async {
    await _db
        .collection('courses').doc(courseId)
        .collection('sections').doc(sectionId)
        .collection('items').doc(itemId).update(data);
  }

  /// حذف عنصر
  static Future<void> deleteItem({
    required String courseId,
    required String sectionId,
    required String itemId,
  }) async {
    await _db
        .collection('courses').doc(courseId)
        .collection('sections').doc(sectionId)
        .collection('items').doc(itemId).delete();
  }

  /// تعديل عنوان قسم
  static Future<void> updateSection(String courseId, String sectionId, String title) async {
    await _db.collection('courses').doc(courseId)
        .collection('sections').doc(sectionId).update({'title': title});
  }

  /// حذف قسم (مع كل محتواه)
  static Future<void> deleteSection(String courseId, String sectionId) async {
    final items = await _db.collection('courses').doc(courseId)
        .collection('sections').doc(sectionId).collection('items').get();
    for (final doc in items.docs) {
      await doc.reference.delete();
    }
    await _db.collection('courses').doc(courseId)
        .collection('sections').doc(sectionId).delete();
  }

  // ===== المستخدم الحالي =====

  /// جلب بيانات المستخدم الحالي من Firestore
  static Future<Map<String, dynamic>?> getCurrentUserData() async {
    final user = AuthService.currentUser;
    if (user == null) return null;
    final doc = await _db.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;
    return {'id': doc.id, ...doc.data()!};
  }

  /// تحديث بيانات المستخدم
  static Future<void> updateUserData(Map<String, dynamic> data) async {
    final user = AuthService.currentUser;
    if (user == null) return;
    await _db.collection('users').doc(user.uid).update(data);
  }

  /// عدد الاختبارات (الكويزات) اللي خلّصها الطالب
  static Future<int> countMyQuizzes() async {
    final user = AuthService.currentUser;
    if (user == null) return 0;
    try {
      final snap = await _db
          .collection('users').doc(user.uid)
          .collection('quizResults').count().get();
      return snap.count ?? 0;
    } catch (_) {
      return 0;
    }
  }


  // ===== الأدمن =====

  /// المدرسون المنتظرون الموافقة
  static Stream<List<Map<String, dynamic>>> pendingTeachers() {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'teacher')
        .where('approved', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  /// كل المستخدمين حسب الدور
  static Stream<List<Map<String, dynamic>>> usersByRole(String role) {
    return _db
        .collection('users')
        .where('role', isEqualTo: role)
        .snapshots()
        .map((snap) => snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  /// موافقة على مدرس
  static Future<void> approveTeacher(String uid) async {
    await _db.collection('users').doc(uid).update({'approved': true});
  }

  /// رفض/حذف مستخدم
  static Future<void> rejectUser(String uid) async {
    await _db.collection('users').doc(uid).delete();
  }

  /// إحصائيات سريعة للأدمن
  static Future<Map<String, int>> adminStats() async {
    final students = await _db.collection('users').where('role', isEqualTo: 'student').count().get();
    final teachers = await _db.collection('users').where('role', isEqualTo: 'teacher').where('approved', isEqualTo: true).count().get();
    final pending = await _db.collection('users').where('role', isEqualTo: 'teacher').where('approved', isEqualTo: false).count().get();
    final courses = await _db.collection('courses').count().get();
    return {
      'students': students.count ?? 0,
      'teachers': teachers.count ?? 0,
      'pending': pending.count ?? 0,
      'courses': courses.count ?? 0,
    };
  }

  // ===== الكويزات =====

  /// إنشاء كويز (المدرّس) — يُخزن كعنصر من نوع quiz مع أسئلته
  /// questions: [{ q, options:[..], correct: index, points: int }]
  static Future<void> addQuiz({
    required String courseId,
    required String sectionId,
    required String title,
    required String subject,
    required List<Map<String, dynamic>> questions,
    int order = 0,
  }) async {
    final totalPoints = questions.fold<int>(0, (sum, q) => sum + ((q['points'] ?? 1) as int));
    await _db
        .collection('courses').doc(courseId)
        .collection('sections').doc(sectionId)
        .collection('items').add({
      'type': 'quiz',
      'title': title,
      'subject': subject,
      'questions': questions,
      'totalPoints': totalPoints,
      'questionCount': questions.length,
      'order': order,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// جلب كويز واحد بالتفصيل
  static Future<Map<String, dynamic>?> getQuiz(String courseId, String sectionId, String itemId) async {
    final doc = await _db
        .collection('courses').doc(courseId)
        .collection('sections').doc(sectionId)
        .collection('items').doc(itemId).get();
    if (!doc.exists) return null;
    return {'id': doc.id, ...doc.data()!};
  }

  /// تسجيل نتيجة الطالب بالكويز + إضافة النقاط الموزونة
  /// يمنع التكرار: إذا حل الكويز قبل، ما يعيد إضافة النقاط
  static Future<bool> submitQuizResult({
    required String quizId,
    required String subject,
    required int score,      // عدد النقاط اللي جابها الطالب
    required int totalPoints, // مجموع نقاط الكويز
    required double weightedPoints, // النقاط الموزونة المضافة للمجموع
  }) async {
    final user = AuthService.currentUser;
    if (user == null) return false;

    final resultRef = _db.collection('users').doc(user.uid).collection('quizResults').doc(quizId);
    final existing = await resultRef.get();
    final isFirstTime = !existing.exists;

    // سجّل/حدّث النتيجة
    await resultRef.set({
      'quizId': quizId,
      'subject': subject,
      'score': score,
      'totalPoints': totalPoints,
      'weightedPoints': weightedPoints,
      'submittedAt': FieldValue.serverTimestamp(),
    });

    // أضف النقاط فقط أول مرة
    if (isFirstTime) {
      await _db.collection('users').doc(user.uid).update({
        'points': FieldValue.increment(weightedPoints),
        // نقاط كل مادة منفصلة (للمراتب حسب المادة)
        'subjectPoints.$subject': FieldValue.increment(weightedPoints),
      });
    }
    return isFirstTime;
  }

  /// هل حل الطالب هذا الكويز؟
  static Future<Map<String, dynamic>?> getQuizResult(String quizId) async {
    final user = AuthService.currentUser;
    if (user == null) return null;
    final doc = await _db.collection('users').doc(user.uid).collection('quizResults').doc(quizId).get();
    if (!doc.exists) return null;
    return doc.data();
  }

  // ===== المراتب =====

  /// قائمة الطلاب مرتبين حسب النقاط
  /// scope: 'all' | 'city' | 'school'
  // ===== بيانات الصفحة الرئيسية =====

  /// كل بيانات الرئيسية بطلب واحد: نقاط، عدد كويزات محلولة، عدد مواد، آخر إعلان، أفضل 3
  static Future<Map<String, dynamic>> homeData() async {
    final result = <String, dynamic>{
      'points': 0, 'quizCount': 0, 'subjectsCount': 0,
      'announcement': null, 'top3': <Map<String, dynamic>>[],
      'lastLecture': null,
    };
    final user = AuthService.currentUser;
    if (user == null) return result;

    // بيانات المستخدم (نقاط + عدد المواد)
    try {
      final userData = await getCurrentUserData();
      if (userData != null) {
        result['points'] = ((userData['points'] ?? 0) as num).toInt();
        final branch = (userData['branch'] ?? '').toString();
        final religion = (userData['religion'] ?? 'مسلم').toString();
        result['subjectsCount'] = SchoolsData.getSubjectsForStudent(
          branch: branch.isEmpty ? 'علمي' : branch, religion: religion).length;
        if (userData['lastLecture'] is Map) {
          result['lastLecture'] = Map<String, dynamic>.from(userData['lastLecture'] as Map);
        }
      }
    } catch (_) {}

    // عدد الكويزات المحلولة
    try {
      final quizSnap = await _db.collection('users').doc(user.uid).collection('quizResults').get();
      result['quizCount'] = quizSnap.docs.length;
    } catch (_) {}

    // آخر إعلان عام
    try {
      final bSnap = await _db.collection('broadcasts').get();
      if (bSnap.docs.isNotEmpty) {
        var blist = bSnap.docs.map((d) => {...d.data(), 'id': d.id}).toList();
        blist.sort((a, b) {
          final ta = a['sentAt'] as Timestamp?;
          final tb = b['sentAt'] as Timestamp?;
          if (ta == null) return 1;
          if (tb == null) return -1;
          return tb.compareTo(ta);
        });
        result['announcement'] = blist.first;
      }
    } catch (_) {}

    // أفضل 3 طلاب
    try {
      final top = await leaderboard();
      result['top3'] = top.take(3).toList();
    } catch (_) {}

    return result;
  }

  static Future<List<Map<String, dynamic>>> leaderboard({
    String scope = 'all',
    String? city,
    String? school,
    String? branch, // 'علمي' | 'أدبي' | null (الكل)
  }) async {
    Query<Map<String, dynamic>> q = _db.collection('users').where('role', isEqualTo: 'student');
    if (scope == 'city' && city != null) {
      q = q.where('city', isEqualTo: city);
    } else if (scope == 'school' && school != null) {
      q = q.where('school', isEqualTo: school);
    }
    final snap = await q.get();
    var list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
    // فلتر الفرع (بالذاكرة)
    if (branch != null && branch.isNotEmpty) {
      list = list.where((u) => (u['branch'] ?? '') == branch).toList();
    }
    // رتّب حسب النقاط تنازلياً (بالذاكرة لتفادي الحاجة لفهرس)
    list.sort((a, b) => ((b['points'] ?? 0) as num).compareTo((a['points'] ?? 0) as num));
    return list;
  }

  /// ترتيب الطالب الحالي + نقاطه
  static Future<Map<String, dynamic>> myRank({String scope = 'all'}) async {
    final me = await getCurrentUserData();
    if (me == null) return {'rank': 0, 'points': 0, 'total': 0};
    final list = await leaderboard(scope: scope, city: me['city'], school: me['school']);
    final idx = list.indexWhere((u) => u['id'] == me['id']);
    return {
      'rank': idx < 0 ? 0 : idx + 1,
      'points': me['points'] ?? 0,
      'total': list.length,
    };
  }

  /// ترتيب الطلاب حسب نقاط مادة معينة
  static Future<List<Map<String, dynamic>>> leaderboardBySubject(String subject) async {
    final snap = await _db.collection('users').where('role', isEqualTo: 'student').get();
    final list = snap.docs.map((d) {
      final data = d.data();
      final sp = (data['subjectPoints'] as Map?) ?? {};
      final pts = (sp[subject] ?? 0) as num;
      return {'id': d.id, ...data, 'subjectScore': pts};
    }).where((u) => (u['subjectScore'] as num) > 0).toList();
    list.sort((a, b) => (b['subjectScore'] as num).compareTo(a['subjectScore'] as num));
    return list;
  }

  /// ترتيب المدارس حسب مجموع نقاط طلابها
  static Future<List<Map<String, dynamic>>> leaderboardSchools() async {
    final snap = await _db.collection('users').where('role', isEqualTo: 'student').get();
    final Map<String, Map<String, dynamic>> agg = {};
    for (final d in snap.docs) {
      final data = d.data();
      final school = (data['school'] ?? '').toString();
      if (school.isEmpty) continue;
      final pts = (data['points'] ?? 0) as num;
      agg.putIfAbsent(school, () => {'name': school, 'city': data['city'] ?? '', 'points': 0, 'students': 0});
      agg[school]!['points'] = (agg[school]!['points'] as num) + pts;
      agg[school]!['students'] = (agg[school]!['students'] as int) + 1;
    }
    final list = agg.values.toList();
    list.sort((a, b) => (b['points'] as num).compareTo(a['points'] as num));
    return list;
  }

  /// ترتيب المدن حسب مجموع نقاط طلابها
  static Future<List<Map<String, dynamic>>> leaderboardCities() async {
    final snap = await _db.collection('users').where('role', isEqualTo: 'student').get();
    final Map<String, Map<String, dynamic>> agg = {};
    final Map<String, Set<String>> citySchools = {};
    for (final d in snap.docs) {
      final data = d.data();
      final city = (data['city'] ?? '').toString();
      if (city.isEmpty) continue;
      final pts = (data['points'] ?? 0) as num;
      final school = (data['school'] ?? '').toString();
      agg.putIfAbsent(city, () => {'name': city, 'points': 0, 'schools': 0});
      agg[city]!['points'] = (agg[city]!['points'] as num) + pts;
      citySchools.putIfAbsent(city, () => {});
      if (school.isNotEmpty) citySchools[city]!.add(school);
    }
    final list = agg.values.toList();
    for (final c in list) {
      c['schools'] = citySchools[c['name']]?.length ?? 0;
    }
    list.sort((a, b) => (b['points'] as num).compareTo(a['points'] as num));
    return list;
  }

  // ===== الصفوف الداخلية (Private Classes) =====
  //
  // privateClasses/{classId}
  //   { teacherId, teacherName, subject, title, code, approved(admin), organizeBy, createdAt }
  //   /sections/{secId}/items/{itemId}  ← نفس بنية الكورس
  //   /members/{uid}  ← { uid, name, status: 'pending'|'approved', requestedAt }

  /// توليد كود عشوائي للصف
  static String _generateCode() {
    final chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final now = DateTime.now().millisecondsSinceEpoch;
    var code = '';
    var seed = now;
    for (var i = 0; i < 6; i++) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      code += chars[seed % chars.length];
    }
    return code;
  }

  /// إنشاء صف داخلي (الأستاذ) — يبدأ غير معتمد (ينتظر الأدمن)
  static Future<String> createPrivateClass({
    required String subject,
    required String title,
    required String organizeBy,
  }) async {
    final user = AuthService.currentUser;
    if (user == null) throw Exception('غير مسجل دخول');
    final userDoc = await _db.collection('users').doc(user.uid).get();
    final teacherName = userDoc.data()?['name'] ?? 'أستاذ';
    final ref = await _db.collection('privateClasses').add({
      'teacherId': user.uid,
      'teacherName': teacherName,
      'subject': subject,
      'title': title,
      'code': _generateCode(),
      'approved': false, // ينتظر موافقة الأدمن
      'organizeBy': organizeBy,
      'memberCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// صفوف الأستاذ الداخلية
  static Stream<List<Map<String, dynamic>>> myPrivateClasses() {
    final user = AuthService.currentUser;
    if (user == null) return const Stream.empty();
    return _db.collection('privateClasses')
        .where('teacherId', isEqualTo: user.uid)
        .snapshots()
        .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  /// كل الصفوف المنتظرة موافقة الأدمن
  static Stream<List<Map<String, dynamic>>> pendingPrivateClasses() {
    return _db.collection('privateClasses')
        .where('approved', isEqualTo: false)
        .snapshots()
        .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  /// موافقة الأدمن على صف
  static Future<void> approvePrivateClass(String classId) async {
    await _db.collection('privateClasses').doc(classId).update({'approved': true});
  }

  /// رفض/حذف صف
  static Future<void> deletePrivateClass(String classId) async {
    await _db.collection('privateClasses').doc(classId).delete();
  }

  /// أقسام الصف الداخلي
  static Stream<List<Map<String, dynamic>>> privateSections(String classId) {
    return _db.collection('privateClasses').doc(classId).collection('sections')
        .snapshots().map((s) {
          final list = s.docs.map((d) => {'id': d.id, ...d.data()}).toList();
          list.sort((a, b) => ((a['order'] ?? 0) as num).compareTo((b['order'] ?? 0) as num));
          return list;
        });
  }

  static Future<void> addPrivateSection(String classId, String title, int order) async {
    await _db.collection('privateClasses').doc(classId).collection('sections').add({
      'title': title, 'order': order, 'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// محتوى قسم الصف الداخلي
  static Stream<List<Map<String, dynamic>>> privateItems(String classId, String sectionId) {
    return _db.collection('privateClasses').doc(classId)
        .collection('sections').doc(sectionId).collection('items')
        .snapshots().map((s) {
          final list = s.docs.map((d) => {'id': d.id, ...d.data()}).toList();
          list.sort((a, b) => ((a['order'] ?? 0) as num).compareTo((b['order'] ?? 0) as num));
          return list;
        });
  }

  static Future<void> addPrivateItem({
    required String classId,
    required String sectionId,
    required String type,
    required String title,
    String? url,
    int order = 0,
    Map<String, dynamic>? extra,
  }) async {
    await _db.collection('privateClasses').doc(classId)
        .collection('sections').doc(sectionId).collection('items').add({
      'type': type, 'title': title, 'url': url, 'order': order,
      'createdAt': FieldValue.serverTimestamp(), ...?extra,
    });
  }

  static Future<void> addPrivateQuiz({
    required String classId,
    required String sectionId,
    required String title,
    required String subject,
    required List<Map<String, dynamic>> questions,
  }) async {
    final totalPoints = questions.fold<int>(0, (s, q) => s + ((q['points'] ?? 1) as int));
    await _db.collection('privateClasses').doc(classId)
        .collection('sections').doc(sectionId).collection('items').add({
      'type': 'quiz', 'title': title, 'subject': subject,
      'questions': questions, 'totalPoints': totalPoints,
      'questionCount': questions.length, 'order': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> deletePrivateSection(String classId, String sectionId) async {
    final items = await _db.collection('privateClasses').doc(classId)
        .collection('sections').doc(sectionId).collection('items').get();
    for (final d in items.docs) { await d.reference.delete(); }
    await _db.collection('privateClasses').doc(classId)
        .collection('sections').doc(sectionId).delete();
  }

  static Future<void> deletePrivateItem(String classId, String sectionId, String itemId) async {
    await _db.collection('privateClasses').doc(classId)
        .collection('sections').doc(sectionId).collection('items').doc(itemId).delete();
  }

  // ===== الانضمام للصف الداخلي =====

  /// الطالب يرسل طلب انضمام بالكود
  /// يرجّع: 'sent' | 'notfound' | 'already' | 'pending'
  static Future<String> joinPrivateClass(String code) async {
    final user = AuthService.currentUser;
    if (user == null) return 'notfound';
    final query = await _db.collection('privateClasses')
        .where('code', isEqualTo: code.toUpperCase().trim())
        .where('approved', isEqualTo: true)
        .limit(1).get();
    if (query.docs.isEmpty) return 'notfound';
    final classId = query.docs.first.id;
    final memberRef = _db.collection('privateClasses').doc(classId)
        .collection('members').doc(user.uid);
    final existing = await memberRef.get();
    if (existing.exists) {
      return existing.data()?['status'] == 'approved' ? 'already' : 'pending';
    }
    final userDoc = await _db.collection('users').doc(user.uid).get();
    await memberRef.set({
      'uid': user.uid,
      'name': userDoc.data()?['name'] ?? 'طالب',
      'school': userDoc.data()?['school'] ?? '',
      'status': 'pending',
      'requestedAt': FieldValue.serverTimestamp(),
    });
    return 'sent';
  }

  /// صفوف الطالب المعتمدة
  static Future<List<Map<String, dynamic>>> myJoinedClasses() async {
    final user = AuthService.currentUser;
    if (user == null) return [];
    // ابحث في كل الصفوف عن عضوية الطالب
    final all = await _db.collection('privateClasses').where('approved', isEqualTo: true).get();
    final result = <Map<String, dynamic>>[];
    for (final c in all.docs) {
      final m = await c.reference.collection('members').doc(user.uid).get();
      if (m.exists) {
        result.add({'id': c.id, ...c.data(), 'memberStatus': m.data()?['status']});
      }
    }
    return result;
  }

  /// طلبات الانضمام لصف معين (للأستاذ)
  static Stream<List<Map<String, dynamic>>> classMembers(String classId, {String? status}) {
    Query<Map<String, dynamic>> q = _db.collection('privateClasses').doc(classId).collection('members');
    if (status != null) q = q.where('status', isEqualTo: status);
    return q.snapshots().map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  /// الأستاذ يوافق على طالب
  static Future<void> approveMember(String classId, String uid) async {
    await _db.collection('privateClasses').doc(classId).collection('members').doc(uid)
        .update({'status': 'approved'});
    await _db.collection('privateClasses').doc(classId)
        .update({'memberCount': FieldValue.increment(1)});
  }

  /// الأستاذ يرفض طالب
  static Future<void> rejectMember(String classId, String uid) async {
    await _db.collection('privateClasses').doc(classId).collection('members').doc(uid).delete();
  }

  /// الأدمن يرسل إعلان عام (يُشغّل Cloud Function ترسله للكل)
  static Future<void> sendBroadcast(String title, String body) async {
    await _db.collection('broadcasts').add({
      'title': title,
      'body': body,
      'sentAt': FieldValue.serverTimestamp(),
    });
  }

  // ===== جدول الامتحانات الوزارية =====

  /// كل الامتحانات (مرتبة بالتاريخ). branchFilter: لو محدد يرجّع مواد الفرع + المشتركة
  static Stream<List<Map<String, dynamic>>> examSchedule({String? branchFilter}) {
    return _db.collection('examSchedule').snapshots().map((s) {
      var list = s.docs.map((d) => {'id': d.id, ...d.data()}).toList();
      // فلتر الفرع: يبيّن مواد الفرع + المشتركة ('الكل')
      if (branchFilter != null && branchFilter.isNotEmpty) {
        list = list.where((e) {
          final b = (e['branch'] ?? 'الكل').toString();
          return b == branchFilter || b == 'الكل';
        }).toList();
      }
      list.sort((a, b) {
        final ta = a['examDate'] as Timestamp?;
        final tb = b['examDate'] as Timestamp?;
        if (ta == null) return 1;
        if (tb == null) return -1;
        return ta.compareTo(tb); // الأقدم أول
      });
      return list;
    });
  }

  /// الأدمن: إضافة امتحان
  static Future<void> addExam(String subject, String dayName, DateTime dateTime, {String branch = 'الكل'}) async {
    await _db.collection('examSchedule').add({
      'subject': subject,
      'dayName': dayName,
      'branch': branch,
      'examDate': Timestamp.fromDate(dateTime),
    });
  }

  /// الأدمن: حذف امتحان
  static Future<void> deleteExam(String id) async {
    await _db.collection('examSchedule').doc(id).delete();
  }

  /// الأدمن: تعديل امتحان
  static Future<void> updateExam(String id, String subject, String dayName, DateTime dateTime, {String branch = 'الكل'}) async {
    await _db.collection('examSchedule').doc(id).update({
      'subject': subject,
      'dayName': dayName,
      'branch': branch,
      'examDate': Timestamp.fromDate(dateTime),
    });
  }

  /// الأدمن: تحميل جدول الوزاري الجاهز 2025-2026 (الخولي الأول) للفرعين
  static Future<void> seedOfficialSchedule() async {
    // امسح القديم
    final old = await _db.collection('examSchedule').get();
    for (final d in old.docs) {
      await d.reference.delete();
    }
    // الجدول الرسمي (الوقت 7:30 صباحاً)
    // branch: 'علمي' | 'أدبي' | 'الكل' (مشتركة بين الفرعين)
    final exams = [
      // 6/14 - الأحد
      {'subject': 'الأحياء', 'day': 'الأحد', 'date': [2026, 6, 14], 'branch': 'علمي'},
      {'subject': 'التاريخ', 'day': 'الأحد', 'date': [2026, 6, 14], 'branch': 'أدبي'},
      // 6/17 - الأربعاء (مشترك)
      {'subject': 'اللغة الكوردية', 'day': 'الأربعاء', 'date': [2026, 6, 17], 'branch': 'الكل'},
      // 6/21 - الأحد (مشترك)
      {'subject': 'الرياضيات', 'day': 'الأحد', 'date': [2026, 6, 21], 'branch': 'الكل'},
      // 6/24 - الأربعاء (مشترك)
      {'subject': 'اللغة العربية', 'day': 'الأربعاء', 'date': [2026, 6, 24], 'branch': 'الكل'},
      // 6/28 - الأحد
      {'subject': 'الكيمياء', 'day': 'الأحد', 'date': [2026, 6, 28], 'branch': 'علمي'},
      {'subject': 'الاقتصاد', 'day': 'الأحد', 'date': [2026, 6, 28], 'branch': 'أدبي'},
      // 7/1 - الأربعاء (مشترك)
      {'subject': 'اللغة الإنكليزية', 'day': 'الأربعاء', 'date': [2026, 7, 1], 'branch': 'الكل'},
      // 7/5 - الأحد
      {'subject': 'الفيزياء', 'day': 'الأحد', 'date': [2026, 7, 5], 'branch': 'علمي'},
      {'subject': 'الجغرافيا', 'day': 'الأحد', 'date': [2026, 7, 5], 'branch': 'أدبي'},
      // 7/8 - الأربعاء (مشترك)
      {'subject': 'التركماني/السرياني/المسيحي', 'day': 'الأربعاء', 'date': [2026, 7, 8], 'branch': 'الكل'},
    ];
    for (final e in exams) {
      final d = e['date'] as List<int>;
      final examDate = DateTime(d[0], d[1], d[2], 7, 30);
      await _db.collection('examSchedule').add({
        'subject': e['subject'],
        'dayName': e['day'],
        'branch': e['branch'],
        'examDate': Timestamp.fromDate(examDate),
      });
    }
  }

  // ===== الإشعارات =====

  /// إشعارات المستخدم الحالي (مرتبة بالأحدث)
  static Stream<List<Map<String, dynamic>>> myNotifications() {
    final user = AuthService.currentUser;
    if (user == null) return const Stream.empty();
    return _db.collection('users').doc(user.uid).collection('notifications')
        .snapshots().map((s) {
          final list = s.docs.map((d) => {'id': d.id, ...d.data()}).toList();
          list.sort((a, b) {
            final ta = a['createdAt'] as Timestamp?;
            final tb = b['createdAt'] as Timestamp?;
            if (ta == null) return 1;
            if (tb == null) return -1;
            return tb.compareTo(ta); // الأحدث أول
          });
          return list;
        });
  }

  /// عدد الإشعارات غير المقروءة
  static Stream<int> unreadCount() {
    final user = AuthService.currentUser;
    if (user == null) return const Stream.empty();
    return _db.collection('users').doc(user.uid).collection('notifications')
        .snapshots().map((s) => s.docs.where((d) => d.data()['read'] != true).length);
  }

  /// تعليم إشعار كمقروء
  static Future<void> markNotifRead(String notifId) async {
    final user = AuthService.currentUser;
    if (user == null) return;
    await _db.collection('users').doc(user.uid).collection('notifications')
        .doc(notifId).update({'read': true});
  }

  /// تعليم الكل كمقروء
  static Future<void> markAllNotifsRead() async {
    final user = AuthService.currentUser;
    if (user == null) return;
    final snap = await _db.collection('users').doc(user.uid).collection('notifications').get();
    for (final d in snap.docs) {
      if (d.data()['read'] != true) {
        await d.reference.update({'read': true});
      }
    }
  }
}
