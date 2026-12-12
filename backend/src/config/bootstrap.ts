import fs from 'fs';
import path from 'path';
import bcrypt from 'bcryptjs';
import { DbClient, withTransaction } from './database';
import { logger } from './logger';
import { redisStore } from './redis';

function resolveDatabaseFile(filename: string): string {
  const candidates = [
    path.resolve(__dirname, '../../../database', filename),
    path.resolve(process.cwd(), '../database', filename),
    path.resolve(process.cwd(), 'database', filename),
  ];
  for (const candidate of candidates) {
    if (fs.existsSync(candidate)) {
      return candidate;
    }
  }
  throw new Error(`Database file not found: ${filename} (searched: ${candidates.join(', ')})`);
}

interface SeedProviderDef {
  fName: string;
  lName: string;
  phone: string;
  email: string;
  password: string;
  bio: string;
  years: number;
  rating: number;
  jobs: number;
  seId: number;
  priceFrom: number;
  priceTo: number;
  lat: number;
  lng: number;
  city: string;
  area: string;
}

const DEMO_PROVIDERS: SeedProviderDef[] = [
  {
    fName: 'Ahmed',
    lName: 'Hassan',
    phone: '01011111111',
    email: 'provider@san3a.app',
    password: 'Provider123',
    bio: 'Master electrician specialized in home electrical networks, circuit breakers, and smart home repairs.',
    years: 10,
    rating: 4.9,
    jobs: 142,
    seId: 2,
    priceFrom: 150,
    priceTo: 300,
    lat: 31.184512,
    lng: 30.521044,
    city: 'El-Mahmoudeya',
    area: 'Beheira',
  },
  {
    fName: 'Mahmoud',
    lName: 'Ahmed',
    phone: '01022222222',
    email: 'mahmoud.plumber@san3a.app',
    password: 'Provider123',
    bio: 'Expert plumber for leak repairs, bathroom fixtures, water heaters, and drain maintenance.',
    years: 8,
    rating: 4.8,
    jobs: 98,
    seId: 1,
    priceFrom: 180,
    priceTo: 320,
    lat: 31.1901,
    lng: 30.5152,
    city: 'El-Mahmoudeya',
    area: 'Beheira',
  },
  {
    fName: 'Tarek',
    lName: 'Ziad',
    phone: '01033333333',
    email: 'tarek.carpenter@san3a.app',
    password: 'Provider123',
    bio: 'Experienced carpenter for furniture assembly, door locks, and custom wood repairs.',
    years: 7,
    rating: 4.7,
    jobs: 64,
    seId: 4,
    priceFrom: 200,
    priceTo: 380,
    lat: 31.0409,
    lng: 30.4698,
    city: 'Damanhour',
    area: 'Beheira',
  },
  {
    fName: 'Omar',
    lName: 'Ali',
    phone: '01044444444',
    email: 'omar.painter@san3a.app',
    password: 'Provider123',
    bio: 'Interior and exterior home painter delivering clean, durable decorative finishes.',
    years: 9,
    rating: 4.6,
    jobs: 110,
    seId: 5,
    priceFrom: 250,
    priceTo: 450,
    lat: 31.1322,
    lng: 30.1297,
    city: 'Kafr El Dawwar',
    area: 'Beheira',
  },
  {
    fName: 'Kareem',
    lName: 'Sayed',
    phone: '01055555555',
    email: 'kareem.ac@san3a.app',
    password: 'Provider123',
    bio: 'AC diagnostics, freon refill, deep coil wash, and split-unit installation specialist.',
    years: 6,
    rating: 4.8,
    jobs: 85,
    seId: 6,
    priceFrom: 300,
    priceTo: 500,
    lat: 31.1812,
    lng: 30.5284,
    city: 'El-Mahmoudeya',
    area: 'Beheira',
  },
  {
    fName: 'Hassan',
    lName: 'Nabil',
    phone: '01066666666',
    email: 'hassan.clean@san3a.app',
    password: 'Provider123',
    bio: 'Deep apartment cleaning, kitchen sanitization, and post-renovation cleanup specialist.',
    years: 5,
    rating: 4.7,
    jobs: 72,
    seId: 7,
    priceFrom: 350,
    priceTo: 600,
    lat: 30.8856,
    lng: 30.6644,
    city: 'Itay Al Barud',
    area: 'Beheira',
  },
];

