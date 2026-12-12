import { DbClient } from '../../config/database';
import { env } from '../../config/env';
import { logger } from '../../config/logger';
import { RedisStore } from '../../config/redis';

export const COMMISSION_RATE = 0.15;

export type ComplexityLevel = 'simple' | 'medium' | 'hard';

export const COMPLEXITY_FACTORS: Record<ComplexityLevel, number> = {
  simple: 0.9,
  medium: 1.0,
  hard: 1.25,
};

export interface AiCatalogTask {
  job_subcategory: string;
  job_subcategory_ar: string;
  min_duration_minutes: number;
  typical_duration_minutes: number;
  max_duration_minutes: number;
  estimate_basis: 'benchmark' | 'provisional';
}

export interface AiServiceSpec {
  serviceType: string;
  scId: number;
  seId: number;
  nameEn: string;
  nameAr: string;
  hourlyRateEgp: number;
  mlMinutes: number;
  rangeLowMinutes: number;
  rangeHighMinutes: number;
  provisional: boolean;
  tasks: AiCatalogTask[];
}

export const AI_SERVICE_CATALOG: AiServiceSpec[] = [
  {
    serviceType: 'plumbing',
    scId: 1,
    seId: 1,
    nameEn: 'Plumbing',
    nameAr: 'سباكة',
    hourlyRateEgp: 160.0,
    mlMinutes: 76.3,
    rangeLowMinutes: 50.6,
    rangeHighMinutes: 101.6,
    provisional: false,
    tasks: [
      { job_subcategory: 'leaking_faucet', job_subcategory_ar: 'إصلاح تسريب حنفية', min_duration_minutes: 30, typical_duration_minutes: 45, max_duration_minutes: 60, estimate_basis: 'benchmark' },
      { job_subcategory: 'replace_faucet', job_subcategory_ar: 'تغيير حنفية', min_duration_minutes: 60, typical_duration_minutes: 90, max_duration_minutes: 120, estimate_basis: 'benchmark' },
      { job_subcategory: 'unclog_sink', job_subcategory_ar: 'تسليك حوض أو صرف', min_duration_minutes: 30, typical_duration_minutes: 60, max_duration_minutes: 90, estimate_basis: 'benchmark' },
      { job_subcategory: 'unclog_toilet', job_subcategory_ar: 'تسليك قاعدة حمام', min_duration_minutes: 15, typical_duration_minutes: 35, max_duration_minutes: 60, estimate_basis: 'benchmark' },
      { job_subcategory: 'replace_toilet', job_subcategory_ar: 'تركيب أو تغيير قاعدة حمام', min_duration_minutes: 120, typical_duration_minutes: 180, max_duration_minutes: 240, estimate_basis: 'benchmark' },
      { job_subcategory: 'repair_running_toilet', job_subcategory_ar: 'إصلاح سيفون لا يتوقف', min_duration_minutes: 30, typical_duration_minutes: 60, max_duration_minutes: 90, estimate_basis: 'benchmark' },
      { job_subcategory: 'leaking_pipe', job_subcategory_ar: 'إصلاح تسريب ماسورة ظاهرة', min_duration_minutes: 60, typical_duration_minutes: 120, max_duration_minutes: 180, estimate_basis: 'benchmark' },
      { job_subcategory: 'replace_showerhead', job_subcategory_ar: 'تغيير سماعة دش', min_duration_minutes: 15, typical_duration_minutes: 20, max_duration_minutes: 30, estimate_basis: 'benchmark' },
      { job_subcategory: 'low_water_pressure', job_subcategory_ar: 'تشخيص ضعف ضغط المياه', min_duration_minutes: 60, typical_duration_minutes: 120, max_duration_minutes: 240, estimate_basis: 'benchmark' },
      { job_subcategory: 'install_sink', job_subcategory_ar: 'تركيب حوض', min_duration_minutes: 90, typical_duration_minutes: 150, max_duration_minutes: 240, estimate_basis: 'benchmark' },
    ],
  },
  {
    serviceType: 'electrical',
    scId: 2,
    seId: 2,
    nameEn: 'Electrical',
    nameAr: 'كهرباء',
    hourlyRateEgp: 160.0,
    mlMinutes: 82.2,
    rangeLowMinutes: 50.3,
    rangeHighMinutes: 113.8,
    provisional: false,
    tasks: [
      { job_subcategory: 'replace_outlet', job_subcategory_ar: 'تغيير بريزة', min_duration_minutes: 20, typical_duration_minutes: 40, max_duration_minutes: 60, estimate_basis: 'benchmark' },
      { job_subcategory: 'replace_switch', job_subcategory_ar: 'تغيير مفتاح كهرباء', min_duration_minutes: 20, typical_duration_minutes: 30, max_duration_minutes: 45, estimate_basis: 'benchmark' },
      { job_subcategory: 'install_light', job_subcategory_ar: 'تركيب نجفة أو وحدة إضاءة', min_duration_minutes: 30, typical_duration_minutes: 60, max_duration_minutes: 90, estimate_basis: 'benchmark' },
      { job_subcategory: 'install_ceiling_fan', job_subcategory_ar: 'تركيب مروحة سقف', min_duration_minutes: 90, typical_duration_minutes: 135, max_duration_minutes: 180, estimate_basis: 'benchmark' },
      { job_subcategory: 'breaker_repair', job_subcategory_ar: 'تغيير قاطع كهرباء', min_duration_minutes: 60, typical_duration_minutes: 90, max_duration_minutes: 120, estimate_basis: 'benchmark' },
      { job_subcategory: 'dead_outlet_diagnosis', job_subcategory_ar: 'كشف عطل بريزة أو دائرة', min_duration_minutes: 60, typical_duration_minutes: 120, max_duration_minutes: 180, estimate_basis: 'benchmark' },
      { job_subcategory: 'add_outlet', job_subcategory_ar: 'تركيب بريزة جديدة', min_duration_minutes: 120, typical_duration_minutes: 180, max_duration_minutes: 240, estimate_basis: 'benchmark' },
      { job_subcategory: 'short_circuit', job_subcategory_ar: 'تشخيص وإصلاح قفلة كهرباء', min_duration_minutes: 60, typical_duration_minutes: 120, max_duration_minutes: 240, estimate_basis: 'benchmark' },
      { job_subcategory: 'replace_panel', job_subcategory_ar: 'تغيير لوحة كهرباء', min_duration_minutes: 360, typical_duration_minutes: 480, max_duration_minutes: 600, estimate_basis: 'benchmark' },
    ],
  },
  {
    serviceType: 'carpentry',
    scId: 3,
    seId: 4,
    nameEn: 'Carpentry',
    nameAr: 'نجارة',
    hourlyRateEgp: 158.33,
    mlMinutes: 127.1,
    rangeLowMinutes: 62.9,
    rangeHighMinutes: 196.2,
    provisional: false,
    tasks: [
      { job_subcategory: 'door_adjust', job_subcategory_ar: 'ضبط باب بيحك أو لا يغلق', min_duration_minutes: 30, typical_duration_minutes: 60, max_duration_minutes: 90, estimate_basis: 'benchmark' },
      { job_subcategory: 'replace_door_handle', job_subcategory_ar: 'تغيير مقبض باب', min_duration_minutes: 20, typical_duration_minutes: 30, max_duration_minutes: 45, estimate_basis: 'benchmark' },
      { job_subcategory: 'door_slab', job_subcategory_ar: 'تغيير ضلفة باب داخلية', min_duration_minutes: 120, typical_duration_minutes: 180, max_duration_minutes: 240, estimate_basis: 'benchmark' },
      { job_subcategory: 'cabinet_hinge', job_subcategory_ar: 'ضبط أو تغيير مفصلات دولاب', min_duration_minutes: 20, typical_duration_minutes: 40, max_duration_minutes: 60, estimate_basis: 'benchmark' },
      { job_subcategory: 'shelf_install', job_subcategory_ar: 'تركيب رف حائط', min_duration_minutes: 30, typical_duration_minutes: 60, max_duration_minutes: 90, estimate_basis: 'benchmark' },
      { job_subcategory: 'cabinet_repair', job_subcategory_ar: 'إصلاح درج أو ضلفة دولاب', min_duration_minutes: 45, typical_duration_minutes: 90, max_duration_minutes: 180, estimate_basis: 'benchmark' },
      { job_subcategory: 'wood_cut_fit', job_subcategory_ar: 'قص وتركيب قطعة خشب بسيطة', min_duration_minutes: 60, typical_duration_minutes: 120, max_duration_minutes: 180, estimate_basis: 'benchmark' },
    ],
  },
  {
    serviceType: 'painting',
    scId: 4,
    seId: 5,
    nameEn: 'Painting',
    nameAr: 'نقاشة ودهانات',
    hourlyRateEgp: 65.63,
    mlMinutes: 188.3,
    rangeLowMinutes: 106.0,
    rangeHighMinutes: 275.5,
    provisional: false,
    tasks: [
      { job_subcategory: 'paint_one_wall', job_subcategory_ar: 'دهان حائط واحد', min_duration_minutes: 60, typical_duration_minutes: 90, max_duration_minutes: 120, estimate_basis: 'benchmark' },
      { job_subcategory: 'paint_small_room', job_subcategory_ar: 'دهان غرفة صغيرة', min_duration_minutes: 240, typical_duration_minutes: 360, max_duration_minutes: 480, estimate_basis: 'benchmark' },
      { job_subcategory: 'paint_bedroom', job_subcategory_ar: 'دهان غرفة نوم متوسطة', min_duration_minutes: 360, typical_duration_minutes: 480, max_duration_minutes: 600, estimate_basis: 'benchmark' },
      { job_subcategory: 'paint_ceiling', job_subcategory_ar: 'دهان سقف غرفة', min_duration_minutes: 180, typical_duration_minutes: 240, max_duration_minutes: 360, estimate_basis: 'benchmark' },
      { job_subcategory: 'wall_crack_repair', job_subcategory_ar: 'معالجة شروخ بسيطة', min_duration_minutes: 60, typical_duration_minutes: 120, max_duration_minutes: 180, estimate_basis: 'benchmark' },
      { job_subcategory: 'wall_patch', job_subcategory_ar: 'ترميم جزء صغير من الحائط', min_duration_minutes: 60, typical_duration_minutes: 90, max_duration_minutes: 120, estimate_basis: 'benchmark' },
      { job_subcategory: 'trim_touchup', job_subcategory_ar: 'تجديد دهان أبواب أو حلق', min_duration_minutes: 60, typical_duration_minutes: 120, max_duration_minutes: 180, estimate_basis: 'benchmark' },
    ],
  },
  {
    serviceType: 'ac_repair',
    scId: 5,
    seId: 6,
    nameEn: 'AC Repair',
    nameAr: 'صيانة وتصليح تكييفات',
    hourlyRateEgp: 141.67,
    mlMinutes: 143.2,
    rangeLowMinutes: 93.2,
    rangeHighMinutes: 193.6,
    provisional: false,
    tasks: [
      { job_subcategory: 'ac_cleaning', job_subcategory_ar: 'تنظيف تكييف سبليت', min_duration_minutes: 60, typical_duration_minutes: 90, max_duration_minutes: 120, estimate_basis: 'provisional' },
      { job_subcategory: 'ac_drain_block', job_subcategory_ar: 'تسليك صرف التكييف', min_duration_minutes: 30, typical_duration_minutes: 60, max_duration_minutes: 90, estimate_basis: 'provisional' },
      { job_subcategory: 'ac_capacitor', job_subcategory_ar: 'تغيير كابستور', min_duration_minutes: 30, typical_duration_minutes: 60, max_duration_minutes: 90, estimate_basis: 'provisional' },
      { job_subcategory: 'ac_thermostat', job_subcategory_ar: 'تغيير حساس أو ترموستات', min_duration_minutes: 45, typical_duration_minutes: 75, max_duration_minutes: 120, estimate_basis: 'provisional' },
      { job_subcategory: 'ac_leak_diagnosis', job_subcategory_ar: 'كشف تسريب فريون', min_duration_minutes: 60, typical_duration_minutes: 120, max_duration_minutes: 180, estimate_basis: 'provisional' },
      { job_subcategory: 'ac_refrigerant_charge', job_subcategory_ar: 'شحن فريون بعد الكشف والإصلاح', min_duration_minutes: 60, typical_duration_minutes: 90, max_duration_minutes: 150, estimate_basis: 'provisional' },
      { job_subcategory: 'ac_weak_cooling', job_subcategory_ar: 'تشخيص ضعف التبريد', min_duration_minutes: 45, typical_duration_minutes: 90, max_duration_minutes: 150, estimate_basis: 'provisional' },
      { job_subcategory: 'ac_installation', job_subcategory_ar: 'فك وتركيب تكييف سبليت', min_duration_minutes: 120, typical_duration_minutes: 180, max_duration_minutes: 300, estimate_basis: 'provisional' },
    ],
  },
  {
    serviceType: 'cleaning',
    scId: 6,
    seId: 7,
    nameEn: 'Cleaning',
    nameAr: 'تنظيف',
    hourlyRateEgp: 81.25,
    mlMinutes: 60.9,
    rangeLowMinutes: 39.4,
    rangeHighMinutes: 81.9,
    provisional: false,
    tasks: [
      { job_subcategory: 'small_apartment', job_subcategory_ar: 'تنظيف شقة صغيرة', min_duration_minutes: 120, typical_duration_minutes: 180, max_duration_minutes: 240, estimate_basis: 'provisional' },
      { job_subcategory: 'medium_apartment', job_subcategory_ar: 'تنظيف شقة متوسطة', min_duration_minutes: 180, typical_duration_minutes: 240, max_duration_minutes: 360, estimate_basis: 'provisional' },
      { job_subcategory: 'large_apartment', job_subcategory_ar: 'تنظيف شقة كبيرة', min_duration_minutes: 240, typical_duration_minutes: 360, max_duration_minutes: 480, estimate_basis: 'provisional' },
      { job_subcategory: 'kitchen_deep_clean', job_subcategory_ar: 'تنظيف عميق للمطبخ', min_duration_minutes: 90, typical_duration_minutes: 150, max_duration_minutes: 240, estimate_basis: 'provisional' },
      { job_subcategory: 'bathroom_clean', job_subcategory_ar: 'تنظيف حمام', min_duration_minutes: 45, typical_duration_minutes: 60, max_duration_minutes: 90, estimate_basis: 'provisional' },
      { job_subcategory: 'windows_clean', job_subcategory_ar: 'تنظيف شبابيك', min_duration_minutes: 60, typical_duration_minutes: 120, max_duration_minutes: 180, estimate_basis: 'provisional' },
      { job_subcategory: 'post_maintenance_clean', job_subcategory_ar: 'تنظيف بعد أعمال صيانة', min_duration_minutes: 90, typical_duration_minutes: 180, max_duration_minutes: 300, estimate_basis: 'provisional' },
    ],
  },
];

