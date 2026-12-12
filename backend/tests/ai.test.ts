import request from 'supertest';
import { createApp } from '../src/app';
import { InMemoryRedisStore } from '../src/config/redis';
import { InMemoryTestDb } from './helpers/mockDb';

process.env.NODE_ENV = 'test';

describe('AI Pricing, Diagnosis & Recommendation Endpoints', () => {
  it('lists AI health & the 6 app craft specialties with job catalog tasks', async () => {
    const db = new InMemoryTestDb();
    const redis = new InMemoryRedisStore();
    const { app } = createApp({ db, redis, txRunner: db.createTxRunner() });

    const health = await request(app).get('/api/v1/ai/health');
    expect(health.status).toBe(200);
    expect(health.body.data.backend_ai_module).toBe('ready');
    expect(health.body.data.supported_services_count).toBe(6);

    const services = await request(app).get('/api/v1/ai/services');
    expect(services.status).toBe(200);
    expect(Array.isArray(services.body.data)).toBe(true);
    expect(services.body.data).toHaveLength(6);
    expect(services.body.data[0].tasks.length).toBeGreaterThan(0);

    const catalog = await request(app).get('/api/v1/ai/catalog');
    expect(catalog.status).toBe(200);
    expect(catalog.body.data).toHaveLength(6);
  });

  it('computes task-level AI duration & price quotes matching 15% commission formula', async () => {
    const db = new InMemoryTestDb();
    const redis = new InMemoryRedisStore();
    const { app } = createApp({ db, redis, txRunner: db.createTxRunner() });

    const quoteRes = await request(app).post('/api/v1/ai/quote').send({
      service_type: 'plumbing',
      job_subcategory: 'leaking_faucet',
      complexity_level: 'medium',
    });
    expect(quoteRes.status).toBe(200);
    const q = quoteRes.body.data;
    expect(q.service_type).toBe('plumbing');
    expect(q.se_id).toBe(1);
    expect(q.job_subcategory).toBe('leaking_faucet');
    expect(q.duration_minutes).toBeCloseTo(39.0, 0);
    expect(q.commission_rate).toBe(0.15);
    expect(q.total_egp).toBeCloseTo(q.labor_egp + q.commission_egp, 1);
    expect(q.total_low_egp).toBeLessThanOrEqual(q.total_egp);
    expect(q.total_high_egp).toBeGreaterThanOrEqual(q.total_egp);

    const hardRes = await request(app).post('/api/v1/ai/quote').send({
      service_type: 'plumbing',
      job_subcategory: 'leaking_faucet',
      complexity_level: 'hard',
    });
    expect(hardRes.status).toBe(200);
    expect(hardRes.body.data.duration_minutes).toBeGreaterThan(q.duration_minutes);
    expect(hardRes.body.data.total_egp).toBeGreaterThan(q.total_egp);

    const bySeId = await request(app).post('/api/v1/quotes').send({ se_id: 6 });
    expect(bySeId.status).toBe(200);
    expect(bySeId.body.data.service_type).toBe('ac_repair');
  });

  it('diagnoses bilingual problems strictly into app specialties and supports direct specialty/task selection', async () => {
    const db = new InMemoryTestDb();
    const redis = new InMemoryRedisStore();
    const { app } = createApp({ db, redis, txRunner: db.createTxRunner() });

    const arDiag = await request(app).post('/api/v1/ai/diagnose').send({
      problem_text: 'في تسريب مية جامد من حنفية حوض المطبخ',
      governorate: 'Beheira',
    });
    expect(arDiag.status).toBe(200);
    expect(arDiag.body.data.diagnosis.service_type).toBe('plumbing');
    expect(arDiag.body.data.diagnosis.job_subcategory).toBe('leaking_faucet');
    expect(arDiag.body.data.quote.total_egp).toBeGreaterThan(0);
    expect(Array.isArray(arDiag.body.data.recommendations)).toBe(true);

    // Door lock problems must map to Carpentry (app specialty sc_id=3)
    const lockDiag = await request(app).post('/api/v1/ai/diagnose').send({
      problem_text: 'كالون باب الأوضة معلق والمفتاح مش بيلف',
    });
    expect(lockDiag.status).toBe(200);
    expect(lockDiag.body.data.diagnosis.service_type).toBe('carpentry');
    expect(lockDiag.body.data.diagnosis.sc_id).toBe(3);

    // Direct specialty + task selection (like deployment UI) without problem_text
    const directDiag = await request(app).post('/api/v1/ai/diagnose').send({
      service_type: 'electrical',
      job_subcategory: 'replace_panel',
      complexity_level: 'hard',
    });
    expect(directDiag.status).toBe(200);
    expect(directDiag.body.data.diagnosis.service_type).toBe('electrical');
    expect(directDiag.body.data.diagnosis.job_subcategory).toBe('replace_panel');
    expect(directDiag.body.data.quote.duration_minutes).toBeGreaterThan(250);

    const enUrgent = await request(app).post('/api/v1/ai/diagnose').send({
      problem_text: 'Electrical socket sparked and tripped breaker urgent',
    });
    expect(enUrgent.status).toBe(200);
    expect(enUrgent.body.data.diagnosis.service_type).toBe('electrical');
    expect(enUrgent.body.data.diagnosis.urgency).toBe('high');

    const recRes = await request(app).post('/api/v1/recommendations').send({
      service_type: 'electrical',
      top_k: 3,
    });
    expect(recRes.status).toBe(200);
    expect(recRes.body.data.service_type).toBe('electrical');
    expect(Array.isArray(recRes.body.data.recommendations)).toBe(true);
  });
});