async function seedAppDemoData(db: DbClient): Promise<void> {
  const custPassHash = await bcrypt.hash('Customer123', 10);
  const provPassHash = await bcrypt.hash('Provider123', 10);
  const adminPassHash = await bcrypt.hash('admin123456789', 10);

  await withTransaction(async (tx) => {
    // 1. Demo Customer (matches Flutter LoginScreen Demo Customer chip)
    const custRes = await tx.query<{ u_id: number }>(
      `INSERT INTO users (u_f_name, u_l_name, u_phone, u_email, u_password_hash, u_role, u_status)
       VALUES ('Youssef', 'Mahmoud', '01064634660', 'customer@san3a.app', $1, 'customer', 'active')
       ON CONFLICT (u_email) DO UPDATE SET u_status = 'active'
       RETURNING u_id`,
      [custPassHash]
    );
    const custUid = Number(custRes.rows[0].u_id);

    const existingAddr = await tx.query(`SELECT ad_id FROM addresses WHERE u_id = $1 LIMIT 1`, [custUid]);
    if (existingAddr.rows.length === 0) {
      await tx.query(
        `INSERT INTO addresses (u_id, ad_label, ad_address_line, ad_city, ad_area, ad_latitude, ad_longitude)
         VALUES ($1, 'Home', 'Station St, Itay Al Barud', 'El-Mahmoudeya', 'Beheira', 31.184512, 30.521044)`,
        [custUid]
      );
    }

    // 2. Admin Account (disable/remove legacy admin@san3a.app, ensure admin1@gmail.com)
    await tx.query(`DELETE FROM users WHERE u_email = 'admin@san3a.app' AND u_role = 'admin'`);
    await tx.query(
      `INSERT INTO users (u_f_name, u_l_name, u_phone, u_email, u_password_hash, u_role, u_status)
       VALUES ('Admin', 'San3a', '01099990000', 'admin1@gmail.com', $1, 'admin', 'active')
       ON CONFLICT (u_email) DO UPDATE SET u_password_hash = $1, u_role = 'admin', u_status = 'active'`,
      [adminPassHash]
    );

    // 3. Verified Providers across all 6 categories (first is provider@san3a.app)
    for (const p of DEMO_PROVIDERS) {
      const hash = p.email === 'provider@san3a.app' ? provPassHash : await bcrypt.hash(p.password, 10);
      const uRes = await tx.query<{ u_id: number }>(
        `INSERT INTO users (u_f_name, u_l_name, u_phone, u_email, u_password_hash, u_role, u_status)
         VALUES ($1, $2, $3, $4, $5, 'provider', 'active')
         ON CONFLICT (u_email) DO UPDATE SET u_status = 'active'
         RETURNING u_id`,
        [p.fName, p.lName, p.phone, p.email, hash]
      );
      const uId = Number(uRes.rows[0].u_id);

      const spRes = await tx.query<{ sr_id: number }>(
        `INSERT INTO service_provider (u_id, sr_bio, sr_years_of_ex, sr_availability_st, sr_avg_rating, sr_total_com_jobs, sr_is_online, sr_verification_status)
         VALUES ($1, $2, $3, 'available', $4, $5, TRUE, 'approved')
         ON CONFLICT (u_id) DO UPDATE SET sr_verification_status = 'approved', sr_is_online = TRUE
         RETURNING sr_id`,
        [uId, p.bio, p.years, p.rating, p.jobs]
      );
      const srId = Number(spRes.rows[0].sr_id);

      await tx.query(
        `INSERT INTO provider_services (sr_id, se_id, prs_ex_years, prs_price_from, prs_price_to, prs_is_active)
         VALUES ($1, $2, $3, $4, $5, TRUE)
         ON CONFLICT (sr_id, se_id) DO NOTHING`,
        [srId, p.seId, p.years, p.priceFrom, p.priceTo]
      );

      // Register geo coordinates in Redis for nearest-provider distance calculation
      try {
        await redisStore.geoAdd('providers:geo', p.lng, p.lat, String(srId));
        await redisStore.hSet(`provider:work_area:${srId}`, {
          city: p.city,
          area: p.area,
          lat: String(p.lat),
          lng: String(p.lng),
          radius_km: '15',
        });
      } catch {
        // Non-fatal if Redis is unavailable during DB-only init.
      }
    }
  });
}