const BY_TYPE = new Map(AI_SERVICE_CATALOG.map((s) => [s.serviceType, s]));
const BY_SE_ID = new Map(AI_SERVICE_CATALOG.map((s) => [s.seId, s]));

const SERVICE_ALIASES: Record<string, string> = {
  plumbing: 'plumbing',
  plumber: 'plumbing',
  electrical: 'electrical',
  electrician: 'electrical',
  electricity: 'electrical',
  carpentry: 'carpentry',
  carpenter: 'carpentry',
  painting: 'painting',
  painter: 'painting',
  ac_repair: 'ac_repair',
  ac: 'ac_repair',
  cleaning: 'cleaning',
  cleaner: 'cleaning',
};

// Seed SQL has se_id=3 as Ceiling Fan & Lighting Setup under sc_id=2 (Electrical).
const SE_ID_ALIASES: Record<number, string> = {
  3: 'electrical',
};

const NAME_PATTERNS: Array<[RegExp, string]> = [
  [/plumb|pipe|leak|faucet|سباك|مواسير|تسريب/i, 'plumbing'],
  [/electr|wire|socket|switch|fan|light|كهرب|سلك|فيشة|مروحة|نجفة/i, 'electrical'],
  [/carpent|wood|door|cabinet|lock|key|نجار|خشب|كالون|باب|مقبض/i, 'carpentry'],
  [/paint|wall|ceiling|نقاش|دهان|حائط|سقف/i, 'painting'],
  [/ac|air condition|hvac|freon|تكييف|مكيف/i, 'ac_repair'],
  [/clean|تنظيف|نظافة/i, 'cleaning'],
];

