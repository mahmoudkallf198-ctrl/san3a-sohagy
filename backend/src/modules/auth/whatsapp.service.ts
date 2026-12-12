import { env } from '../../config/env';
import { logger } from '../../config/logger';

export type WhatsappProviderType = 'auto' | 'meta' | 'twilio' | 'webhook' | 'disabled';
export type WhatsappOtpPurpose = 'verify_account' | 'reset_password';

interface WhatsappRuntimeConfig {
  provider: WhatsappProviderType;
  metaAccessToken: string;
  metaPhoneNumberId: string;
  metaApiVersion: string;
  metaTemplateName: string;
  metaTemplateLang: string;
  twilioAccountSid: string;
  twilioAuthToken: string;
  twilioWhatsappFrom: string;
  webhookUrl: string;
  webhookToken: string;
  sendConfirmation: boolean;
}

function readStr(key: string, fallback: string): string {
  const raw = process.env[key];
  return (raw !== undefined ? raw : fallback).trim();
}

function getRuntimeConfig(): WhatsappRuntimeConfig {
  const rawProv = readStr('WHATSAPP_PROVIDER', env.WHATSAPP_PROVIDER).toLowerCase();
  const provider: WhatsappProviderType =
    rawProv === 'meta' ||
    rawProv === 'twilio' ||
    rawProv === 'webhook' ||
    rawProv === 'disabled'
      ? rawProv
      : 'auto';

  const sendConfRaw = process.env.WHATSAPP_SEND_CONFIRMATION;
  const sendConfirmation =
    sendConfRaw !== undefined ? sendConfRaw !== 'false' : env.WHATSAPP_SEND_CONFIRMATION;

  return {
    provider,
    metaAccessToken: readStr('WHATSAPP_ACCESS_TOKEN', env.WHATSAPP_ACCESS_TOKEN),
    metaPhoneNumberId: readStr('WHATSAPP_PHONE_NUMBER_ID', env.WHATSAPP_PHONE_NUMBER_ID),
    metaApiVersion: readStr('WHATSAPP_API_VERSION', env.WHATSAPP_API_VERSION) || 'v21.0',
    metaTemplateName: readStr('WHATSAPP_TEMPLATE_NAME', env.WHATSAPP_TEMPLATE_NAME),
    metaTemplateLang: readStr('WHATSAPP_TEMPLATE_LANG', env.WHATSAPP_TEMPLATE_LANG) || 'ar',
    twilioAccountSid: readStr('TWILIO_ACCOUNT_SID', env.TWILIO_ACCOUNT_SID),
    twilioAuthToken: readStr('TWILIO_AUTH_TOKEN', env.TWILIO_AUTH_TOKEN),
    twilioWhatsappFrom: readStr('TWILIO_WHATSAPP_FROM', env.TWILIO_WHATSAPP_FROM),
    webhookUrl: readStr('WHATSAPP_WEBHOOK_URL', env.WHATSAPP_WEBHOOK_URL),
    webhookToken: readStr('WHATSAPP_WEBHOOK_TOKEN', env.WHATSAPP_WEBHOOK_TOKEN),
    sendConfirmation,
  };
}

export function resolveActiveWhatsappDriver(): 'meta' | 'twilio' | 'webhook' | null {
  const nodeEnv = process.env.NODE_ENV ?? env.NODE_ENV;
  if (nodeEnv === 'test' && process.env.WHATSAPP_TEST_ENABLE !== 'true') {
    return null;
  }

  const cfg = getRuntimeConfig();
  if (cfg.provider === 'disabled') return null;

  const hasMeta = Boolean(cfg.metaAccessToken && cfg.metaPhoneNumberId);
  const hasTwilio = Boolean(
    cfg.twilioAccountSid && cfg.twilioAuthToken && cfg.twilioWhatsappFrom
  );
  const hasWebhook = Boolean(cfg.webhookUrl);

  if (cfg.provider === 'meta') return hasMeta ? 'meta' : null;
  if (cfg.provider === 'twilio') return hasTwilio ? 'twilio' : null;
  if (cfg.provider === 'webhook') return hasWebhook ? 'webhook' : null;

  if (hasMeta) return 'meta';
  if (hasTwilio) return 'twilio';
  if (hasWebhook) return 'webhook';
  return null;
}

export function isWhatsappOtpConfigured(): boolean {
  return resolveActiveWhatsappDriver() !== null;
}

/**
 * Normalizes local Egyptian and international phone numbers to digits-only E.164
 * without `+` (e.g., `01064634660` -> `201064634660`, `+20 10...` -> `2010...`).
 */
