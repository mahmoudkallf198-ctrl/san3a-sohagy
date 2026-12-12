import { QueryResult, QueryResultRow } from 'pg';
import { DbClient } from '../../src/config/database';

export class InMemoryTestDb implements DbClient {
  public users: any[] = [];
  public providers: any[] = [];
  public providerDocs: any[] = [];
  public addresses: any[] = [];
  public services: any[] = [];
  public offers: any[] = [];
  public requests: any[] = [];
  public bookings: any[] = [];
  public bookingHistory: any[] = [];
  public payments: any[] = [];
  public reviews: any[] = [];
  public conversations: any[] = [];
  public participants: any[] = [];
  public messages: any[] = [];
  public notifications: any[] = [];
  public complaints: any[] = [];

  private seq = 1;
  private nextId() {
    return this.seq++;
  }

  private res<T extends QueryResultRow>(rows: unknown[]): QueryResult<T> {
    return { rows: rows as T[], rowCount: rows.length, command: 'SELECT', oid: 0, fields: [] };
  }

  async query<T extends QueryResultRow = any>(text: string, params: any[] = []): Promise<QueryResult<T>> {
    const sql = text.replace(/\s+/g, ' ').trim();

    // USERS
    if (sql.startsWith('SELECT u_id') && sql.includes('($1::varchar')) {
      const [phone, email] = params;
      const found = this.users.filter((u) => (phone && u.u_phone === phone) || (email && u.u_email === email));
      return this.res(found);
    }
    if (sql.startsWith('UPDATE users SET u_f_name = $1')) {
      const [f, l, phone, email, hash, role, uid] = params;
      const u = this.users.find((x) => x.u_id === Number(uid));
      if (!u) return this.res([]);
      u.u_f_name = f;
      u.u_l_name = l;
      u.u_phone = phone;
      u.u_email = email;
      u.u_password_hash = hash;
      u.u_role = role;
      u.u_updated_at = new Date().toISOString();
      return this.res([u]);
    }
    if (
      sql.startsWith('SELECT u_id, u_email, u_phone FROM users WHERE') ||
      sql.startsWith('SELECT u_email, u_phone FROM users WHERE') ||
      sql.startsWith('SELECT u_id FROM users WHERE u_phone = $1')
    ) {
      const [target] = params;
      const found = this.users.filter((u) => u.u_phone === target || u.u_email === target);
      return this.res(found);
    }
    if (sql.startsWith('INSERT INTO users')) {
      const [f, l, phone, email, hash, role] = params;
      const u = {
        u_id: this.nextId(),
        u_f_name: f,
        u_l_name: l,
        u_phone: phone,
        u_email: email,
        u_password_hash: hash,
        u_profile_image: null,
        u_role: role,
        u_status: 'pending_verification',
        u_created_at: new Date().toISOString(),
        u_updated_at: new Date().toISOString(),
      };
      this.users.push(u);
      return this.res([u]);
    }
    if (sql.startsWith("UPDATE users SET u_status = 'active'")) {
      const [target] = params;
      const u = this.users.find((x) => x.u_phone === target || x.u_email === target);
      if (!u) return this.res([]);
      u.u_status = 'active';
      return this.res([u]);
    }
    if (sql.startsWith('UPDATE users SET u_password_hash')) {
      const [hash, id] = params;
      const u = this.users.find((x) => x.u_phone === id || x.u_email === id);
      if (!u) return this.res([]);
      u.u_password_hash = hash;
      return this.res([{ u_id: u.u_id }]);
    }
    if (sql.includes('FROM users u LEFT JOIN service_provider sp ON sp.u_id = u.u_id WHERE u.u_phone')) {
      const [id] = params;
      const u = this.users.find((x) => x.u_phone === id || x.u_email === id);
      if (!u) return this.res([]);
      const sp = this.providers.find((p) => p.u_id === u.u_id);
      return this.res([{ ...u, sr_id: sp?.sr_id ?? null }]);
    }
    if (sql.includes('FROM users u LEFT JOIN service_provider sp ON sp.u_id = u.u_id WHERE u.u_id = $1 AND u.u_status')) {
      const [uid] = params;
      const u = this.users.find((x) => x.u_id === Number(uid) && x.u_status === 'active');
      if (!u) return this.res([]);
      const sp = this.providers.find((p) => p.u_id === u.u_id);
      return this.res([{ ...u, sr_id: sp?.sr_id ?? null }]);
    }

    // SERVICE PROVIDER
    if (sql.startsWith('INSERT INTO service_provider (u_id)')) {
      const sp = {
        sr_id: this.nextId(),
        u_id: Number(params[0]),
        sr_bio: null,
        sr_years_of_ex: 0,
        sr_availability_st: 'available',
        sr_avg_rating: '0.00',
        sr_total_com_jobs: 0,
        sr_is_online: false,
        sr_verification_status: 'pending',
      };
      this.providers.push(sp);
      return this.res([sp]);
    }
    if (sql.startsWith('SELECT sr_id FROM service_provider WHERE u_id = $1')) {
      return this.res(this.providers.filter((p) => p.u_id === Number(params[0])));
    }
    if (sql.startsWith('SELECT sr_verification_status FROM service_provider WHERE sr_id = $1')) {
      return this.res(this.providers.filter((p) => p.sr_id === Number(params[0])));
    }
    if (sql.startsWith('UPDATE service_provider SET sr_verification_status = $1')) {
      const [status, srId] = params;
      const sp = this.providers.find((p) => p.sr_id === Number(srId));
      if (!sp) return this.res([]);
      sp.sr_verification_status = status;
      return this.res([sp]);
    }
    if (sql.startsWith('UPDATE service_provider SET sr_is_online = $1')) {
      const [online, srId] = params;
      const sp = this.providers.find((p) => p.sr_id === Number(srId));
      if (sp) sp.sr_is_online = online;
      return this.res(sp ? ([sp]) : []);
    }
    if (sql.startsWith('UPDATE service_provider SET sr_total_com_jobs')) {
      const sp = this.providers.find((p) => p.sr_id === Number(params[0]));
      if (sp) sp.sr_total_com_jobs += 1;
      return this.res([]);
    }

    // PROVIDER DOCUMENTS
    if (sql.startsWith('INSERT INTO provider_documents')) {
      const [srId, docType, url, docNum] = params;
      const doc = { pd_id: this.nextId(), sr_id: Number(srId), pd_doc_type: docType, pd_doc_url: url, pd_doc_num: docNum, pd_status: 'pending' };
      this.providerDocs.push(doc);
      return this.res([doc]);
    }
    if (sql.startsWith('UPDATE provider_documents SET pd_status')) {
      const [status, by, srId] = params;
      this.providerDocs
        .filter((d) => d.sr_id === Number(srId) && d.pd_status === 'pending')
        .forEach((d) => {
          d.pd_status = status;
          d.pd_verified_by = by;
        });
      return this.res([]);
    }

    // ADDRESSES
    if (sql.startsWith('SELECT u_id FROM addresses WHERE ad_id = $1')) {
      return this.res(this.addresses.filter((a) => a.ad_id === Number(params[0])));
    }

    // SERVICE REQUESTS
    if (sql.includes('FROM service_requests WHERE seq_id = $1')) {
      return this.res(this.requests.filter((r) => r.seq_id === Number(params[0])));
    }
    if (sql.startsWith('UPDATE service_requests SET seq_status =')) {
      const seqId = Number(params[0]);
      const r = this.requests.find((x) => x.seq_id === seqId);
      if (r) {
        const m = sql.match(/seq_status = '([^']+)'/);
        if (m) r.seq_status = m[1];
      }
      return this.res([]);
    }