const DIAGNOSIS_RULES: Array<{
  serviceType: string;
  keywords: string[];
  adviceEn: string;
  adviceAr: string;
}> = [
  {
    serviceType: 'plumbing',
    keywords: [
      'leak', 'pipe', 'faucet', 'tap', 'sink', 'toilet', 'drain', 'clog', 'water', 'shower', 'heater', 'valve', 'pressure',
      'سباك', 'سباكة', 'ماسورة', 'مواسير', 'حنفية', 'خلاط', 'حوض', 'تسريب', 'تسرب', 'مياه', 'مية', 'سيفون', 'بلاعة', 'مجاري', 'صرف', 'سخان', 'حمام', 'محبس', 'دش', 'سماعة', 'قاعدة', 'تنشيع',
    ],
    adviceEn: 'Turn off the nearby shut-off valve before the plumber arrives to avoid water damage.',
    adviceAr: 'اقفل محبس المياه الرئيسي أو الفرعي لحين وصول السباك لتجنب زيادة التسريب.',
  },
  {
    serviceType: 'electrical',
    keywords: [
      'electric', 'wire', 'socket', 'outlet', 'switch', 'breaker', 'short', 'spark', 'light', 'lamp', 'power', 'voltage', 'panel', 'fan', 'washer', 'fridge', 'dish', 'satellite',
      'كهربا', 'كهربائي', 'سلك', 'اسلاك', 'فيشة', 'بريزة', 'مفتاح', 'قفلة', 'شورت', 'شرارة', 'لمبة', 'نجفة', 'إضاءة', 'اضاءة', 'قاطع', 'أوتوماتيك', 'كهرباء', 'لوحة', 'مروحة', 'دش', 'ستالايت', 'غسالة', 'تلاجة', 'ثلاجة',
    ],
    adviceEn: 'Keep the circuit breaker switched off if you smell burning or see sparks.',
    adviceAr: 'افصل مفتاح الأوتوماتيك من اللوحة فوراً إذا كان هناك شرارة أو رائحة شياط.',
  },
  {
    serviceType: 'ac_repair',
    keywords: [
      'ac', 'air condition', 'cooling', 'freon', 'compressor', 'split', 'thermostat', 'capacitor',
      'تكييف', 'مكيف', 'تكييفات', 'فريون', 'كمبريسور', 'تبريد', 'سبليت', 'تنقيط', 'مش بيسقع', 'كابستور', 'حساس', 'صرف التكييف',
    ],
    adviceEn: 'Turn off the AC unit until a technician checks refrigerant pressure and filters.',
    adviceAr: 'افصل التكييف عن الكهرباء حتى يتم فحص الفريون ونظافة الفلاتر والوحدة الخارجية.',
  },
  {
    serviceType: 'carpentry',
    keywords: [
      'wood', 'door', 'hinge', 'cabinet', 'cupboard', 'wardrobe', 'shelf', 'table', 'bed', 'drawer', 'lock', 'key', 'handle', 'assemble', 'furniture',
      'نجار', 'نجارة', 'خشب', 'باب', 'شباك', 'دولاب', 'مفصلة', 'مفصلات', 'درج', 'سرير', 'تربيزة', 'ترابيزة', 'كرسي', 'رف', 'كالون', 'كوالين', 'مفتاح', 'مقبض', 'أوكر', 'اوكر', 'ترباس', 'ضلفة', 'بيحك', 'معلق', 'عفش',
    ],
    adviceEn: 'Clear items away from the damaged door or cabinet so repairs can start quickly.',
    adviceAr: 'افضي المكان حوالين الباب أو الدولاب لتسهيل الفك والتركيب بسرعة.',
  },
  {
    serviceType: 'painting',
    keywords: [
      'paint', 'wall', 'ceiling', 'crack', 'putty', 'humidity', 'peeling', 'trim',
      'نقاش', 'نقاشة', 'دهان', 'دهانات', 'حيطة', 'حائط', 'سقف', 'معجون', 'رطوبة', 'تقشير', 'بوية', 'بويه', 'شروخ', 'تشقق', 'ترميم',
    ],
    adviceEn: 'Move fragile furniture away from walls before painting starts.',
    adviceAr: 'ابعد الأثاث القريب من الحائط لتجهيز السطح للمعجون والدهان.',
  },
  {
    serviceType: 'cleaning',
    keywords: [
      'clean', 'sanitize', 'dust', 'carpet', 'sofa', 'stain', 'windows', 'apartment',
      'تنظيف', 'نظافة', 'تعقيم', 'سجاد', 'انتريه', 'مفروشات', 'بقع', 'غسيل', 'شقة', 'شبابيك', 'تراب',
    ],
    adviceEn: 'Mention the number of rooms and whether deep stain removal is required.',
    adviceAr: 'وضّح عدد الغرف وهل مطلوب تنظيف عميق أو غسيل سجاد وانتريه.',
  },
];

