import nodemailer, { Transporter } from 'nodemailer';
import { env } from '../../config/env';
import { logger } from '../../config/logger';

let cachedTransporter: Transporter | null = null;
let cachedTransportKey = '';

function readEnv(key: string, fallback: string): string {
  const raw = process.env[key];
  return (raw !== undefined ? raw : fallback).trim();
}

export function isEmailOtpConfigured(): boolean {
  const nodeEnv = process.env.NODE_ENV ?? env.NODE_ENV;
  if (nodeEnv === 'test' && process.env.EMAIL_TEST_ENABLE !== 'true') {
    return false;
  }
  const user = readEnv('SMTP_USER', env.SMTP_USER);
  const pass = readEnv('SMTP_PASS', env.SMTP_PASS).replace(/\s+/g, '');
  return Boolean(user && pass);
}

function getTransporter(): Transporter {
  const host = readEnv('SMTP_HOST', env.SMTP_HOST) || 'smtp.gmail.com';
  const port = Number(readEnv('SMTP_PORT', String(env.SMTP_PORT))) || 465;
  const user = readEnv('SMTP_USER', env.SMTP_USER);
  const pass = readEnv('SMTP_PASS', env.SMTP_PASS).replace(/\s+/g, '');
  const key = `${host}:${port}:${user}:${pass}`;

  if (!cachedTransporter || cachedTransportKey !== key) {
    cachedTransportKey = key;
    cachedTransporter = nodemailer.createTransport({
      host,
      port,
      secure: port === 465,
      auth: { user, pass },
    });
  }
  return cachedTransporter;
}

export async function sendOtpEmail(
  toEmail: string,
  code: string,
  purpose: 'verify_account' | 'reset_password'
): Promise<boolean> {
  if (!isEmailOtpConfigured() || !toEmail.trim()) {
    return false;
  }

  const from = readEnv('SMTP_FROM', env.SMTP_FROM) || readEnv('SMTP_USER', env.SMTP_USER);
  const isReset = purpose === 'reset_password';
  const subject = isReset
    ? 'San3a (صنعة) — Password Reset Code'
    : 'San3a (صنعة) — Account Verification Code';
  const titleAr = isReset ? 'إعادة تعيين كلمة المرور' : 'تأكيد حسابك في تطبيق صنعة';
  const titleEn = isReset ? 'Password Reset Verification' : 'Verify Your San3a Account';

  const html = `
    <div style="font-family: Arial, sans-serif; max-width: 480px; margin: auto; padding: 24px; border: 1px solid #e2e8f0; border-radius: 12px; background: #ffffff;">
      <h2 style="color: #0b2921; margin: 0 0 8px;">${titleEn}</h2>
      <h3 style="color: #0f766e; margin: 0 0 16px; direction: rtl;">${titleAr}</h3>
      <p style="color: #334155; font-size: 14px; line-height: 1.6;">
        Use the following 4-digit code to complete your request (valid for 5 minutes):<br/>
        استخدم الكود التالي لتفعيل حسابك (صالح لمدة 5 دقائق):
      </p>
      <div style="margin: 20px 0; padding: 14px; text-align: center; font-size: 32px; font-weight: bold; letter-spacing: 8px; color: #052e20; background: #ecfdf5; border: 1px dashed #10b981; border-radius: 10px;">
        ${code}
      </div>
      <p style="color: #64748b; font-size: 12px;">
        If you didn't request this code, you can safely ignore this email.
      </p>
    </div>
  `;

  try {
    await getTransporter().sendMail({
      from,
      to: toEmail.trim(),
      subject,
      text: `Your San3a verification code is: ${code} (valid for 5 minutes).`,
      html,
    });
    logger.info({ toEmail: toEmail.trim(), purpose }, 'OTP email sent');
    return true;
  } catch (err) {
    logger.error({ err, toEmail, purpose }, 'Failed to send OTP email');
    return false;
  }
}

export async function sendAccountConfirmedEmail(
  toEmail: string,
  firstName?: string | null
): Promise<boolean> {
  if (!isEmailOtpConfigured() || !toEmail.trim()) {
    return false;
  }

  const from = readEnv('SMTP_FROM', env.SMTP_FROM) || readEnv('SMTP_USER', env.SMTP_USER);
  const name = firstName?.trim() || '';
  const arGreeting = name ? `أهلاً ${name} في تطبيق صنعة (SAN3A) ✅` : 'أهلاً بك في تطبيق صنعة (SAN3A) ✅';
  const enGreeting = name ? `Welcome ${name} to SAN3A!` : 'Welcome to SAN3A!';

  const html = `
    <div style="font-family: Arial, sans-serif; max-width: 480px; margin: auto; padding: 24px; border: 1px solid #d1fae5; border-radius: 12px; background: #ffffff;">
      <h2 style="color: #052e20; margin: 0 0 8px;">${enGreeting}</h2>
      <h3 style="color: #0f766e; margin: 0 0 16px; direction: rtl;">${arGreeting}</h3>
      <p style="color: #334155; font-size: 14px; line-height: 1.7; direction: rtl;">
        تم تأكيد وتفعيل حسابك بنجاح! يمكنك الآن حجز الصنايعية أو استخدام التقدير الذكي ومتابعة طلباتك بسهولة.
      </p>
      <p style="color: #475569; font-size: 13px; line-height: 1.6;">
        Your account is now verified and active. You can now book trusted craftsmen and track your orders.
      </p>
    </div>
  `;

  try {
    await getTransporter().sendMail({
      from,
      to: toEmail.trim(),
      subject: 'San3a (صنعة) — Account Verified Successfully',
      text: 'Your SAN3A account has been verified and activated successfully.',
      html,
    });
    logger.info({ toEmail: toEmail.trim() }, 'Account confirmation email sent');
    return true;
  } catch (err) {
    logger.error({ err, toEmail }, 'Failed to send confirmation email');
    return false;
  }
}