interface AswanSeedProvider {
  tech_id: number;
  f_name: string;
  l_name: string;
  service_type: string;
  se_id: number;
  n_jobs: number;
  years: number;
  avg_rating: number;
  avg_price: number;
  price_from: number;
  price_to: number;
  avg_response: number;
  governorate: string;
  city: string;
  area: string;
}

const ASWAN_COORDS: Record<string, { lat: number; lng: number }> = {
  'أسوان': { lat: 24.0889, lng: 32.8998 },
  'كوم أمبو': { lat: 24.4767, lng: 32.9456 },
  'إدفو': { lat: 24.9781, lng: 32.8758 },
  'دراو': { lat: 24.4006, lng: 32.9278 },
  'نصر النوبة': { lat: 24.5396, lng: 32.9718 },
  'أبو سمبل': { lat: 22.3372, lng: 31.6258 },
};

function loadAswanProvidersJson(): AswanSeedProvider[] {
  try {
    const filePath = resolveDatabaseFile('aswan_providers.json');
    const raw = fs.readFileSync(filePath, 'utf8');
    return JSON.parse(raw) as AswanSeedProvider[];
  } catch (err) {
    logger.warn({ error: (err as Error).message }, 'Could not load database/aswan_providers.json');
    return [];
  }
}

async function syncAswanProvidersToDbAndRedis(db: DbClient, force = false): Promise<void> {
  const aswanList = loadAswanProvidersJson();
  if (aswanList.length === 0) return;

  const existingCountRes = await db.query<{ cnt: string }>(
    `SELECT COUNT(*)::text AS cnt FROM users WHERE u_email LIKE 'aswan_%@san3a.app'`
  );
  const existingCount = Number(existingCountRes.rows[0]?.cnt ?? 0);

  if (existingCount < aswanList.length || force) {
    logger.info(`Seeding ${aswanList.length} Aswan craftsmen into PostgreSQL...`);
    const provPassHash = await bcrypt.hash('Provider123', 10);

    await withTransaction(async (tx) => {
      for (const p of aswanList) {
        const email = `aswan_${p.tech_id}@san3a.app`;
        const phone = `015${String(p.tech_id).padStart(8, '0')}`;
        const bio = `Verified ${p.service_type.replace(/_/g, ' ')} craftsman serving ${p.area}, ${p.city}, ${p.governorate}.`;

        const uRes = await tx.query<{ u_id: number }>(
          `INSERT INTO users (u_f_name, u_l_name, u_phone, u_email, u_password_hash, u_role, u_status)
           VALUES ($1, $2, $3, $4, $5, 'provider', 'active')
           ON CONFLICT (u_email) DO UPDATE SET u_status = 'active'
           RETURNING u_id`,
          [p.f_name, p.l_name, phone, email, provPassHash]
        );
        const uId = Number(uRes.rows[0].u_id);

        const spRes = await tx.query<{ sr_id: number }>(
          `INSERT INTO service_provider (u_id, sr_bio, sr_years_of_ex, sr_availability_st, sr_avg_rating, sr_total_com_jobs, sr_is_online, sr_verification_status)
           VALUES ($1, $2, $3, 'available', $4, $5, TRUE, 'approved')
           ON CONFLICT (u_id) DO UPDATE SET sr_verification_status = 'approved', sr_is_online = TRUE
           RETURNING sr_id`,
          [uId, bio, p.years, p.avg_rating, p.n_jobs]
        );
        const srId = Number(spRes.rows[0].sr_id);

        await tx.query(
          `INSERT INTO provider_services (sr_id, se_id, prs_ex_years, prs_price_from, prs_price_to, prs_is_active)
           VALUES ($1, $2, $3, $4, $5, TRUE)
           ON CONFLICT (sr_id, se_id) DO NOTHING`,
          [srId, p.se_id, p.years, p.price_from, p.price_to]
        );
      }
    });
  }

  // Always hydrate Redis work areas for Aswan providers so in-memory Redis stays populated after restarts
  try {
    const { rows } = await db.query<{ sr_id: number; u_email: string }>(
      `SELECT sp.sr_id, u.u_email
       FROM service_provider sp
       JOIN users u ON u.u_id = sp.u_id
       WHERE u.u_email LIKE 'aswan_%@san3a.app'`
    );
    const byTechId = new Map(aswanList.map((p) => [p.tech_id, p]));
    for (const r of rows) {
      const match = r.u_email.match(/^aswan_(\d+)@san3a\.app$/);
      if (!match) continue;
      const p = byTechId.get(Number(match[1]));
      if (!p) continue;
      const coords = ASWAN_COORDS[p.city] ?? ASWAN_COORDS['أسوان'];
      await redisStore.geoAdd('providers:geo', coords.lng, coords.lat, String(r.sr_id));
      await redisStore.hSet(`provider:work_area:${r.sr_id}`, {
        governorate: p.governorate,
        city: p.city,
        area: p.area,
        lat: String(coords.lat),
        lng: String(coords.lng),
        radius_km: '20',
      });
    }
  } catch {
    // Non-fatal if Redis is unavailable during DB-only init.
  }
}