const TASK_KEYWORDS: Record<string, Record<string, string[]>> = {
  plumbing: {
    leaking_faucet: ['حنفية', 'خلاط', 'بتسرب', 'بتنقط', 'تنقيط', 'تسريب حنفية', 'faucet', 'tap', 'drip'],
    replace_faucet: ['تغيير حنفية', 'تغيير خلاط', 'تركيب خلاط', 'replace faucet'],
    unclog_sink: ['تسليك حوض', 'حوض مسدود', 'بلاعة', 'صرف الحوض', 'clog', 'unclog', 'drain'],
    unclog_toilet: ['قاعدة مسدودة', 'تسليك قاعدة', 'تسليك حمام', 'toilet clog', 'unclog toilet'],
    replace_toilet: ['تغيير قاعدة', 'تركيب قاعدة', 'replace toilet', 'install toilet'],
    repair_running_toilet: ['سيفون', 'فلاش', 'running toilet', 'flush'],
    leaking_pipe: ['ماسورة', 'مواسير', 'pipe', 'تسريب ماسورة', 'leaking pipe'],
    replace_showerhead: ['دش', 'سماعة', 'shower'],
    low_water_pressure: ['ضغط المياه', 'ضغط المية', 'المية ضعيفة', 'water pressure', 'low pressure'],
    install_sink: ['تركيب حوض', 'install sink'],
  },
  electrical: {
    replace_outlet: ['بريزة', 'فيشة', 'outlet', 'socket'],
    replace_switch: ['مفتاح كهرباء', 'مفتاح نور', 'switch'],
    install_light: ['نجفة', 'لمبة', 'إضاءة', 'اضاءة', 'light', 'lamp', 'chandelier'],
    install_ceiling_fan: ['مروحة', 'ceiling fan', 'fan'],
    breaker_repair: ['قاطع', 'أوتوماتيك', 'breaker', 'fuse'],
    dead_outlet_diagnosis: ['بريزة مش شغالة', 'كهربا قاطعة', 'كشف عطل', 'dead outlet', 'no power'],
    add_outlet: ['بريزة جديدة', 'سحب سلك', 'add outlet'],
    short_circuit: ['قفلة', 'شرارة', 'شورت', 'ماس', 'short circuit', 'spark', 'trip'],
    replace_panel: ['لوحة كهرباء', 'لوحة مفاتيح', 'panel'],
  },
  ac_repair: {
    ac_cleaning: ['تنظيف تكييف', 'غسيل تكييف', 'فلاتر', 'ac clean', 'filter'],
    ac_drain_block: ['تنقيط', 'خرطوم الصرف', 'صرف التكييف', 'drain'],
    ac_capacitor: ['كابستور', 'مكثف', 'كمبريسور', 'capacitor', 'compressor'],
    ac_thermostat: ['ترموستات', 'حساس', 'thermostat', 'sensor'],
    ac_leak_diagnosis: ['تسريب فريون', 'فريون بيسرب', 'freon leak', 'leak'],
    ac_refrigerant_charge: ['شحن فريون', 'ناقص فريون', 'charge', 'refill', 'freon'],
    ac_weak_cooling: ['مش بيسقع', 'ضعف التبريد', 'بيطلع هوا سخن', 'not cooling', 'weak cooling'],
    ac_installation: ['فك وتركيب', 'تركيب تكييف', 'install ac', 'mount'],
  },
  carpentry: {
    door_adjust: ['باب بيحك', 'معلق', 'مش بيقفل', 'ضبط باب', 'كالون', 'مفتاح', 'door adjust', 'stuck', 'lock'],
    replace_door_handle: ['مقبض', 'أوكر', 'اوكر', 'كالون', 'ترباس', 'handle', 'lock', 'key'],
    door_slab: ['ضلفة باب', 'تغيير باب', 'door slab', 'new door'],
    cabinet_hinge: ['مفصلة', 'مفصلات', 'hinge'],
    shelf_install: ['رف', 'أرفف', 'shelf'],
    cabinet_repair: ['درج', 'دولاب', 'ضلفة دولاب', 'مطبخ خشب', 'cabinet', 'drawer', 'wardrobe'],
    wood_cut_fit: ['قص خشب', 'تعديل خشب', 'تربيزة', 'سرير', 'كرسي', 'wood', 'table', 'bed', 'chair'],
  },
  painting: {
    paint_one_wall: ['حيطة', 'حائط واحد', 'جدار', 'one wall'],
    paint_small_room: ['غرفة صغيرة', 'أوضة صغيرة', 'small room'],
    paint_bedroom: ['غرفة نوم', 'أوضة نوم', 'شقة', 'bedroom', 'room'],
    paint_ceiling: ['سقف', 'ceiling'],
    wall_crack_repair: ['شروخ', 'تشقق', 'رطوبة', 'تقشير', 'معجون', 'crack', 'peeling', 'humidity'],
    wall_patch: ['ترميم', 'رقعة', 'patch'],
    trim_touchup: ['أبواب', 'حلق', 'شباك', 'trim', 'touchup'],
  },
  cleaning: {
    small_apartment: ['شقة صغيرة', 'استوديو', 'small apartment'],
    medium_apartment: ['شقة متوسطة', 'شقة', 'medium apartment', 'apartment'],
    large_apartment: ['شقة كبيرة', 'فيلا', 'large apartment'],
    kitchen_deep_clean: ['مطبخ', 'دهون', 'kitchen'],
    bathroom_clean: ['حمام', 'bathroom'],
    windows_clean: ['شبابيك', 'زجاج', 'واجهات', 'windows'],
    post_maintenance_clean: ['بعد صيانة', 'بعد تشطيب', 'تراب', 'post maintenance'],
  },
};

export interface AiQuoteResult {
  service_type: string;
  se_id: number;
  sc_id: number;
  service_name_en: string;
  service_name_ar: string;
  job_subcategory: string | null;
  job_subcategory_ar: string | null;
  complexity_level: ComplexityLevel;
  complexity_factor: number;
  duration_minutes: number;
  range_low_minutes: number;
  range_high_minutes: number;
  predicted_hours: number;
  hours_low: number;
  hours_high: number;
  hourly_rate_egp: number;
  labor_egp: number;
  commission_egp: number;
  commission_rate: number;
  total_egp: number;
  total_low_egp: number;
  total_high_egp: number;
  provisional: boolean;
  pricing_type: 'fixed' | 'hourly';
  pricing_source: string;
  model_version: string;
  source: 'python_ai' | 'ts_fallback';
}

export interface DbProviderCandidate {
  sr_id: number;
  u_id: number;
  technician_id: string;
  technician_name: string;
  avatar_url: string | null;
  is_online: boolean;
  service_type: string;
  se_id: number;
  sc_id: number;
  governorate: string;
  city: string;
  area: string;
  n_jobs: number;
  avg_rating: number;
  bayes_rating: number;
  avg_price: number;
  price_from: number;
  price_to: number;
  avg_response: number;
}

export interface AiRecommendedTech {
  sr_id: number | null;
  u_id: number | null;
  technician_id: string;
  technician_name: string;
  avatar_url: string | null;
  is_online: boolean;
  service_type: string;
  governorate: string | null;
  city: string | null;
  area: string | null;
  n_jobs: number;
  avg_rating: number;
  avg_price: number;
  price_from: number | null;
  price_to: number | null;
  avg_response: number;
  score: number;
  loc_tier: number;
}

export interface AiDiagnosisResult {
  diagnosis: {
    service_type: string;
    se_id: number;
    sc_id: number;
    service_name_en: string;
    service_name_ar: string;
    job_subcategory: string | null;
    job_subcategory_ar: string | null;
    confidence: number;
    urgency: 'high' | 'normal';
    complexity_level: ComplexityLevel;
    complexity_factor: number;
    matched_keywords: string[];
    advice_en: string;
    advice_ar: string;
  };
  quote: AiQuoteResult;
  recommendations: AiRecommendedTech[];
  source: 'python_ai' | 'ts_fallback';
}

export function resolveServiceSpec(input: {
  service_type?: string | null;
  se_id?: number | null;
  sc_id?: number | null;
  service_name?: string | null;
}): AiServiceSpec {
  if (input.service_type) {
    const key = SERVICE_ALIASES[input.service_type.trim().toLowerCase()] ?? input.service_type.trim().toLowerCase();
    const hit = BY_TYPE.get(key);
    if (hit) return hit;
  }
  if (input.se_id) {
    const mappedAlias = SE_ID_ALIASES[input.se_id];
    if (mappedAlias && BY_TYPE.has(mappedAlias)) return BY_TYPE.get(mappedAlias)!;
    const hit = BY_SE_ID.get(input.se_id);
    if (hit) return hit;
  }
  if (input.service_name) {
    for (const [pattern, slug] of NAME_PATTERNS) {
      if (pattern.test(input.service_name)) {
        const hit = BY_TYPE.get(slug);
        if (hit) return hit;
      }
    }
  }
  if (input.sc_id) {
    const byCat = AI_SERVICE_CATALOG.find((s) => s.scId === input.sc_id);
    if (byCat) return byCat;
  }
  return BY_TYPE.get('electrical')!;
}

function findCatalogTask(spec: AiServiceSpec, jobSubcategory?: string | null): AiCatalogTask | null {
  if (!jobSubcategory) return null;
  const key = jobSubcategory.trim();
  return spec.tasks.find((t) => t.job_subcategory === key) ?? null;
}

function matchCatalogTaskFromText(spec: AiServiceSpec, textLower: string): AiCatalogTask | null {
  const rules = TASK_KEYWORDS[spec.serviceType] ?? {};
  let bestKey: string | null = null;
  let bestScore = 0;
  for (const [taskKey, keywords] of Object.entries(rules)) {
    const hits = keywords.filter((kw) => textLower.includes(kw));
    const score = hits.reduce((sum, kw) => sum + (kw.length > 5 ? 2 : 1), 0);
    if (score > bestScore) {
      bestScore = score;
      bestKey = taskKey;
    }
  }
  return bestKey ? findCatalogTask(spec, bestKey) : null;
}

function resolveComplexity(
  complexityLevel?: ComplexityLevel | null,
  complexityFactor?: number | null
): { level: ComplexityLevel; factor: number } {
  if (complexityLevel && complexityLevel in COMPLEXITY_FACTORS) {
    return { level: complexityLevel, factor: COMPLEXITY_FACTORS[complexityLevel] };
  }
  const f = Math.max(0.5, Math.min(3.0, complexityFactor ?? 1.0));
  if (f <= 0.94) return { level: 'simple', factor: f };
  if (f >= 1.15) return { level: 'hard', factor: f };
  return { level: 'medium', factor: f };
}