    // PROVIDER OFFERS
    if (sql.startsWith('UPDATE provider_offers SET pr_status')) {
      return this.res([]);
    }

    // BOOKINGS
    if (sql.startsWith('SELECT bo_id FROM booking WHERE seq_id = $1')) {
      return this.res(this.bookings.filter((b) => b.seq_id === Number(params[0])));
    }
    if (sql.startsWith('SELECT * FROM booking WHERE bo_id = $1')) {
      return this.res(this.bookings.filter((b) => b.bo_id === Number(params[0])));
    }
    if (sql.startsWith('SELECT u_id, sr_id FROM booking WHERE bo_id = $1')) {
      return this.res(this.bookings.filter((b) => b.bo_id === Number(params[0])));
    }
    if (sql.includes('FROM booking b JOIN service_provider sp ON sp.sr_id = b.sr_id WHERE b.bo_id = $1')) {
      const b = this.bookings.find((x) => x.bo_id === Number(params[0]));
      if (!b) return this.res([]);
      const sp = this.providers.find((p) => p.sr_id === b.sr_id);
      return this.res([{ customer_u_id: b.u_id, provider_u_id: sp?.u_id, bo_status: b.bo_status }]);
    }
    if (sql.startsWith('INSERT INTO booking (')) {
      const [seqId, seId, uId, srId, adId] = params;
      const b = {
        bo_id: this.nextId(),
        seq_id: Number(seqId),
        se_id: Number(seId),
        u_id: Number(uId),
        sr_id: Number(srId),
        ad_id: Number(adId),
        bo_status: sql.includes("'accepted'") ? 'accepted' : 'pending',
        bo_created_at: new Date().toISOString(),
        bo_updated_at: new Date().toISOString(),
      };
      this.bookings.push(b);
      return this.res([b]);
    }
    if (sql.startsWith('UPDATE booking SET bo_status = $1')) {
      const [status, boId] = params;
      const b = this.bookings.find((x) => x.bo_id === Number(boId));
      if (!b) return this.res([]);
      b.bo_status = status;
      return this.res([b]);
    }
    if (sql.startsWith("UPDATE booking SET bo_status = 'completed'")) {
      const b = this.bookings.find((x) => x.bo_id === Number(params[0]));
      if (!b) return this.res([]);
      b.bo_status = 'completed';
      return this.res([b]);
    }
    if (sql.includes('AS base_price FROM booking b') || sql.includes('AS amount FROM booking b')) {
      const b = this.bookings.find((x) => x.bo_id === Number(params[0]));
      const po = b?.pr_id ? this.offers.find((o) => o.pr_id === b.pr_id) : null;
      const sr = b ? this.requests.find((r) => r.seq_id === b.seq_id) : null;
      const svc = b ? this.services.find((s) => s.se_id === b.se_id) : null;
      const resolved = po?.pr_price ?? sr?.seq_budget_min ?? svc?.se_base_price ?? '250.00';
      const alias = sql.includes('AS amount') ? 'amount' : 'base_price';
      return this.res([{ [alias]: String(resolved) }]);
    }

