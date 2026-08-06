const {onDocumentCreated, onDocumentUpdated} = require("firebase-functions/v2/firestore");
const {initializeApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
const {getMessaging} = require("firebase-admin/messaging");

initializeApp();
const db = getFirestore();

const {FieldValue} = require("firebase-admin/firestore");

/** حفظ إشعار في Firestore تحت المستخدم */
async function saveNotif(uid, title, body) {
  try {
    await db.collection("users").doc(uid).collection("notifications").add({
      title: title,
      body: body,
      read: false,
      createdAt: FieldValue.serverTimestamp(),
    });
  } catch (e) {
    console.error("saveNotif error:", e);
  }
}

/** إرسال إشعار لمستخدم واحد عبر التوكن */
async function sendToUser(uid, title, body) {
  await saveNotif(uid, title, body);
  try {
    const userDoc = await db.collection("users").doc(uid).get();
    const token = userDoc.data()?.fcmToken;
    if (!token) return;
    await getMessaging().send({
      token: token,
      notification: {title: title, body: body},
      android: {priority: "high"},
    });
  } catch (e) {
    console.error("sendToUser error:", e);
  }
}

/** إرسال إشعار لعدة مستخدمين */
async function sendToMany(uids, title, body) {
  const tokens = [];
  for (const uid of uids) {
    await saveNotif(uid, title, body);
    const userDoc = await db.collection("users").doc(uid).get();
    const token = userDoc.data()?.fcmToken;
    if (token) tokens.push(token);
  }
  if (tokens.length === 0) return;
  await getMessaging().sendEachForMulticast({
    tokens: tokens,
    notification: {title: title, body: body},
    android: {priority: "high"},
  });
}

// 1) محتوى جديد بكورس عادي → إشعار لطلاب الكورس المنضمين
exports.onCourseItem = onDocumentCreated(
    "courses/{courseId}/sections/{sectionId}/items/{itemId}",
    async (event) => {
      const item = event.data.data();
      const courseId = event.params.courseId;
      const courseDoc = await db.collection("courses").doc(courseId).get();
      const course = courseDoc.data();
      if (!course) return;

      const typeLabel = item.type === "quiz" ? "اختبار جديد" :
        item.type === "pdf" ? "ملف جديد" : "محاضرة جديدة";

      // طلاب منضمين للكورس
      const membersSnap = await db.collection("courses").doc(courseId)
          .collection("members").get();
      const uids = membersSnap.docs.map((d) => d.id);
      await sendToMany(uids, `${typeLabel} - ${course.subject}`,
          `${course.teacherName}: ${item.title}`);
    });

// 2) طلب انضمام جديد لصف داخلي → إشعار للأستاذ
exports.onJoinRequest = onDocumentCreated(
    "privateClasses/{classId}/members/{uid}",
    async (event) => {
      const member = event.data.data();
      const classId = event.params.classId;
      const classDoc = await db.collection("privateClasses").doc(classId).get();
      const cls = classDoc.data();
      if (!cls) return;
      await sendToUser(cls.teacherId, "طلب انضمام جديد",
          `${member.name} يريد الانضمام إلى ${cls.title}`);
    });

// 3) موافقة الأستاذ على طالب → إشعار للطالب
exports.onMemberApproved = onDocumentUpdated(
    "privateClasses/{classId}/members/{uid}",
    async (event) => {
      const before = event.data.before.data();
      const after = event.data.after.data();
      if (before.status === "pending" && after.status === "approved") {
        const classId = event.params.classId;
        const classDoc = await db.collection("privateClasses").doc(classId).get();
        const cls = classDoc.data();
        await sendToUser(event.params.uid, "تمت الموافقة! ✅",
            `صار بإمكانك دخول صف ${cls?.title || ""}`);
      }
    });

// 4) محتوى جديد بصف داخلي → إشعار للأعضاء المعتمدين
exports.onPrivateItem = onDocumentCreated(
    "privateClasses/{classId}/sections/{sectionId}/items/{itemId}",
    async (event) => {
      const item = event.data.data();
      const classId = event.params.classId;
      const classDoc = await db.collection("privateClasses").doc(classId).get();
      const cls = classDoc.data();
      if (!cls) return;

      const typeLabel = item.type === "quiz" ? "اختبار جديد" :
        item.type === "pdf" ? "ملف جديد" : "محاضرة جديدة";

      const membersSnap = await db.collection("privateClasses").doc(classId)
          .collection("members").where("status", "==", "approved").get();
      const uids = membersSnap.docs.map((d) => d.id);
      await sendToMany(uids, `${typeLabel} - ${cls.title}`, item.title);
    });

// 5) موافقة الأدمن على صف داخلي → إشعار للأستاذ
exports.onClassApproved = onDocumentUpdated(
    "privateClasses/{classId}",
    async (event) => {
      const before = event.data.before.data();
      const after = event.data.after.data();
      if (before.approved === false && after.approved === true) {
        await sendToUser(after.teacherId, "تم اعتماد صفك ✅",
            `صف "${after.title}" صار فعّال. الكود: ${after.code}`);
      }
    });

// 6) موافقة الأدمن على مدرس → إشعار للمدرس
exports.onTeacherApproved = onDocumentUpdated(
    "users/{uid}",
    async (event) => {
      const before = event.data.before.data();
      const after = event.data.after.data();
      if (after.role === "teacher" &&
          before.approved === false && after.approved === true) {
        await sendToUser(event.params.uid, "تم اعتماد حسابك ✅",
            "صار بإمكانك تسجيل الدخول وإدارة كورساتك");
      }
    });

// 7) إعلان عام من الأدمن → إشعار لكل المستخدمين
exports.onBroadcast = onDocumentCreated(
    "broadcasts/{id}",
    async (event) => {
      const data = event.data.data();
      const title = data.title || "إعلان";
      const body = data.body || "";

      // اجمع كل التوكنات + احفظ الإشعار لكل مستخدم
      const usersSnap = await db.collection("users").get();
      const tokens = [];
      const saves = [];
      usersSnap.forEach((doc) => {
        saves.push(saveNotif(doc.id, title, body));
        const t = doc.data().fcmToken;
        if (t) tokens.push(t);
      });
      await Promise.all(saves);
      if (tokens.length === 0) return;

      // أرسل على دفعات (500 كحد أقصى لكل طلب)
      for (let i = 0; i < tokens.length; i += 500) {
        const batch = tokens.slice(i, i + 500);
        await getMessaging().sendEachForMulticast({
          tokens: batch,
          notification: {title: title, body: body},
          android: {priority: "high"},
        });
      }
    });



const nodemailer = require("nodemailer");
const {onCall, HttpsError} = require("firebase-functions/v2/https");
const {defineSecret} = require("firebase-functions/params");
const {getAuth} = require("firebase-admin/auth");

// كلمة مرور البريد تنحفظ كـ Secret (مو بالكود) — نضبطها بالأمر:
//   firebase functions:secrets:set SMTP_PASS
const SMTP_PASS = defineSecret("SMTP_PASS");

// مفتاح Anthropic (Claude) — يُحفظ كـ Secret (مو بالكود):
//   firebase functions:secrets:set ANTHROPIC_KEY
const ANTHROPIC_KEY = defineSecret("ANTHROPIC_KEY");

/** أقرب امتحان وزاري قادم لفرع الطالب (يرجّع {subject, daysLeft} أو null) */
async function nextExamFor(branch) {
  try {
    const snap = await db.collection("examSchedule").get();
    const now = Date.now();
    let best = null;
    snap.forEach((doc) => {
      const e = doc.data();
      const b = (e.branch || "الكل");
      if (b !== "الكل" && branch && b !== branch) return;
      const t = e.examDate && e.examDate.toMillis ? e.examDate.toMillis() : null;
      if (t == null || t < now) return;
      if (!best || t < best.t) best = {t: t, subject: e.subject || ""};
    });
    if (!best) return null;
    const daysLeft = Math.ceil((best.t - now) / (1000 * 60 * 60 * 24));
    return {subject: best.subject, daysLeft: daysLeft};
  } catch (e) {
    return null;
  }
}

/**
 * رسالة تحفيزية ذكية يومية — يولّدها Claude حسب حالة الطالب.
 * تُنادى من التطبيق مرة باليوم (التطبيق يخزّنها ويعيد استعمالها).
 * data: { name, streak, level, levelTitle, weakSubject, branch }
 */
exports.aiMotivation = onCall(
    {secrets: [ANTHROPIC_KEY], region: "europe-west1"},
    async (request) => {
      const d = request.data || {};
      const name = String(d.name || "").trim();
      const streak = Number(d.streak || 0);
      const level = Number(d.level || 1);
      const levelTitle = String(d.levelTitle || "");
      const weakSubject = String(d.weakSubject || "").trim();
      const branch = String(d.branch || "").trim();

      const exam = await nextExamFor(branch);

      // نبني سياق الطالب للموديل
      const facts = [];
      if (name) facts.push(`اسم الطالب: ${name}`);
      facts.push(`سلسلة الأيام المتتالية: ${streak}`);
      facts.push(`المستوى: ${level} (${levelTitle})`);
      if (weakSubject) facts.push(`أضعف مادة: ${weakSubject}`);
      if (exam) facts.push(`أقرب امتحان وزاري: ${exam.subject} بعد ${exam.daysLeft} يوم`);

      const system =
        "أنت مدرب تحفيزي لطلاب الصف السادس الإعدادي (البكالوريا/الوزاري) في إقليم كوردستان العراق. " +
        "مهمتك: تكتب رسالة تحفيزية واحدة قصيرة (جملة أو جملتين، أقل من 25 كلمة) باللهجة العراقية العامية الودودة. " +
        "خاطب الطالب باسمه إذا توفّر. استعمل المعطيات لتخصيص الرسالة (السلسلة، الامتحان القريب، المادة الضعيفة). " +
        "يمكن تستعمل إيموجي واحد. لا تكتب مقدمات ولا علامات اقتباس — اطبع نص الرسالة فقط.";

      const userMsg = "معطيات الطالب:\n" + facts.join("\n") +
        "\n\nاكتب رسالة تحفيزية واحدة مناسبة لحالته اليوم.";

      try {
        const resp = await fetch("https://api.anthropic.com/v1/messages", {
          method: "POST",
          headers: {
            "content-type": "application/json",
            "x-api-key": ANTHROPIC_KEY.value(),
            "anthropic-version": "2023-06-01",
          },
          body: JSON.stringify({
            model: "claude-haiku-4-5",
            max_tokens: 150,
            system: system,
            messages: [{role: "user", content: userMsg}],
          }),
        });
        if (!resp.ok) {
          console.error("anthropic error:", resp.status, await resp.text());
          throw new HttpsError("internal", "تعذّر توليد الرسالة");
        }
        const json = await resp.json();
        const text = (json.content || [])
            .filter((b) => b.type === "text")
            .map((b) => b.text)
            .join("")
            .trim();
        return {message: text};
      } catch (e) {
        console.error("aiMotivation error:", e);
        throw new HttpsError("internal", "تعذّر توليد الرسالة");
      }
    });

const SMTP_HOST = "smtp.hostinger.com";
const SMTP_PORT = 465;
const SMTP_USER = "admin@esskrd.com";
const MAIL_FROM = "\"ESS Academy\" <admin@esskrd.com>";

/** قالب رسالة إعادة تعيين كلمة المرور (HTML) */
function resetEmailHtml(link) {
  return `
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#F0F3F7;margin:0;padding:24px 0;font-family:Tahoma,Arial,sans-serif;">
  <tr><td align="center">
    <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:560px;background:#ffffff;border-radius:20px;overflow:hidden;">
      <tr><td style="background:linear-gradient(135deg,#7C3AED 0%,#EC4899 100%);padding:36px 24px;text-align:center;">
        <img src="https://firebasestorage.googleapis.com/v0/b/ess-academy.firebasestorage.app/o/Esslogo.jpg?alt=media&token=5af69991-5149-4d71-a108-7d4d72644c42" alt="ESS Academy" width="72" height="72" style="display:inline-block;width:72px;height:72px;border-radius:18px;background:#ffffff;padding:6px;object-fit:contain;">
        <h1 style="margin:16px 0 4px;color:#ffffff;font-size:22px;font-weight:bold;">ESS Academy</h1>
        <p style="margin:0;color:rgba(255,255,255,0.85);font-size:13px;">إقليم كوردستان · Kurdistan Region</p>
      </td></tr>
      <tr><td dir="rtl" style="padding:32px 32px 8px;text-align:right;">
        <h2 style="margin:0 0 14px;color:#1A1A2E;font-size:19px;">إعادة تعيين كلمة المرور</h2>
        <p style="margin:0 0 14px;color:#4B5563;font-size:15px;line-height:1.9;">مرحباً 👋<br>وصلنا طلب لإعادة تعيين كلمة المرور لحسابك في <strong>ESS Academy</strong>. اضغط على الزر أدناه لاختيار كلمة مرور جديدة.</p>
      </td></tr>
      <tr><td style="padding:14px 32px 8px;text-align:center;">
        <a href="${link}" style="display:inline-block;background:linear-gradient(135deg,#7C3AED 0%,#EC4899 100%);color:#ffffff;text-decoration:none;font-size:16px;font-weight:bold;padding:15px 42px;border-radius:14px;">إعادة تعيين كلمة المرور · Reset Password</a>
      </td></tr>
      <tr><td dir="rtl" style="padding:8px 32px 0;text-align:right;">
        <p style="margin:0 0 18px;color:#9CA3AF;font-size:12px;line-height:1.8;">إذا ما طلبت هذا، تجاهل الرسالة وكلمة مرورك تبقى آمنة.</p>
        <hr style="border:none;border-top:1px solid #EDE9FE;margin:8px 0 18px;">
      </td></tr>
      <tr><td dir="ltr" style="padding:0 32px 8px;text-align:left;">
        <h2 style="margin:0 0 14px;color:#1A1A2E;font-size:18px;">Reset your password</h2>
        <p style="margin:0 0 14px;color:#4B5563;font-size:14px;line-height:1.8;">Hello 👋<br>We received a request to reset the password for your <strong>ESS Academy</strong> account. Click the button above to choose a new password.</p>
        <p style="margin:0 0 6px;color:#9CA3AF;font-size:12px;line-height:1.7;">If you didn't request this, you can safely ignore this email.</p>
      </td></tr>
      <tr><td style="background:#1A1A2E;padding:22px 24px;text-align:center;">
        <p style="margin:0 0 4px;color:#ffffff;font-size:14px;font-weight:bold;">ESS Academy</p>
        <p style="margin:0 0 2px;color:rgba(255,255,255,0.6);font-size:12px;">Elegant Senior Students</p>
        <p style="margin:0;color:rgba(255,255,255,0.45);font-size:11px;">© 2026 ESS Academy · esskrd.com</p>
      </td></tr>
    </table>
  </td></tr>
</table>`;
}

/** دالة تُنادى من التطبيق لإرسال إيميل استعادة كلمة المرور المصمّم */
exports.sendPasswordReset = onCall({secrets: [SMTP_PASS], region: "europe-west1"}, async (request) => {
  const email = String((request.data && request.data.email) || "").trim();
  if (!email) {
    throw new HttpsError("invalid-argument", "الإيميل مطلوب");
  }

  // 1) توليد رابط إعادة التعيين الآمن من Firebase Admin
  let link;
  try {
    link = await getAuth().generatePasswordResetLink(email);
  } catch (e) {
    // لو الإيميل مو مسجّل — نرجّع نجاح بدون فضح وجوده (للخصوصية)
    if (e.code === "auth/user-not-found") {
      console.log("reset requested for non-existent email");
      return {ok: true};
    }
    console.error("generatePasswordResetLink error:", e);
    throw new HttpsError("internal", "صار خطأ، حاول مرة ثانية");
  }

  // 2) إرسال الإيميل المصمّم عبر SMTP مال Hostinger
  try {
    const transporter = nodemailer.createTransport({
      host: SMTP_HOST,
      port: SMTP_PORT,
      secure: true, // SSL على المنفذ 465
      auth: {user: SMTP_USER, pass: SMTP_PASS.value()},
    });

    await transporter.sendMail({
      from: MAIL_FROM,
      to: email,
      subject: "إعادة تعيين كلمة المرور · ESS Academy",
      html: resetEmailHtml(link),
    });

    return {ok: true};
  } catch (e) {
    console.error("sendMail error:", e);
    throw new HttpsError("internal", "تعذّر إرسال الإيميل، حاول مرة ثانية");
  }
});