async function callPythonAi<T>(path: string, method: 'GET' | 'POST', body?: unknown): Promise<T | null> {
  try {
    const res = await fetch(`${env.AI_SERVICE_URL.replace(/\/$/, '')}${path}`, {
      method,
      headers: {
        'Content-Type': 'application/json',
        'X-Internal-API-Key': env.AI_INTERNAL_API_KEY,
      },
      body: body !== undefined ? JSON.stringify(body) : undefined,
      signal: AbortSignal.timeout(3000),
    });
    if (!res.ok) {
      logger.warn(`Python AI ${path} returned HTTP ${res.status}`);
      return null;
    }
    return (await res.json()) as T;
  } catch (err) {
    logger.debug(
      { error: (err as Error).message },
      `Python AI unreachable on ${path}; using TypeScript fallback`
    );
    return null;
  }
}

export function buildFallbackQuote(
  spec: AiServiceSpec,
  options: {
    job_subcategory?: string | null;
    complexity_level?: ComplexityLevel | null;
    pricing_type?: 'fixed' | 'hourly';
    complexity_factor?: number;
  } = {}
): AiQuoteResult {
  const { level, factor } = resolveComplexity(options.complexity_level, options.complexity_factor);
  const task = findCatalogTask(spec, options.job_subcategory);

  let scale = factor;
  if (task && spec.tasks.length > 0) {
    const refMean = spec.tasks.reduce((sum, t) => sum + t.typical_duration_minutes, 0) / spec.tasks.length;
    scale *= task.typical_duration_minutes / Math.max(refMean, 1);
  }

  const durMin = Math.round(Math.min(Math.max(spec.mlMinutes * scale, 5), 24 * 60) * 10) / 10;
  const loMin = Math.round(Math.min(Math.max(spec.rangeLowMinutes * scale, 5), durMin) * 10) / 10;
  const hiMin = Math.round(Math.max(Math.min(spec.rangeHighMinutes * scale, 24 * 60), durMin) * 10) / 10;

  const hours = Math.round((durMin / 60) * 100) / 100;
  const hoursLow = Math.round((loMin / 60) * 100) / 100;
  const hoursHigh = Math.round((hiMin / 60) * 100) / 100;

  const calc = (mins: number) => {
    const labor = spec.hourlyRateEgp * (mins / 60);
    const comm = labor * COMMISSION_RATE;
    return {
      labor: Math.round(labor * 100) / 100,
      comm: Math.round(comm * 100) / 100,
      total: Math.round((labor + comm) * 100) / 100,
    };
  };

  const mid = calc(durMin);
  const lo = calc(loMin);
  const hi = calc(hiMin);

  return {
    service_type: spec.serviceType,
    se_id: spec.seId,
    sc_id: spec.scId,
    service_name_en: spec.nameEn,
    service_name_ar: spec.nameAr,
    job_subcategory: task?.job_subcategory ?? null,
    job_subcategory_ar: task?.job_subcategory_ar ?? null,
    complexity_level: level,
    complexity_factor: factor,
    duration_minutes: durMin,
    range_low_minutes: loMin,
    range_high_minutes: hiMin,
    predicted_hours: hours,
    hours_low: hoursLow,
    hours_high: hoursHigh,
    hourly_rate_egp: spec.hourlyRateEgp,
    labor_egp: mid.labor,
    commission_egp: mid.comm,
    commission_rate: COMMISSION_RATE,
    total_egp: mid.total,
    total_low_egp: lo.total,
    total_high_egp: hi.total,
    provisional: spec.provisional,
    pricing_type: options.pricing_type ?? 'fixed',
    pricing_source: task ? 'ts_duration_task_fallback' : 'ts_duration_fallback',
    model_version: 'ts_duration_v2',
    source: 'ts_fallback',
  };
}

export async function fetchDbCandidates(
  db: DbClient,
  redis: RedisStore,
  spec: AiServiceSpec
): Promise<DbProviderCandidate[]> {
  try {
    const { rows } = await db.query<{
      sr_id: number;
      u_id: number;
      full_name: string;
      u_profile_image: string | null;
      sr_is_online: boolean;
      sr_avg_rating: string | number;
      sr_total_com_jobs: number;
      se_id: number;
      sc_id: number;
      prs_price_from: string | number;
      prs_price_to: string | number;
    }>(
      `SELECT DISTINCT ON (sp.sr_id)
         sp.sr_id,
         u.u_id,
         (u.u_f_name || ' ' || u.u_l_name) AS full_name,
         u.u_profile_image,
         sp.sr_is_online,
         sp.sr_avg_rating,
         sp.sr_total_com_jobs,
         ps.se_id,
         s.sc_id,
         ps.prs_price_from,
         ps.prs_price_to
       FROM service_provider sp
       JOIN users u ON u.u_id = sp.u_id
       JOIN provider_services ps ON ps.sr_id = sp.sr_id AND ps.prs_is_active = TRUE
       JOIN services s ON s.se_id = ps.se_id
       WHERE u.u_status = 'active'
         AND sp.sr_verification_status IN ('approved', 'verified')
         AND (ps.se_id = $1 OR s.sc_id = $2)
       ORDER BY sp.sr_id, (ps.se_id = $1) DESC, sp.sr_avg_rating DESC
       LIMIT 300`,
      [spec.seId, spec.scId]
    );

    const enriched: DbProviderCandidate[] = [];
    for (const r of rows) {
      let city = '';
      let area = '';
      let governorate = 'Beheira';
      try {
        const wa = await redis.hGetAll(`provider:work_area:${r.sr_id}`);
        city = wa.city || '';
        area = wa.area || '';
        governorate = wa.governorate || wa.area || 'Beheira';
      } catch {
        // Non-fatal if Redis doesn't have work area hash yet
      }
      const pFrom = Number(r.prs_price_from || 200);
      const pTo = Number(r.prs_price_to || pFrom * 1.4);
      const avgPrice = Math.round(((pFrom + pTo) / 2) * 100) / 100;
      const rating = Number(r.sr_avg_rating || 4.5);
      const jobs = Number(r.sr_total_com_jobs || 0);
      const bayes = Math.round(((jobs * rating + 5 * 4.4) / (jobs + 5)) * 1000) / 1000;

      enriched.push({
        sr_id: Number(r.sr_id),
        u_id: Number(r.u_id),
        technician_id: String(r.sr_id),
        technician_name: r.full_name,
        avatar_url: r.u_profile_image,
        is_online: Boolean(r.sr_is_online),
        service_type: spec.serviceType,
        se_id: Number(r.se_id),
        sc_id: Number(r.sc_id),
        governorate,
        city,
        area,
        n_jobs: jobs,
        avg_rating: rating,
        bayes_rating: bayes,
        avg_price: avgPrice,
        price_from: pFrom,
        price_to: pTo,
        avg_response: r.sr_is_online ? 10 : 22,
      });
    }
    return enriched;
  } catch (err) {
    logger.warn(
      { error: (err as Error).message },
      'Failed fetching DB technician candidates for AI recommender'
    );
    return [];
  }
}

function normalizeLocationText(raw?: string | null): string {
  if (!raw) return '';
  const cleaned = raw
    .trim()
    .toLowerCase()
    .replace(/[أإآ]/g, 'ا')
    .replace(/ة/g, 'ه')
    .replace(/ى/g, 'ي')
    .replace(/[,،]+/g, ' ')
    .replace(/\s+/g, ' ');
  const aliases: Array<[RegExp, string]> = [
    [/^(?:ال)?(?:اسوان|aswan)$/, 'اسوان'],
    [/^(?:ال)?(?:بحيره|beheira)$/, 'بحيره'],
    [/^(?:ال)?(?:قاهره|cairo)$/, 'قاهره'],
    [/^(?:ال)?(?:جيزه|giza)$/, 'جيزه'],
    [/^(?:ال)?(?:اسكندريه|alexandria)$/, 'اسكندريه'],
    [/^(?:ال)?(?:سوهاج|sohag)$/, 'سوهاج'],
    [/edfu|ادفو/, 'ادفو'],
    [/kom ombo|كوم امبو/, 'كوم امبو'],
    [/daraw|دراو/, 'دراو'],
    [/nasr el noba|نصر النوبه/, 'نصر النوبه'],
    [/abu simbel|ابو سمبل/, 'ابو سمبل'],
    [/mahmoudeya|محموديه/, 'محموديه'],
    [/damanhour|دمنهور/, 'دمنهور'],
  ];
  for (const [re, canonical] of aliases) {
    if (re.test(cleaned)) return canonical;
  }
  return cleaned.replace(/^ال/, '');
}