    // BOOKING STATUS HISTORY
    if (sql.startsWith('INSERT INTO booking_status_history')) {
      this.bookingHistory.push({ bosh_id: this.nextId(), bo_id: params[0], bosh_status: params[1] });
      return this.res([]);
    }

    // PAYMENTS
    if (sql.startsWith("SELECT pay_id FROM payment WHERE bo_id = $1 AND pay_payment_status = 'paid'")) {
      return this.res(this.payments.filter((p) => p.bo_id === Number(params[0]) && p.pay_payment_status === 'paid'));
    }
    if (sql.startsWith('INSERT INTO payment')) {
      const [boId, uId, amount, method, status, ref] = params;
      const p = {
        pay_id: this.nextId(),
        bo_id: Number(boId),
        u_id: Number(uId),
        pay_amount: amount,
        pay_currency: 'EGP',
        pay_payment_method: method,
        pay_payment_status: status,
        pay_transaction_reference: ref,
        pay_paid_at: status === 'paid' ? new Date().toISOString() : null,
      };
      this.payments.push(p);
      return this.res([p]);
    }
    if (sql.startsWith('SELECT * FROM payment WHERE pay_transaction_reference = $1')) {
      return this.res(this.payments.filter((p) => p.pay_transaction_reference === params[0]));
    }
    if (sql.startsWith('UPDATE payment SET pay_payment_status = $1')) {
      const [status, payId] = params;
      const p = this.payments.find((x) => x.pay_id === Number(payId));
      if (p) {
        p.pay_payment_status = status;
        if (status === 'paid') p.pay_paid_at = new Date().toISOString();
      }
      return this.res([]);
    }

    // CONVERSATIONS & MESSAGES
    if (sql.startsWith('INSERT INTO conversations')) {
      const c = { conv_id: this.nextId(), bo_id: Number(params[0]) };
      this.conversations.push(c);
      return this.res([c]);
    }
    if (sql.startsWith('INSERT INTO conversation_participants')) {
      const [convId, u1, u2] = params;
      this.participants.push({ conv_id: Number(convId), u_id: Number(u1) });
      if (u2 !== undefined) this.participants.push({ conv_id: Number(convId), u_id: Number(u2) });
      return this.res([]);
    }
    if (sql.startsWith('SELECT 1 FROM conversation_participants WHERE conv_id = $1 AND u_id = $2')) {
      const found = this.participants.filter((p) => p.conv_id === Number(params[0]) && p.u_id === Number(params[1]));
      return this.res(found);
    }
    if (sql.startsWith('SELECT u_id FROM conversation_participants WHERE conv_id = $1 AND u_id <> $2')) {
      const found = this.participants.filter((p) => p.conv_id === Number(params[0]) && p.u_id !== Number(params[1]));
      return this.res(found);
    }
    if (sql.startsWith('INSERT INTO message')) {
      const [convId, uId, msg, type, mediaUrl] = params;
      const m = {
        mes_id: this.nextId(),
        conv_id: Number(convId),
        u_id: Number(uId),
        mes_message: msg,
        mes_message_type: type,
        mes_media_url: mediaUrl,
        mes_created_at: new Date().toISOString(),
        mes_read_at: null,
      };
      this.messages.push(m);
      return this.res([m]);
    }

    // NOTIFICATIONS
    if (sql.startsWith('INSERT INTO notification')) {
      const n = { not_id: this.nextId(), u_id: Number(params[0]), not_type: params[1] ?? 'info', not_is_read: false };
      this.notifications.push(n);
      return this.res([n]);
    }

    return this.res([]);
  }

  createTxRunner() {
    let lock = Promise.resolve();
    return async <T>(fn: (client: DbClient) => Promise<T>): Promise<T> => {
      const prev = lock;
      let release!: () => void;
      lock = new Promise<void>((r) => {
        release = r;
      });
      await prev;
      try {
        return await fn(this);
      } finally {
        release();
      }
    };
  }
}