export async function ensureDatabaseReady(
  db: DbClient,
  options: { force?: boolean } = {}
): Promise<void> {
  await db.query('SELECT 1');

  const checkRes = await db.query<{ tbl: string | null }>(
    `SELECT to_regclass('public.service_categories')::text AS tbl`
  );
  const schemaMissing = !checkRes.rows[0]?.tbl;

  if (schemaMissing || options.force) {
    logger.info('Applying database/schema.sql...');
    const schemaSql = fs.readFileSync(resolveDatabaseFile('schema.sql'), 'utf8');
    await db.query(schemaSql);

    logger.info('Applying database/seed.sql...');
    const seedSql = fs.readFileSync(resolveDatabaseFile('seed.sql'), 'utf8');
    await db.query(seedSql);
  }

  // Ensure AI recommendation_logs table exists even on databases initialized before AI integration
  await db.query(`
    CREATE TABLE IF NOT EXISTS recommendation_logs (
      rec_id           BIGSERIAL PRIMARY KEY,
      u_id             BIGINT REFERENCES users(u_id) ON DELETE SET NULL,
      se_id            BIGINT REFERENCES services(se_id) ON DELETE SET NULL,
      service_type     VARCHAR(80) NOT NULL,
      governorate      VARCHAR(100),
      city             VARCHAR(100),
      area             VARCHAR(100),
      problem_text     TEXT,
      quoted_total_egp NUMERIC(10, 2),
      top_k            INTEGER NOT NULL DEFAULT 5,
      results_json     JSONB NOT NULL DEFAULT '[]'::jsonb,
      model_version    VARCHAR(60) NOT NULL DEFAULT 'heuristic_v1',
      created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
    );
    CREATE INDEX IF NOT EXISTS idx_recommendation_logs_u_created ON recommendation_logs(u_id, created_at DESC);
    CREATE INDEX IF NOT EXISTS idx_recommendation_logs_service ON recommendation_logs(service_type, created_at DESC);
  `);

  // Always ensure demo accounts & sample providers exist idempotently
  const demoCheck = await db.query<{ u_id: number }>(
    `SELECT u_id FROM users WHERE u_email = 'customer@san3a.app' LIMIT 1`
  );
  if (demoCheck.rows.length === 0 || options.force) {
    logger.info('Seeding demo customer, admin, and verified providers...');
    await seedAppDemoData(db);
  } else {
    // Remove legacy admin@san3a.app and keep admin1@gmail.com synced on existing databases
    await db.query(`DELETE FROM users WHERE u_email = 'admin@san3a.app' AND u_role = 'admin'`);
    const adminPassHash = await bcrypt.hash('admin123456789', 10);
    await db.query(
      `INSERT INTO users (u_f_name, u_l_name, u_phone, u_email, u_password_hash, u_role, u_status)
       VALUES ('Admin', 'San3a', '01099990000', 'admin1@gmail.com', $1, 'admin', 'active')
       ON CONFLICT (u_email) DO UPDATE SET u_password_hash = $1, u_role = 'admin', u_status = 'active'`,
      [adminPassHash]
    );
  }

  // Ensure all 148 Aswan craftsmen exist in PostgreSQL & Redis idempotently
  await syncAswanProvidersToDbAndRedis(db, options.force);

  logger.info('PostgreSQL database schema & seed data verified');
}