function locationTokens(raw?: string | null): string[] {
  if (!raw) return [];
  const cleaned = raw
    .trim()
    .toLowerCase()
    .replace(/[أإآ]/g, 'ا')
    .replace(/ة/g, 'ه')
    .replace(/ى/g, 'ي')
    .replace(/[,،]+/g, ' ');
  const tokens = new Set<string>();
  const whole = normalizeLocationText(cleaned);
  if (whole) tokens.add(whole);
  if (/aswan|اسوان/.test(cleaned)) tokens.add('اسوان');
  if (/beheira|بحيره/.test(cleaned)) tokens.add('بحيره');
  if (/cairo|قاهره/.test(cleaned)) tokens.add('قاهره');
  if (/giza|جيزه/.test(cleaned)) tokens.add('جيزه');
  if (/edfu|ادفو/.test(cleaned)) tokens.add('ادفو');
  if (/kom ombo|كوم امبو/.test(cleaned)) tokens.add('كوم امبو');
  if (/daraw|دراو/.test(cleaned)) tokens.add('دراو');
  if (/nasr el noba|نصر النوبه/.test(cleaned)) tokens.add('نصر النوبه');
  if (/abu simbel|ابو سمبل/.test(cleaned)) tokens.add('ابو سمبل');
  if (/mahmoudeya|محموديه/.test(cleaned)) tokens.add('محموديه');
  if (/damanhour|دمنهور/.test(cleaned)) tokens.add('دمنهور');
  for (const part of cleaned.split(/\s+/).filter(Boolean)) {
    const norm = normalizeLocationText(part);
    if (norm) tokens.add(norm);
  }
  return [...tokens];
}

function matchesLocationField(queryRaw: string | null | undefined, candidateRaw: string | null | undefined): boolean {
  if (!queryRaw || !candidateRaw) return false;
  const qNorm = normalizeLocationText(queryRaw);
  const cNorm = normalizeLocationText(candidateRaw);
  if (!qNorm || !cNorm) return false;
  if (qNorm === cNorm || qNorm.includes(cNorm) || cNorm.includes(qNorm)) return true;
  const qTokens = locationTokens(queryRaw);
  const cTokens = new Set(locationTokens(candidateRaw));
  return qTokens.some((t) => cTokens.has(t));
}

function rankCandidatesFallback(
  candidates: DbProviderCandidate[],
  options: { governorate?: string | null; city?: string | null; area?: string | null; predictedPrice: number; topK: number }
): AiRecommendedTech[] {
  if (candidates.length === 0) return [];
  const maxResp = Math.max(...candidates.map((c) => c.avg_response));
  const minResp = Math.min(...candidates.map((c) => c.avg_response));

  const scored = candidates.map((c) => {
    const inGov =
      matchesLocationField(options.governorate, c.governorate) ||
      matchesLocationField(options.area, c.governorate);
    const inCity =
      matchesLocationField(options.city, c.city) ||
      matchesLocationField(options.governorate, c.city) ||
      matchesLocationField(options.area, c.city);
    const inArea =
      matchesLocationField(options.area, c.area) ||
      matchesLocationField(options.city, c.area);
    const locTier = inArea ? 3 : inCity ? 2 : inGov ? 1 : 0;

    const sRating = Math.max(0, Math.min(1, (c.bayes_rating - 1) / 4));
    const hasLocationFilter = Boolean(options.governorate || options.city || options.area);
    const sLoc = hasLocationFilter ? ({ 3: 1.0, 2: 0.7, 1: 0.3, 0: 0.0 }[locTier] ?? 0) : 0.5;
    const sPrice =
      options.predictedPrice > 0
        ? 1 - Math.min(Math.abs(c.avg_price - options.predictedPrice) / options.predictedPrice, 1)
        : 0.5;
    const sSpeed = 1 - (c.avg_response - minResp) / (maxResp - minResp + 1e-9);
    const score = Math.round((0.4 * sRating + 0.25 * sLoc + 0.2 * sPrice + 0.15 * sSpeed) * 100) / 100;

    return {
      sr_id: c.sr_id,
      u_id: c.u_id,
      technician_id: c.technician_id,
      technician_name: c.technician_name,
      avatar_url: c.avatar_url,
      is_online: c.is_online,
      service_type: c.service_type,
      governorate: c.governorate || null,
      city: c.city || null,
      area: c.area || null,
      n_jobs: c.n_jobs,
      avg_rating: Math.round(c.avg_rating * 100) / 100,
      avg_price: c.avg_price,
      price_from: c.price_from,
      price_to: c.price_to,
      avg_response: c.avg_response,
      score,
      loc_tier: locTier,
    };
  });

  scored.sort((a, b) => (b.loc_tier !== a.loc_tier ? b.loc_tier - a.loc_tier : b.score - a.score));
  return scored.slice(0, options.topK);
}

function diagnoseFallback(input: {
  problem_text?: string;
  service_type?: string | null;
  se_id?: number | null;
  sc_id?: number | null;
  job_subcategory?: string | null;
  complexity_level?: ComplexityLevel | null;
  complexity_factor?: number | null;
}): {
  spec: AiServiceSpec;
  task: AiCatalogTask | null;
  confidence: number;
  urgency: 'high' | 'normal';
  complexityLevel: ComplexityLevel;
  complexityFactor: number;
  matchedKeywords: string[];
  adviceEn: string;
  adviceAr: string;
} {
  const lower = (input.problem_text ?? '').trim().toLowerCase();
  const hasExplicitService = Boolean(input.service_type || input.se_id || input.sc_id);

  let spec: AiServiceSpec;
  let confidence = 1.0;
  let matchedKeywords: string[] = [];

  if (hasExplicitService) {
    spec = resolveServiceSpec({
      service_type: input.service_type,
      se_id: input.se_id,
      sc_id: input.sc_id,
    });
  } else {
    let bestRule = DIAGNOSIS_RULES[1]; // electrical default
    let bestScore = 0;
    let totalScore = 0;

    for (const rule of DIAGNOSIS_RULES) {
      const matches = rule.keywords.filter((kw) => lower.includes(kw));
      const score = matches.reduce((sum, kw) => sum + (kw.length > 5 ? 2 : 1), 0);
      totalScore += score;
      if (score > bestScore) {
        bestScore = score;
        bestRule = rule;
        matchedKeywords = matches.slice(0, 5);
      }
    }

    spec = resolveServiceSpec({ service_type: bestRule.serviceType });
    confidence =
      bestScore === 0
        ? 0.45
        : Math.round(
            Math.min(0.97, Math.max(0.55, (bestScore / Math.max(totalScore, 1)) * 0.75 + Math.min(bestScore, 4) * 0.08)) * 100
          ) / 100;
  }

  const rule = DIAGNOSIS_RULES.find((r) => r.serviceType === spec.serviceType) ?? DIAGNOSIS_RULES[1];
  const urgentWords = ['urgent', 'emergency', 'fire', 'flood', 'spark', 'طوارئ', 'فورا', 'فوراً', 'بسرعة', 'شرارة', 'ماس'];
  const isUrgent = urgentWords.some((u) => lower.includes(u));

  let complexityLevel: ComplexityLevel;
  let complexityFactor: number;
  if (input.complexity_level && input.complexity_level in COMPLEXITY_FACTORS) {
    complexityLevel = input.complexity_level;
    complexityFactor = COMPLEXITY_FACTORS[input.complexity_level];
  } else if (input.complexity_factor != null) {
    const resolved = resolveComplexity(null, input.complexity_factor);
    complexityLevel = resolved.level;
    complexityFactor = resolved.factor;
  } else if (isUrgent || /صعبة|كبير|كبيرة|كتير|hard|major/.test(lower)) {
    complexityLevel = 'hard';
    complexityFactor = COMPLEXITY_FACTORS.hard;
  } else if (/بسيطة|بسيط|صغير|صغيرة|simple|minor|quick/.test(lower)) {
    complexityLevel = 'simple';
    complexityFactor = COMPLEXITY_FACTORS.simple;
  } else {
    complexityLevel = 'medium';
    complexityFactor = COMPLEXITY_FACTORS.medium;
  }

  const task = findCatalogTask(spec, input.job_subcategory) ?? (lower ? matchCatalogTaskFromText(spec, lower) : null);

  return {
    spec,
    task,
    confidence,
    urgency: isUrgent ? 'high' : 'normal',
    complexityLevel,
    complexityFactor,
    matchedKeywords,
    adviceEn: rule.adviceEn,
    adviceAr: rule.adviceAr,
  };
}

