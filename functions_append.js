

const nodemailer = require("nodemailer");
const {onCall, HttpsError} = require("firebase-functions/v2/https");
const {defineSecret} = require("firebase-functions/params");
const {getAuth} = require("firebase-admin/auth");

// كلمة مرور البريد تنحفظ كـ Secret (مو بالكود) — نضبطها بالأمر:
//   firebase functions:secrets:set SMTP_PASS
const SMTP_PASS = defineSecret("SMTP_PASS");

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
        <div style="width:64px;height:64px;background:rgba(255,255,255,0.18);border-radius:18px;display:inline-block;line-height:64px;font-size:26px;font-weight:bold;color:#ffffff;">ESS</div>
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