export function normalizeWhatsappPhone(rawPhone?: string | null): string | null {
  if (!rawPhone) return null;
  const trimmed = rawPhone.trim();
  if (!trimmed || trimmed.includes('@')) return null;

  let digits = trimmed.replace(/^whatsapp:/i, '').replace(/\D+/g, '');
  if (!digits) return null;

  if (digits.startsWith('00')) {
    digits = digits.slice(2);
  }
  if (/^01[0125]\d{8}$/.test(digits)) {
    digits = `20${digits.slice(1)}`;
  } else if (/^1[0125]\d{8}$/.test(digits)) {
    digits = `20${digits}`;
  }
  if (digits.length < 10 || digits.length > 15) {
    return null;
  }
  return digits;
}

export function buildWhatsappOtpMessage(code: string, purpose: WhatsappOtpPurpose): {
  ar: string;
  en: string;
  combined: string;
} {
  const isReset = purpose === 'reset_password';
  const ar = isReset
    ? `تطبيق صنعة (SAN3A) 🔐\nرمز إعادة تعيين كلمة المرور هو: *${code}*\nصالح لمدة 5 دقائق. لا تشارك هذا الرمز مع أي شخص.`
    : `مرحباً بك في تطبيق صنعة (SAN3A) 🛠️\nرمز تأكيد حسابك هو: *${code}*\nصالح لمدة 5 دقائق. لا تشارك هذا الرمز مع أي شخص.`;

  const en = isReset
    ? `SAN3A Password Reset Code: *${code}* (valid for 5 minutes).`
    : `Your SAN3A verification code is: *${code}* (valid for 5 minutes).`;

  return {
    ar,
    en,
    combined: `${ar}\n\n${en}`,
  };
}

async function sendViaMeta(
  digitsPhone: string,
  code: string | null,
  bodyText: string
): Promise<boolean> {
  const cfg = getRuntimeConfig();
  const endpoint = `https://graph.facebook.com/${cfg.metaApiVersion}/${cfg.metaPhoneNumberId}/messages`;

  let payload: Record<string, unknown>;
  if (code && cfg.metaTemplateName) {
    payload = {
      messaging_product: 'whatsapp',
      recipient_type: 'individual',
      to: digitsPhone,
      type: 'template',
      template: {
        name: cfg.metaTemplateName,
        language: { code: cfg.metaTemplateLang },
        components: [
          {
            type: 'body',
            parameters: [{ type: 'text', text: code }],
          },
          {
            type: 'button',
            sub_type: 'url',
            index: '0',
            parameters: [{ type: 'text', text: code }],
          },
        ],
      },
    };
  } else {
    payload = {
      messaging_product: 'whatsapp',
      recipient_type: 'individual',
      to: digitsPhone,
      type: 'text',
      text: {
        preview_url: false,
        body: bodyText,
      },
    };
  }

  const res = await fetch(endpoint, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${cfg.metaAccessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(payload),
    signal: AbortSignal.timeout(8000),
  });

  if (!res.ok) {
    const errBody = await res.text().catch(() => '');
    logger.error({ status: res.status, errBody, to: digitsPhone }, 'Meta WhatsApp send failed');
    return false;
  }
  return true;
}

