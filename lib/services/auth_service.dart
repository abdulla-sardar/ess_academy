import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'storage_service.dart';

/// نتيجة الدخول بكوكل
/// - error == null && needsProfile == false  → دخول ناجح ومكتمل
/// - error == null && needsProfile == true    → مستخدم جديد، يحتاج يكمل بياناته
/// - error == '_CANCELED_'                     → المستخدم لغى (نتجاهله)
/// - error != null                             → رسالة خطأ نعرضها
class GoogleAuthResult {
  final String? error;
  final bool needsProfile;
  final String role;
  const GoogleAuthResult({this.error, this.needsProfile = false, this.role = 'student'});
}

/// خدمة المصادقة - تسجيل الدخول/الحساب الحقيقي عبر Firebase
class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;

  /// تسجيل حساب جديد (طالب أو مدرس)
  /// يرجّع null إذا نجح، أو رسالة الخطأ إذا فشل
  static Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String role, // 'student' or 'teacher'
    Map<String, dynamic>? extraData,
  }) async {
    try {
      // 1) إنشاء حساب بالمصادقة
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;

      // 2) تحديث الاسم
      await cred.user!.updateDisplayName(name);

      // 3) حفظ البيانات بـ Firestore
      final data = <String, dynamic>{
        'uid': uid,
        'name': name,
        'email': email.trim(),
        'role': role,
        'points': 0,
        'createdAt': FieldValue.serverTimestamp(),
        // المدرس يحتاج موافقة الأدمن
        'approved': role == 'teacher' ? false : true,
        ...?extraData,
      };
      await _db.collection('users').doc(uid).set(data);

      // 4) حفظ محلياً
      await _saveLocal(uid, name, email.trim(), role);
      return null;
    } on FirebaseAuthException catch (e) {
      return _authError(e);
    } catch (e) {
      return 'صار خطأ غير متوقع، حاول مرة ثانية';
    }
  }

  /// تسجيل الدخول
  static Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;

      // جلب بيانات المستخدم من Firestore
      final doc = await _db.collection('users').doc(uid).get();
      if (!doc.exists) {
        return 'ما لقينا بيانات حسابك';
      }
      final data = doc.data()!;
      final role = data['role'] as String? ?? 'student';

      // تحقق من موافقة المدرس
      if (role == 'teacher' && data['approved'] != true) {
        await _auth.signOut();
        return 'حسابك كمدرس ينتظر موافقة الإدارة';
      }

      await _saveLocal(uid, data['name'] ?? '', email.trim(), role);
      await StorageService.setUserAvatar(data['avatar'] ?? '');
      return null;
    } on FirebaseAuthException catch (e) {
      return _authError(e);
    } catch (e) {
      return 'صار خطأ غير متوقع، حاول مرة ثانية';
    }
  }

  // ───────────────────────────── Google Sign-In ─────────────────────────────

  /// تسجيل الدخول بحساب كوكل
  static Future<GoogleAuthResult> signInWithGoogle() async {
    try {
      // 1) يفتح نافذة اختيار حساب كوكل
      final GoogleSignInAccount googleUser =
          await GoogleSignIn.instance.authenticate();

      // 2) ياخذ التوكن (idToken كافي لـ Firebase)
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      // 3) يحوّله لاعتماد Firebase
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // 4) يسجّل الدخول بـ Firebase
      final cred = await _auth.signInWithCredential(credential);
      final user = cred.user!;
      final uid = user.uid;

      // 5) نفحص إذا عنده بيانات بـ Firestore
      final doc = await _db.collection('users').doc(uid).get();

      if (doc.exists) {
        // مستخدم راجع — نكمل دخول عادي حسب دوره
        final data = doc.data()!;
        final role = data['role'] as String? ?? 'student';

        if (role == 'teacher' && data['approved'] != true) {
          await _auth.signOut();
          return const GoogleAuthResult(error: 'حسابك كمدرس ينتظر موافقة الإدارة');
        }

        await _saveLocal(uid, data['name'] ?? user.displayName ?? '',
            user.email ?? '', role);
        await StorageService.setUserAvatar(
            (data['avatar'] as String?)?.isNotEmpty == true
                ? data['avatar']
                : (user.photoURL ?? ''));
        return GoogleAuthResult(role: role, needsProfile: false);
      } else {
        // مستخدم جديد — يحتاج يكمل بياناته (فرع/مدرسة/مدينة...)
        // ما نحفظ تسجيل الدخول محلياً لحد ما يكمل البيانات
        return const GoogleAuthResult(needsProfile: true, role: 'student');
      }
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const GoogleAuthResult(error: '_CANCELED_');
      }
      return GoogleAuthResult(error: 'فشل الدخول بكوكل (${e.code.name})');
    } on FirebaseAuthException catch (e) {
      return GoogleAuthResult(error: _authError(e));
    } catch (e) {
      return const GoogleAuthResult(error: 'صار خطأ غير متوقع بالدخول بكوكل');
    }
  }

  /// إكمال بيانات الطالب بعد الدخول بكوكل (للمستخدم الجديد)
  static Future<String?> completeGoogleProfile({
    required String name,
    required Map<String, dynamic> extraData,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'انتهت الجلسة، سجّل دخول مرة ثانية';
      final uid = user.uid;

      await user.updateDisplayName(name);

      final data = <String, dynamic>{
        'uid': uid,
        'name': name,
        'email': user.email ?? '',
        'role': 'student',
        'points': 0,
        'approved': true,
        'avatar': user.photoURL ?? '',
        'provider': 'google',
        'createdAt': FieldValue.serverTimestamp(),
        ...extraData,
      };
      await _db.collection('users').doc(uid).set(data);

      await _saveLocal(uid, name, user.email ?? '', 'student');
      await StorageService.setUserAvatar(user.photoURL ?? '');
      return null;
    } catch (e) {
      return 'صار خطأ بحفظ البيانات، حاول مرة ثانية';
    }
  }

  // ───────────────────────────────────────────────────────────────────────────

  /// تغيير كلمة المرور (يعيد المصادقة أول للأمان)
  static Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null || user.email == null) {
        return 'انتهت الجلسة، سجّل دخول مرة ثانية';
      }
      // إعادة المصادقة بكلمة المرور الحالية
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(cred);
      // تغيير كلمة المرور
      await user.updatePassword(newPassword);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        return 'كلمة المرور الحالية غلط';
      }
      return _authError(e);
    } catch (e) {
      return 'صار خطأ، حاول مرة ثانية';
    }
  }

  /// إرسال رابط استعادة كلمة المرور (عبر دالة مخصصة ترسل إيميل مصمّم من admin@esskrd.com)
  static Future<String?> resetPassword(String email) async {
    try {
      final callable =
          FirebaseFunctions.instanceFor(region: 'europe-west1')
              .httpsCallable('sendPasswordReset');
      await callable.call(<String, dynamic>{'email': email.trim()});
      return null;
    } on FirebaseFunctionsException catch (e) {
      return e.message ?? 'صار خطأ، حاول مرة ثانية';
    } catch (e) {
      return 'صار خطأ، حاول مرة ثانية';
    }
  }

  /// تسجيل الخروج
  static Future<void> logout() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    await _auth.signOut();
    await StorageService.clearAll();
  }

  /// جلب دور المستخدم الحالي من Firestore
  static Future<String?> getUserRole() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _db.collection('users').doc(user.uid).get();
    return doc.data()?['role'] as String?;
  }

  static Future<void> _saveLocal(String uid, String name, String email, String role) async {
    await StorageService.setLoggedIn(true);
    await StorageService.setUserId(uid);
    await StorageService.setUserName(name);
    await StorageService.setUserEmail(email);
    await StorageService.setUserRole(role);
  }

  /// ترجمة أخطاء Firebase للعربي
  static String _authError(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'كلمة المرور ضعيفة (على الأقل 6 أحرف)';
      case 'email-already-in-use':
        return 'هذا الإيميل مستخدم من قبل';
      case 'invalid-email':
        return 'الإيميل غير صحيح';
      case 'user-not-found':
        return 'ما لقينا حساب بهذا الإيميل';
      case 'wrong-password':
      case 'invalid-credential':
        return 'الإيميل أو كلمة المرور غلط';
      case 'account-exists-with-different-credential':
        return 'هذا الإيميل مسجّل بطريقة دخول ثانية';
      case 'user-disabled':
        return 'هذا الحساب موقوف';
      case 'too-many-requests':
        return 'محاولات كثيرة، انتظر شوية وحاول بعدين';
      case 'network-request-failed':
        return 'تأكد من اتصالك بالإنترنت';
      default:
        return 'صار خطأ: ${e.message ?? e.code}';
    }
  }
}
