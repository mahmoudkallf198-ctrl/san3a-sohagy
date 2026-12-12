import nodemailer from 'nodemailer';
import request from 'supertest';
import { createApp } from '../src/app';
import { InMemoryRedisStore } from '../src/config/redis';
import { normalizeWhatsappPhone } from '../src/modules/auth/whatsapp.service';
import { InMemoryTestDb } from './helpers/mockDb';

process.env.NODE_ENV = 'test';
process.env.OTP_DEV_FIXED_CODE = '1234';

describe('Authentication, OTP, Refresh Rotation & RBAC', () => {
  it('registers customer as pending_verification, blocks login until OTP verified, enforces OTP replay & brute-force lock', async () => {
    const db = new InMemoryTestDb();
    const redis = new InMemoryRedisStore();
    const { app } = createApp({ db, redis, txRunner: db.createTxRunner() });

    // 1. Register customer
    const reg = await request(app).post('/api/v1/auth/register').send({
      role: 'customer',
      full_name: 'Youssef Mahmoud',
      phone: '+201064634660',
      password: 'Password123!',
    });
    expect(reg.status).toBe(201);
    expect(db.users[0].u_status).toBe('pending_verification');

    // 2. Login blocked before OTP verification
    const blockedLogin = await request(app).post('/api/v1/auth/login').send({
      identifier: '+201064634660',
      password: 'Password123!',
    });
    expect(blockedLogin.status).toBe(403);
    expect(blockedLogin.body.error.code).toBe('ACCOUNT_NOT_VERIFIED');

    // 3. Wrong OTP attempts -> 5th attempt locks OTP
    for (let i = 0; i < 4; i++) {
      const bad = await request(app).post('/api/v1/auth/otp/verify').send({
        target: '+201064634660',
        code: '9999',
        purpose: 'verify_account',
      });
      expect(bad.status).toBe(400);
    }
    const locked = await request(app).post('/api/v1/auth/otp/verify').send({
      target: '+201064634660',
      code: '9999',
      purpose: 'verify_account',
    });
    expect(locked.status).toBe(429);

    // 4. Cooldown blocks immediate resend
    const cooldown = await request(app).post('/api/v1/auth/otp/resend').send({
      target: '+201064634660',
      purpose: 'verify_account',
    });
    expect(cooldown.status).toBe(429);

    // 5. Clear cooldown in Redis, resend, verify, and test replay prevention
    await redis.del('otp:cooldown:verify_account:+201064634660');
    const resend = await request(app).post('/api/v1/auth/otp/resend').send({
      target: '+201064634660',
      purpose: 'verify_account',
    });
    expect(resend.status).toBe(200);

    const verify = await request(app).post('/api/v1/auth/otp/verify').send({
      target: '+201064634660',
      code: '1234',
      purpose: 'verify_account',
    });
    expect(verify.status).toBe(200);
    expect(verify.body.data.access_token).toBeTruthy();
    expect(db.users[0].u_status).toBe('active');

    // Replay same OTP fails
    const replay = await request(app).post('/api/v1/auth/otp/verify').send({
      target: '+201064634660',
      code: '1234',
      purpose: 'verify_account',
    });
    expect(replay.status).toBe(400);

    // 6. Refresh token rotation & reuse detection
    const refresh1 = verify.body.data.refresh_token;
    const rotated = await request(app).post('/api/v1/auth/refresh').send({ refresh_token: refresh1 });
    expect(rotated.status).toBe(200);
    expect(rotated.body.data.refresh_token).not.toBe(refresh1);

    // Reusing old refresh1 triggers reuse detection and revokes all sessions
    const reuse = await request(app).post('/api/v1/auth/refresh').send({ refresh_token: refresh1 });
    expect(reuse.status).toBe(401);
    expect(reuse.body.error.code).toBe('TOKEN_REUSE_DETECTED');

    // Rotated token is now also revoked!
    const afterRevoke = await request(app)
      .post('/api/v1/auth/refresh')
      .send({ refresh_token: rotated.body.data.refresh_token });
    expect(afterRevoke.status).toBe(401);

    // 7. RBAC: customer cannot access provider or admin routes
    const accessToken = verify.body.data.access_token;
    const provRoute = await request(app)
      .get('/api/v1/provider/dashboard')
      .set('Authorization', `Bearer ${accessToken}`);
    expect(provRoute.status).toBe(403);

    const adminRoute = await request(app)
      .get('/api/v1/admin/providers/pending')
      .set('Authorization', `Bearer ${accessToken}`);
    expect(adminRoute.status).toBe(403);
  });

  it('rejects invalid validation payloads with 422', async () => {
    const db = new InMemoryTestDb();
    const redis = new InMemoryRedisStore();
    const { app } = createApp({ db, redis, txRunner: db.createTxRunner() });

    const res = await request(app).post('/api/v1/auth/register').send({
      role: 'admin', // forbidden self-registration role
      full_name: 'A',
      password: '123',
    });
    expect(res.status).toBe(422);
    expect(res.body.error.code).toBe('VALIDATION_ERROR');
  });

  it('normalizes Egyptian phone numbers and sends OTP + confirmation messages via WhatsApp', async () => {
    expect(normalizeWhatsappPhone('01064634660')).toBe('201064634660');
    expect(normalizeWhatsappPhone('+20 106-463-4660')).toBe('201064634660');
    expect(normalizeWhatsappPhone('invalid')).toBeNull();

    const prevFetch = global.fetch;
    const calls: Array<{ url: string; init?: RequestInit }> = [];
    global.fetch = (async (url: string | URL | Request, init?: RequestInit) => {
      calls.push({ url: String(url), init });
      return new Response(JSON.stringify({ messages: [{ id: 'wamid.test' }] }), { status: 200 });
    }) as typeof fetch;

    process.env.WHATSAPP_TEST_ENABLE = 'true';
    process.env.WHATSAPP_PROVIDER = 'meta';
    process.env.WHATSAPP_ACCESS_TOKEN = 'test_wa_token';
    process.env.WHATSAPP_PHONE_NUMBER_ID = '1234567890';
    process.env.WHATSAPP_SEND_CONFIRMATION = 'true';

    try {
      const db = new InMemoryTestDb();
      const redis = new InMemoryRedisStore();
      const { app } = createApp({ db, redis, txRunner: db.createTxRunner() });

      const reg = await request(app).post('/api/v1/auth/register').send({
        role: 'customer',
        full_name: 'Omar Ali',
        phone: '01064634660',
        password: 'Password123!',
      });
      expect(reg.status).toBe(201);
      expect(reg.body.data.otp_channel).toBe('whatsapp');
      expect(reg.body.data.whatsapp_sent).toBe(true);
      expect(calls.length).toBe(1);
      expect(calls[0].url).toContain('/1234567890/messages');
      const sentBody = JSON.parse(String(calls[0].init?.body));
      expect(sentBody.to).toBe('201064634660');
      const codeMatch = String(sentBody.text.body).match(/\*(\d{4})\*/);
      expect(codeMatch).toBeTruthy();

      const verify = await request(app).post('/api/v1/auth/otp/verify').send({
        target: '01064634660',
        code: codeMatch![1],
        purpose: 'verify_account',
      });
      expect(verify.status).toBe(200);
      await new Promise((r) => setTimeout(r, 20));
      expect(calls.length).toBe(2);
      const confirmBody = JSON.parse(String(calls[1].init?.body));
      expect(confirmBody.text.body).toContain('تم تأكيد حسابك');
    } finally {
      global.fetch = prevFetch;
      delete process.env.WHATSAPP_TEST_ENABLE;
      delete process.env.WHATSAPP_PROVIDER;
      delete process.env.WHATSAPP_ACCESS_TOKEN;
      delete process.env.WHATSAPP_PHONE_NUMBER_ID;
      delete process.env.WHATSAPP_SEND_CONFIRMATION;
    }
  });

  it('sends OTP and confirmation emails via SMTP when Email OTP is configured', async () => {
    const sentMails: Array<{ to: string; subject: string; text: string; html: string }> = [];
    const transportSpy = jest.spyOn(nodemailer, 'createTransport').mockReturnValue({
      sendMail: async (mail: any) => {
        sentMails.push(mail);
        return { messageId: 'test-msg-id' };
      },
    } as any);

    process.env.EMAIL_TEST_ENABLE = 'true';
    process.env.SMTP_USER = 'sender@gmail.com';
    process.env.SMTP_PASS = 'app_password_1234';

    try {
      const db = new InMemoryTestDb();
      const redis = new InMemoryRedisStore();
      const { app } = createApp({ db, redis, txRunner: db.createTxRunner() });

      const reg = await request(app).post('/api/v1/auth/register').send({
        role: 'customer',
        full_name: 'Salma Hassan',
        phone: '01099887766',
        email: 'salma@gmail.com',
        password: 'Password123!',
      });
      expect(reg.status).toBe(201);
      expect(reg.body.data.otp_channel).toBe('email');
      expect(reg.body.data.otp_destination).toBe('salma@gmail.com');
      expect(reg.body.data.email_sent).toBe(true);
      expect(sentMails.length).toBe(1);
      expect(sentMails[0].to).toBe('salma@gmail.com');
      const codeMatch = sentMails[0].text.match(/(\d{4})/);
      expect(codeMatch).toBeTruthy();

      const verify = await request(app).post('/api/v1/auth/otp/verify').send({
        target: '01099887766',
        code: codeMatch![1],
        purpose: 'verify_account',
      });
      expect(verify.status).toBe(200);
      await new Promise((r) => setTimeout(r, 20));
      expect(sentMails.length).toBe(2);
      expect(sentMails[1].subject).toContain('Verified');
    } finally {
      transportSpy.mockRestore();
      delete process.env.EMAIL_TEST_ENABLE;
      delete process.env.SMTP_USER;
      delete process.env.SMTP_PASS;
    }
  });
});