async function sendViaTwilio(digitsPhone: string, bodyText: string): Promise<boolean> {
  const cfg = getRuntimeConfig();
  const endpoint = `https://api.twilio.com/2010-04-01/Accounts/${cfg.twilioAccountSid}/Messages.json`;
  const fromValue = cfg.twilioWhatsappFrom.startsWith('whatsapp:')
    ? cfg.twilioWhatsappFrom
    : `whatsapp:${cfg.twilioWhatsappFrom}`;
  const toValue = `whatsapp:+${digitsPhone}`;
  const authHeader = Buffer.from(
    `${cfg.twilioAccountSid}:${cfg.twilioAuthToken}`
  ).toString('base64');

  const form = new URLSearchParams({
    From: fromValue,
    To: toValue,
    Body: bodyText,
  });

  const res = await fetch(endpoint, {
    method: 'POST',
    headers: {
      Authorization: `Basic ${authHeader}`,
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: form.toString(),
    signal: AbortSignal.timeout(8000),
  });

  if (!res.ok) {
    const errBody = await res.text().catch(() => '');
    logger.error({ status: res.status, errBody, to: digitsPhone }, 'Twilio WhatsApp send failed');
    return false;
  }
  return true;
}

async function sendViaWebhook(
  digitsPhone: string,
  bodyText: string,
  meta: {
    code?: string;
    purpose?: string;
    messageAr: string;
    messageEn: string;
  }
): Promise<boolean> {
  const cfg = getRuntimeConfig();
  const e164 = `+${digitsPhone}`;

  // Support URL-templated WhatsApp gateways (e.g. CallMeBot / custom GET webhooks)
  if (
    cfg.webhookUrl.includes('{phone}') ||
    cfg.webhookUrl.includes('{message}') ||
    cfg.webhookUrl.includes('{code}')
  ) {
    const interpolated = cfg.webhookUrl
      .replace(/\{phone\}/g, encodeURIComponent(e164))
      .replace(/\{phone_digits\}/g, encodeURIComponent(digitsPhone))
      .replace(/\{code\}/g, encodeURIComponent(meta.code ?? ''))
      .replace(/\{message\}/g, encodeURIComponent(bodyText));

    const res = await fetch(interpolated, {
      method: 'GET',
      headers: cfg.webhookToken
        ? { Authorization: `Bearer ${cfg.webhookToken}` }
        : undefined,
      signal: AbortSignal.timeout(8000),
    });
    if (!res.ok) {
      logger.error({ status: res.status, to: digitsPhone }, 'WhatsApp webhook GET failed');
      return false;
    }
    return true;
  }

  const headers: Record<string, string> = {
    'Content-Type': 'application/json',
  };
  if (cfg.webhookToken) {
    headers.Authorization = `Bearer ${cfg.webhookToken}`;
    headers['x-api-key'] = cfg.webhookToken;
  }

  const res = await fetch(cfg.webhookUrl, {
    method: 'POST',
    headers,
    body: JSON.stringify({
      channel: 'whatsapp',
      to: e164,
      to_digits: digitsPhone,
      phone: e164,
      code: meta.code ?? null,
      purpose: meta.purpose ?? 'confirmation',
      body: bodyText,
      message: bodyText,
      message_ar: meta.messageAr,
      message_en: meta.messageEn,
    }),
    signal: AbortSignal.timeout(8000),
  });

  if (!res.ok) {
    const errBody = await res.text().catch(() => '');
    logger.error({ status: res.status, errBody, to: digitsPhone }, 'WhatsApp webhook POST failed');
    return false;
  }
  return true;
}

export async function sendWhatsappOtp(
  rawPhone: string,
  code: string,
  purpose: WhatsappOtpPurpose
): Promise<boolean> {
  const driver = resolveActiveWhatsappDriver();
  if (!driver) return false;

  const digitsPhone = normalizeWhatsappPhone(rawPhone);
  if (!digitsPhone) {
    logger.warn({ rawPhone }, 'Invalid phone number for WhatsApp OTP');
    return false;
  }

  const msg = buildWhatsappOtpMessage(code, purpose);
  try {
    const ok =
      driver === 'meta'
        ? await sendViaMeta(digitsPhone, code, msg.combined)
        : driver === 'twilio'
          ? await sendViaTwilio(digitsPhone, msg.combined)
          : await sendViaWebhook(digitsPhone, msg.combined, {
              code,
              purpose,
              messageAr: msg.ar,
              messageEn: msg.en,
            });
    if (ok) {
      logger.info({ driver, to: `+${digitsPhone}`, purpose }, 'WhatsApp OTP message sent');
    }
    return ok;
  } catch (err) {
    logger.error({ err, driver, to: `+${digitsPhone}`, purpose }, 'WhatsApp OTP send threw error');
    return false;
  }
}

export async function sendWhatsappAccountConfirmed(
  rawPhone: string,
  firstName?: string | null
): Promise<boolean> {
  const cfg = getRuntimeConfig();
  if (!cfg.sendConfirmation) return false;
  const driver = resolveActiveWhatsappDriver();
  if (!driver) return false;

  const digitsPhone = normalizeWhatsappPhone(rawPhone);
  if (!digitsPhone) return false;

  const greetingName = firstName?.trim() || '';
  const ar = greetingName
    ? `أهلاً ${greetingName} في تطبيق صنعة (SAN3A) ✅\nتم تأكيد حسابك بنجاح، ويمكنك الآن طلب الصنايعية أو متابعة طلباتك بسهولة.`
    : `أهلاً بك في تطبيق صنعة (SAN3A) ✅\nتم تأكيد حسابك بنجاح، ويمكنك الآن استخدام التطبيق بكل سهولة.`;
  const en = `Welcome${greetingName ? ` ${greetingName}` : ''} to SAN3A! Your account is now verified and active.`;
  const combined = `${ar}\n\n${en}`;

  try {
    const ok =
      driver === 'meta'
        ? await sendViaMeta(digitsPhone, null, combined)
        : driver === 'twilio'
          ? await sendViaTwilio(digitsPhone, combined)
          : await sendViaWebhook(digitsPhone, combined, {
              purpose: 'account_confirmed',
              messageAr: ar,
              messageEn: en,
            });
    if (ok) {
      logger.info({ driver, to: `+${digitsPhone}` }, 'WhatsApp confirmation message sent');
    }
    return ok;
  } catch (err) {
    logger.error({ err, driver, to: `+${digitsPhone}` }, 'WhatsApp confirmation message failed');
    return false;
  }
}