function mergePythonRecommendations(
  pyRecs: Array<Record<string, unknown>>,
  candidates: DbProviderCandidate[],
  serviceType: string
): AiRecommendedTech[] {
  const byId = new Map(candidates.map((c) => [c.technician_id, c]));
  return pyRecs.map((row) => {
    const tid = String(row.technician_id ?? '');
    const dbMatch = byId.get(tid);
    return {
      sr_id: dbMatch ? dbMatch.sr_id : null,
      u_id: dbMatch ? dbMatch.u_id : null,
      technician_id: tid,
      technician_name: String(row.technician_name ?? dbMatch?.technician_name ?? 'Technician'),
      avatar_url: dbMatch?.avatar_url ?? null,
      is_online: dbMatch?.is_online ?? false,
      service_type: serviceType,
      governorate: (row.governorate as string | null) ?? dbMatch?.governorate ?? null,
      city: (row.city as string | null) ?? dbMatch?.city ?? null,
      area: (row.area as string | null) ?? dbMatch?.area ?? null,
      n_jobs: Number(row.n_jobs ?? dbMatch?.n_jobs ?? 0),
      avg_rating: Number(row.avg_rating ?? dbMatch?.avg_rating ?? 4.5),
      avg_price: Number(row.avg_price ?? dbMatch?.avg_price ?? 250),
      price_from: dbMatch?.price_from ?? null,
      price_to: dbMatch?.price_to ?? null,
      avg_response: Number(row.avg_response ?? dbMatch?.avg_response ?? 15),
      score: Number(row.score ?? 0.5),
      loc_tier: Number(row.loc_tier ?? 0),
    };
  });
}

function quoteFromPythonPayload(
  spec: AiServiceSpec,
  py: Record<string, unknown>,
  fallbackTask: AiCatalogTask | null,
  fallbackComplexity: { level: ComplexityLevel; factor: number }
): AiQuoteResult {
  const predictedHours = Number(py.predicted_hours ?? 1.5);
  const hoursLow = Number(py.hours_low ?? predictedHours * 0.8);
  const hoursHigh = Number(py.hours_high ?? predictedHours * 1.25);
  const durationMinutes = Number(py.duration_minutes ?? Math.round(predictedHours * 600) / 10);
  const rangeLowMinutes = Number(py.range_low_minutes ?? Math.round(hoursLow * 600) / 10);
  const rangeHighMinutes = Number(py.range_high_minutes ?? Math.round(hoursHigh * 600) / 10);
  const jobSub = (py.job_subcategory as string | null | undefined) ?? fallbackTask?.job_subcategory ?? null;
  const matchedTask = findCatalogTask(spec, jobSub);

  return {
    service_type: spec.serviceType,
    se_id: spec.seId,
    sc_id: spec.scId,
    service_name_en: spec.nameEn,
    service_name_ar: spec.nameAr,
    job_subcategory: jobSub,
    job_subcategory_ar:
      (py.job_subcategory_ar as string | null | undefined) ??
      matchedTask?.job_subcategory_ar ??
      fallbackTask?.job_subcategory_ar ??
      null,
    complexity_level: ((py.complexity_level as ComplexityLevel | undefined) ?? fallbackComplexity.level),
    complexity_factor: Number(py.complexity_factor ?? fallbackComplexity.factor),
    duration_minutes: durationMinutes,
    range_low_minutes: rangeLowMinutes,
    range_high_minutes: rangeHighMinutes,
    predicted_hours: predictedHours,
    hours_low: hoursLow,
    hours_high: hoursHigh,
    hourly_rate_egp: Number(py.hourly_rate_egp),
    labor_egp: Number(py.labor_egp),
    commission_egp: Number(py.commission_egp),
    commission_rate: Number(py.commission_rate ?? COMMISSION_RATE),
    total_egp: Number(py.total_egp),
    total_low_egp: Number(py.total_low_egp),
    total_high_egp: Number(py.total_high_egp),
    provisional: Boolean(py.provisional),
    pricing_type: (py.pricing_type as 'fixed' | 'hourly') ?? 'fixed',
    pricing_source: String(py.pricing_source ?? 'python_ai'),
    model_version: String(py.model_version ?? 'python_v2'),
    source: 'python_ai',
  };
}

async function logRecommendation(
  db: DbClient,
  params: {
    uId?: number | null;
    seId: number;
    serviceType: string;
    governorate?: string | null;
    city?: string | null;
    area?: string | null;
    problemText?: string | null;
    quotedTotalEgp: number;
    topK: number;
    results: unknown[];
    modelVersion: string;
  }
): Promise<void> {
  try {
    await db.query(
      `INSERT INTO recommendation_logs
         (u_id, se_id, service_type, governorate, city, area, problem_text, quoted_total_egp, top_k, results_json, model_version)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10::jsonb, $11)`,
      [
        params.uId ?? null,
        params.seId,
        params.serviceType,
        params.governorate ?? null,
        params.city ?? null,
        params.area ?? null,
        params.problemText ?? null,
        params.quotedTotalEgp,
        params.topK,
        JSON.stringify(params.results),
        params.modelVersion,
      ]
    );
  } catch (err) {
    logger.debug({ error: (err as Error).message }, 'Skipping recommendation_logs write');
  }
}

export class AiService {
  constructor(private readonly db: DbClient, private readonly redis: RedisStore) {}

  async health(): Promise<Record<string, unknown>> {
    const py = await callPythonAi<Record<string, unknown>>('/internal/ai/health', 'GET');
    return {
      backend_ai_module: 'ready',
      python_service_reachable: py !== null,
      python_service_url: env.AI_SERVICE_URL,
      python_health: py,
      fallback_mode: 'ts_duration_catalog_recommender',
      supported_services_count: AI_SERVICE_CATALOG.length,
    };
  }

  async getQuote(input: {
    service_type?: string | null;
    se_id?: number | null;
    sc_id?: number | null;
    service_name?: string | null;
    job_subcategory?: string | null;
    complexity_level?: ComplexityLevel | null;
    day_of_week?: string;
    time_of_day?: string;
    weather_condition?: string;
    pricing_type?: 'fixed' | 'hourly';
    complexity_factor?: number;
  }): Promise<AiQuoteResult> {
    const spec = resolveServiceSpec(input);
    const complexity = resolveComplexity(input.complexity_level, input.complexity_factor);
    const task = findCatalogTask(spec, input.job_subcategory);

    const py = await callPythonAi<Record<string, unknown>>('/internal/ai/quote', 'POST', {
      service_type: spec.serviceType,
      job_subcategory: task?.job_subcategory ?? null,
      complexity_level: complexity.level,
      day_of_week: input.day_of_week || 'Monday',
      time_of_day: input.time_of_day || 'Morning',
      weather_condition: input.weather_condition || 'Clear',
      pricing_type: input.pricing_type || 'fixed',
      complexity_factor: complexity.factor,
    });

    if (py && typeof py.total_egp === 'number') {
      return quoteFromPythonPayload(spec, py, task, complexity);
    }

    return buildFallbackQuote(spec, {
      job_subcategory: task?.job_subcategory ?? input.job_subcategory,
      complexity_level: complexity.level,
      pricing_type: input.pricing_type,
      complexity_factor: complexity.factor,
    });
  }

  async recommend(input: {
    uId?: number | null;
    service_type?: string | null;
    se_id?: number | null;
    sc_id?: number | null;
    service_name?: string | null;
    job_subcategory?: string | null;
    complexity_level?: ComplexityLevel | null;
    governorate?: string | null;
    city?: string | null;
    area?: string | null;
    predicted_price?: number | null;
    top_k?: number;
  }): Promise<{
    service_type: string;
    se_id: number;
    sc_id: number;
    quote: AiQuoteResult;
    recommendations: AiRecommendedTech[];
    source: 'python_ai' | 'ts_fallback';
  }> {
    const spec = resolveServiceSpec(input);
    const topK = Math.max(1, Math.min(20, input.top_k ?? 5));
    const candidates = await fetchDbCandidates(this.db, this.redis, spec);
    const quote = await this.getQuote(input);
    const predictedPrice = input.predicted_price ?? quote.total_egp;

    const py = await callPythonAi<{
      recommendations?: Array<Record<string, unknown>>;
      model_version?: string;
    }>('/internal/ai/recommend', 'POST', {
      service_type: spec.serviceType,
      governorate: input.governorate || null,
      city: input.city || null,
      area: input.area || null,
      predicted_price: predictedPrice,
      top_k: topK,
      min_jobs: 1,
      candidates,
    });

    const recs = py?.recommendations
      ? mergePythonRecommendations(py.recommendations, candidates, spec.serviceType)
      : rankCandidatesFallback(candidates, {
          governorate: input.governorate,
          city: input.city,
          area: input.area,
          predictedPrice,
          topK,
        });
    const source: 'python_ai' | 'ts_fallback' = py?.recommendations ? 'python_ai' : 'ts_fallback';

    await logRecommendation(this.db, {
      uId: input.uId,
      seId: spec.seId,
      serviceType: spec.serviceType,
      governorate: input.governorate,
      city: input.city,
      area: input.area,
      quotedTotalEgp: quote.total_egp,
      topK,
      results: recs,
      modelVersion: py?.model_version ?? quote.model_version,
    });

    return {
      service_type: spec.serviceType,
      se_id: spec.seId,
      sc_id: spec.scId,
      quote,
      recommendations: recs,
      source,
    };
  }

  async diagnose(input: {
    uId?: number | null;
    problem_text?: string;
    service_type?: string | null;
    se_id?: number | null;
    sc_id?: number | null;
    job_subcategory?: string | null;
    complexity_level?: ComplexityLevel | null;
    complexity_factor?: number | null;
    governorate?: string | null;
    city?: string | null;
    area?: string | null;
    day_of_week?: string;
    time_of_day?: string;
    weather_condition?: string;
    top_k?: number;
  }): Promise<AiDiagnosisResult> {
    const topK = Math.max(1, Math.min(10, input.top_k ?? 5));

    const preDiag = diagnoseFallback(input);
    const candidates = await fetchDbCandidates(this.db, this.redis, preDiag.spec);

    const py = await callPythonAi<{
      diagnosis?: Record<string, unknown>;
      quote?: Record<string, unknown>;
      recommendations?: Array<Record<string, unknown>>;
    }>('/internal/ai/diagnose', 'POST', {
      problem_text: input.problem_text || '',
      service_type: input.service_type || preDiag.spec.serviceType,
      job_subcategory: input.job_subcategory || preDiag.task?.job_subcategory || null,
      complexity_level: preDiag.complexityLevel,
      governorate: input.governorate || null,
      city: input.city || null,
      area: input.area || null,
      day_of_week: input.day_of_week || 'Monday',
      time_of_day: input.time_of_day || 'Morning',
      weather_condition: input.weather_condition || 'Clear',
      top_k: topK,
      candidates,
    });

    let result: AiDiagnosisResult;
    if (py?.diagnosis && py.quote) {
      const spec = resolveServiceSpec({ service_type: String(py.diagnosis.service_type) });
      const finalCandidates =
        spec.serviceType === preDiag.spec.serviceType
          ? candidates
          : await fetchDbCandidates(this.db, this.redis, spec);

      const quote = quoteFromPythonPayload(spec, py.quote, preDiag.task, {
        level: preDiag.complexityLevel,
        factor: preDiag.complexityFactor,
      });

      const recs =
        spec.serviceType === preDiag.spec.serviceType && py.recommendations
          ? mergePythonRecommendations(py.recommendations, finalCandidates, spec.serviceType)
          : (await this.recommend({
              uId: input.uId,
              service_type: spec.serviceType,
              governorate: input.governorate,
              city: input.city,
              area: input.area,
              predicted_price: quote.total_egp,
              top_k: topK,
            })).recommendations;

      const pyTaskKey = (py.diagnosis.job_subcategory as string | null | undefined) ?? quote.job_subcategory;
      const pyTask = findCatalogTask(spec, pyTaskKey);

      result = {
        diagnosis: {
          service_type: spec.serviceType,
          se_id: spec.seId,
          sc_id: spec.scId,
          service_name_en: String(py.diagnosis.service_name_en ?? spec.nameEn),
          service_name_ar: String(py.diagnosis.service_name_ar ?? spec.nameAr),
          job_subcategory: pyTaskKey ?? null,
          job_subcategory_ar:
            (py.diagnosis.job_subcategory_ar as string | null | undefined) ??
            pyTask?.job_subcategory_ar ??
            quote.job_subcategory_ar,
          confidence: Number(py.diagnosis.confidence ?? 0.8),
          urgency: py.diagnosis.urgency === 'high' ? 'high' : 'normal',
          complexity_level: quote.complexity_level,
          complexity_factor: quote.complexity_factor,
          matched_keywords: Array.isArray(py.diagnosis.matched_keywords)
            ? py.diagnosis.matched_keywords.map(String)
            : [],
          advice_en: String(py.diagnosis.advice_en ?? ''),
          advice_ar: String(py.diagnosis.advice_ar ?? ''),
        },
        quote,
        recommendations: recs,
        source: 'python_ai',
      };
    } else {
      const quote = buildFallbackQuote(preDiag.spec, {
        job_subcategory: preDiag.task?.job_subcategory ?? null,
        complexity_level: preDiag.complexityLevel,
        complexity_factor: preDiag.complexityFactor,
      });
      const recs = rankCandidatesFallback(candidates, {
        governorate: input.governorate,
        city: input.city,
        area: input.area,
        predictedPrice: quote.total_egp,
        topK,
      });
      result = {
        diagnosis: {
          service_type: preDiag.spec.serviceType,
          se_id: preDiag.spec.seId,
          sc_id: preDiag.spec.scId,
          service_name_en: preDiag.spec.nameEn,
          service_name_ar: preDiag.spec.nameAr,
          job_subcategory: preDiag.task?.job_subcategory ?? null,
          job_subcategory_ar: preDiag.task?.job_subcategory_ar ?? null,
          confidence: preDiag.confidence,
          urgency: preDiag.urgency,
          complexity_level: preDiag.complexityLevel,
          complexity_factor: preDiag.complexityFactor,
          matched_keywords: preDiag.matchedKeywords,
          advice_en: preDiag.adviceEn,
          advice_ar: preDiag.adviceAr,
        },
        quote,
        recommendations: recs,
        source: 'ts_fallback',
      };
    }

    await logRecommendation(this.db, {
      uId: input.uId,
      seId: result.diagnosis.se_id,
      serviceType: result.diagnosis.service_type,
      governorate: input.governorate,
      city: input.city,
      area: input.area,
      problemText: input.problem_text || null,
      quotedTotalEgp: result.quote.total_egp,
      topK,
      results: result.recommendations,
      modelVersion: result.quote.model_version,
    });

    return result;
  }
}
