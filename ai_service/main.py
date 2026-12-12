"""
San3a Internal AI Microservice (FastAPI).

Matches the San3a deployment engine (`duration_model.joblib` + `job_catalog.csv`
+ `pricing.quote_task` + `recommender.recommend`) scoped strictly to the
6 specialties available in the San3a app:
    plumbing, electrical, carpentry, painting, ac_repair, cleaning.
"""
from __future__ import annotations

import logging
import os
import sys
from pathlib import Path
from typing import Any, Literal, Optional

import joblib
import numpy as np
import pandas as pd
from fastapi import Depends, FastAPI, Header, HTTPException
from pydantic import BaseModel, Field

ROOT_DIR = Path(__file__).resolve().parent.parent
if str(ROOT_DIR) not in sys.path:
    sys.path.insert(0, str(ROOT_DIR))

import pricing as pricing_mod  # noqa: E402
import recommender as recommender_mod  # noqa: E402

logger = logging.getLogger("san3a.ai_service")
logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")

INTERNAL_API_KEY = os.getenv("AI_INTERNAL_API_KEY", "san3a_internal_ai_key")

APP_SPECIALTIES: tuple[str, ...] = (
    "plumbing",
    "electrical",
    "carpentry",
    "painting",
    "ac_repair",
    "cleaning",
)

SERVICE_ALIASES: dict[str, str] = {
    "plumbing": "plumbing",
    "plumber": "plumbing",
    "electrical": "electrical",
    "electrician": "electrical",
    "electricity": "electrical",
    "carpentry": "carpentry",
    "carpenter": "carpentry",
    "painting": "painting",
    "painter": "painting",
    "ac_repair": "ac_repair",
    "ac": "ac_repair",
    "cleaning": "cleaning",
    "cleaner": "cleaning",
}

COMPLEXITY_FACTORS: dict[str, float] = {
    "simple": 0.90,
    "medium": 1.00,
    "hard": 1.25,
}

SERVICE_META: dict[str, dict[str, str]] = {
    "plumbing": {"en": "Plumbing", "ar": "سباكة"},
    "electrical": {"en": "Electrical", "ar": "كهرباء"},
    "carpentry": {"en": "Carpentry", "ar": "نجارة"},
    "painting": {"en": "Painting", "ar": "نقاشة ودهانات"},
    "ac_repair": {"en": "AC Repair", "ar": "صيانة وتصليح تكييفات"},
    "cleaning": {"en": "Cleaning", "ar": "تنظيف"},
}

DEFAULT_SERVICE_MINUTES: dict[str, tuple[float, float, float]] = {
    "plumbing": (76.3, 50.6, 101.6),
    "electrical": (82.2, 50.3, 113.8),
    "carpentry": (127.1, 62.9, 196.2),
    "painting": (188.3, 106.0, 275.5),
    "ac_repair": (143.2, 93.2, 193.6),
    "cleaning": (60.9, 39.4, 81.9),
}

# Bilingual keyword rules mapped strictly to the 6 app specialties
DIAGNOSIS_KEYWORDS: dict[str, dict[str, Any]] = {
    "plumbing": {
        "keywords": [
            "leak", "pipe", "faucet", "tap", "sink", "toilet", "drain", "clog",
            "water", "bathroom", "shower", "heater", "valve", "flush", "sewage",
            "roof leak", "waterproof", "damp", "pressure",
            "سباك", "سباكة", "ماسورة", "مواسير", "حنفية", "خلاط", "حوض", "تسريب",
            "تسرب", "مياه", "مية", "سيفون", "بلاعة", "مجاري", "صرف", "سخان",
            "حمام", "مطبخ", "دش", "محبس", "طرمبة", "تنشيع", "سماعة", "قاعدة", "ضغط المية",
        ],
        "advice_en": "Turn off the nearby shut-off valve before the plumber arrives to avoid water damage.",
        "advice_ar": "اقفل محبس المياه الرئيسي أو الفرعي لحين وصول السباك لتجنب زيادة التسريب.",
    },
    "electrical": {
        "keywords": [
            "electric", "wire", "wiring", "socket", "outlet", "switch", "breaker",
            "fuse", "short", "spark", "light", "lamp", "power", "voltage", "panel",
            "fan", "ceiling fan", "chandelier", "heater element", "washer", "fridge",
            "dishwasher", "oven", "microwave", "satellite", "dish", "receiver", "tv",
            "كهربا", "كهربائي", "سلك", "اسلاك", "فيشة", "بريزة", "مفتاح", "قفلة",
            "شورت", "شرارة", "لمبة", "نجفة", "إضاءة", "اضاءة", "قاطع", "أوتوماتيك",
            "لوحة", "كهرباء", "انقطاع", "تذبذب", "ماتور", "مروحة", "دش", "ستالايت",
            "رسيفر", "غسالة", "تلاجة", "ثلاجة", "بوتاجاز", "ميكروويف",
        ],
        "advice_en": "Keep the circuit breaker switched off if you smell burning or see sparks.",
        "advice_ar": "افصل مفتاح الأوتوماتيك من اللوحة فوراً إذا كان هناك شرارة أو رائحة شياط.",
    },
    "ac_repair": {
        "keywords": [
            "ac", "air condition", "conditioning", "cooling", "freon", "compressor",
            "split", "thermostat", "vent", "hvac", "cold", "capacitor",
            "تكييف", "مكيف", "تكييفات", "فريون", "كمبريسور", "تبريد", "سبليت",
            "وحدة خارجية", "فلاتر", "شحن", "سخن", "مش بيسقع", "تنقيط", "كابستور",
            "حساس", "صرف التكييف",
        ],
        "advice_en": "Turn off the AC unit and check if ice has built up on the indoor evaporator.",
        "advice_ar": "افصل التكييف عن الكهرباء حتى يتم فحص الفريون ونظافة الفلاتر والوحدة الخارجية.",
    },
    "carpentry": {
        "keywords": [
            "wood", "door", "hinge", "cabinet", "cupboard", "wardrobe", "shelf",
            "table", "chair", "bed", "drawer", "carpenter", "handle", "lock", "key",
            "deadbolt", "assemble", "assembly", "furniture",
            "نجار", "نجارة", "خشب", "باب", "شباك", "دولاب", "مفصلة", "مفصلات",
            "درج", "سرير", "تربيزة", "ترابيزة", "كرسي", "رف", "أوكر", "اوكر", "مقبض",
            "كالون", "كوالين", "مفتاح", "ترباس", "ضلفة", "بيحك", "معلق", "عفش", "فك وتركيب",
        ],
        "advice_en": "Clear items away from the damaged door or cabinet so repairs can start quickly.",
        "advice_ar": "افضي المكان حوالين الباب أو الدولاب لتسهيل الفك والتركيب بسرعة.",
    },
    "painting": {
        "keywords": [
            "paint", "wall", "ceiling", "crack", "plaster", "putty", "primer",
            "color", "wallpaper", "humidity", "peeling", "trim",
            "نقاش", "نقاشة", "دهان", "دهانات", "حيطة", "حائط", "سقف", "معجون",
            "رطوبة", "تقشير", "بويه", "بوية", "ورق حائط", "الوان", "ألوان", "تشقق",
            "شروخ", "ترميم", "غرفة", "حلق",
        ],
        "advice_en": "Move fragile furniture away from walls and cover floors if possible.",
        "advice_ar": "ابعد الأثاث القريب من الحائط لتجهيز السطح للمعجون والدهان.",
    },
    "cleaning": {
        "keywords": [
            "clean", "cleaning", "sanitize", "dust", "carpet", "sofa", "deep clean",
            "stain", "maid", "wash", "windows", "apartment",
            "تنظيف", "نظافة", "تعقيم", "تلميع", "سجاد", "انتريه", "مفروشات",
            "تراب", "بقع", "شقة", "غسيل", "تنظيف عميق", "شبابيك", "بعد الصيانة",
        ],
        "advice_en": "Mention the number of rooms and whether deep stain removal is required.",
        "advice_ar": "وضّح عدد الغرف وهل مطلوب تنظيف عميق أو غسيل سجاد وانتريه.",
    },
}

# Task-level bilingual keywords to match problem_text -> job_subcategory in job_catalog.csv
TASK_KEYWORDS: dict[str, dict[str, list[str]]] = {
    "plumbing": {
        "leaking_faucet": ["حنفية", "خلاط", "بتسرب", "بتنقط", "تنقيط", "تسريب حنفية", "faucet", "tap", "drip"],
        "replace_faucet": ["تغيير حنفية", "تغيير خلاط", "تركيب خلاط", "replace faucet"],
        "unclog_sink": ["تسليك حوض", "حوض مسدود", "بلاعة", "صرف الحوض", "clog", "unclog", "drain"],
        "unclog_toilet": ["قاعدة مسدودة", "تسليك قاعدة", "تسليك حمام", "toilet clog", "unclog toilet"],
        "replace_toilet": ["تغيير قاعدة", "تركيب قاعدة", "replace toilet", "install toilet"],
        "repair_running_toilet": ["سيفون", "فلاش", "running toilet", "flush"],
        "leaking_pipe": ["ماسورة", "مواسير", "pipe", "تسريب ماسورة", "leaking pipe"],
        "replace_showerhead": ["دش", "سماعة", "shower"],
        "low_water_pressure": ["ضغط المياه", "ضغط المية", "المية ضعيفة", "water pressure", "low pressure"],
        "install_sink": ["تركيب حوض", "install sink"],
    },
    "electrical": {
        "replace_outlet": ["بريزة", "فيشة", "outlet", "socket"],
        "replace_switch": ["مفتاح كهرباء", "مفتاح نور", "switch"],
        "install_light": ["نجفة", "لمبة", "إضاءة", "اضاءة", "light", "lamp", "chandelier"],
        "install_ceiling_fan": ["مروحة", "ceiling fan", "fan"],
        "breaker_repair": ["قاطع", "أوتوماتيك", "breaker", "fuse"],
        "dead_outlet_diagnosis": ["بريزة مش شغالة", "كهربا قاطعة", "كشف عطل", "dead outlet", "no power"],
        "add_outlet": ["بريزة جديدة", "سحب سلك", "add outlet"],
        "short_circuit": ["قفلة", "شرارة", "شورت", "ماس", "short circuit", "spark", "trip"],
        "replace_panel": ["لوحة كهرباء", "لوحة مفاتيح", "panel"],
    },
    "ac_repair": {
        "ac_cleaning": ["تنظيف تكييف", "غسيل تكييف", "فلاتر", "ac clean", "filter"],
        "ac_drain_block": ["تنقيط", "خرطوم الصرف", "صرف التكييف", "drain"],
        "ac_capacitor": ["كابستور", "مكثف", "كمبريسور", "capacitor", "compressor"],
        "ac_thermostat": ["ترموستات", "حساس", "thermostat", "sensor"],
        "ac_leak_diagnosis": ["تسريب فريون", "فريون بيسرب", "freon leak", "leak"],
        "ac_refrigerant_charge": ["شحن فريون", "ناقص فريون", "charge", "refill", "freon"],
        "ac_weak_cooling": ["مش بيسقع", "ضعف التبريد", "بيطلع هوا سخن", "not cooling", "weak cooling"],
        "ac_installation": ["فك وتركيب", "تركيب تكييف", "install ac", "mount"],
    },
    "carpentry": {
        "door_adjust": ["باب بيحك", "معلق", "مش بيقفل", "ضبط باب", "كالون", "مفتاح", "door adjust", "stuck", "lock"],
        "replace_door_handle": ["مقبض", "أوكر", "اوكر", "كالون", "ترباس", "handle", "lock", "key"],
        "door_slab": ["ضلفة باب", "تغيير باب", "door slab", "new door"],
        "cabinet_hinge": ["مفصلة", "مفصلات", "hinge"],
        "shelf_install": ["رف", "أرفف", "shelf"],
        "cabinet_repair": ["درج", "دولاب", "ضلفة دولاب", "مطبخ خشب", "cabinet", "drawer", "wardrobe"],
        "wood_cut_fit": ["قص خشب", "تعديل خشب", "تربيزة", "سرير", "كرسي", "wood", "table", "bed", "chair"],
    },
    "painting": {
        "paint_one_wall": ["حيطة", "حائط واحد", "جدار", "one wall"],
        "paint_small_room": ["غرفة صغيرة", "أوضة صغيرة", "small room"],
        "paint_bedroom": ["غرفة نوم", "أوضة نوم", "شقة", "bedroom", "room"],
        "paint_ceiling": ["سقف", "ceiling"],
        "wall_crack_repair": ["شروخ", "تشقق", "رطوبة", "تقشير", "معجون", "crack", "peeling", "humidity"],
        "wall_patch": ["ترميم", "رقعة", "patch"],
        "trim_touchup": ["أبواب", "حلق", "شباك", "trim", "touchup"],
    },
    "cleaning": {
        "small_apartment": ["شقة صغيرة", "استوديو", "small apartment"],
        "medium_apartment": ["شقة متوسطة", "شقة", "medium apartment", "apartment"],
        "large_apartment": ["شقة كبيرة", "فيلا", "large apartment"],
        "kitchen_deep_clean": ["مطبخ", "دهون", "kitchen"],
        "bathroom_clean": ["حمام", "bathroom"],
        "windows_clean": ["شبابيك", "زجاج", "واجهات", "windows"],
        "post_maintenance_clean": ["بعد صيانة", "بعد تشطيب", "تراب", "post maintenance"],
    },
}


def normalize_service_type(raw: Optional[str]) -> Optional[str]:
    if not raw:
        return None
    key = raw.strip().lower()
    return SERVICE_ALIASES.get(key)


class ModelState:
    """Holds loaded ML artifact(s), job_catalog.csv, and optional technician CSV."""

    def __init__(self) -> None:
        self.mode: Literal["duration_joblib", "price_joblib", "heuristic"] = "heuristic"
        self.model_version: str = "heuristic_v1"
        self.duration_art: Optional[dict[str, Any]] = None
        self.price_art: Optional[dict[str, Any]] = None
        self.catalog_df: Optional[pd.DataFrame] = None
        self.tech_df: Optional[pd.DataFrame] = None
        self.load_error: Optional[str] = None
        self.load()

    def load(self) -> None:
        env_path = os.getenv("AI_MODEL_PATH")
        duration_candidates = [
            Path(env_path) if env_path else None,
            ROOT_DIR / "models" / "duration_model.joblib",
            ROOT_DIR / "dataset" / "srs dataset" / "models" / "duration_model.joblib",
            ROOT_DIR.parent / "srs dataset" / "models" / "duration_model.joblib",
        ]
        for cand in duration_candidates:
            if cand and cand.exists():
                try:
                    self.duration_art = joblib.load(cand)
                    self.mode = "duration_joblib"
                    self.model_version = f"duration_joblib:{cand.name}"
                    logger.info("Loaded duration model from %s", cand)
                    break
                except Exception as exc:  # pragma: no cover
                    self.load_error = f"Failed loading {cand}: {exc}"
                    logger.warning(self.load_error)

        if self.duration_art is None:
            price_cand = ROOT_DIR / "dataset" / "srs dataset" / "models" / "price_model.joblib"
            if price_cand.exists():
                try:
                    self.price_art = joblib.load(price_cand)
                    self.mode = "price_joblib"
                    self.model_version = f"price_joblib:{price_cand.name}"
                    logger.info("Loaded legacy price model from %s", price_cand)
                except Exception as exc:  # pragma: no cover
                    self.load_error = f"Failed loading {price_cand}: {exc}"
                    logger.warning(self.load_error)

        for cat_cand in [
            ROOT_DIR / "job_catalog.csv",
            ROOT_DIR / "dataset" / "srs dataset" / "job_catalog.csv",
            ROOT_DIR.parent / "srs dataset" / "job_catalog.csv",
        ]:
            if cat_cand.exists():
                try:
                    df = pd.read_csv(cat_cand)
                    self.catalog_df = df[df["service_type"].isin(APP_SPECIALTIES)].copy()
                    logger.info(
                        "Loaded job catalog (%d app tasks across %d specialties) from %s",
                        len(self.catalog_df),
                        self.catalog_df["service_type"].nunique(),
                        cat_cand,
                    )
                    break
                except Exception as exc:
                    logger.warning("Could not read %s: %s", cat_cand, exc)

        for csv_cand in [
            ROOT_DIR / "models" / "tech_table.csv",
            ROOT_DIR / "dataset" / "srs dataset" / "models" / "tech_table.csv",
            ROOT_DIR.parent / "srs dataset" / "models" / "tech_table.csv",
        ]:
            if csv_cand.exists():
                try:
                    df = pd.read_csv(csv_cand)
                    self.tech_df = df[df["service_type"].isin(APP_SPECIALTIES)].copy()
                    logger.info("Loaded fallback tech table (%d app rows) from %s", len(self.tech_df), csv_cand)
                    break
                except Exception as exc:
                    logger.warning("Could not read %s: %s", csv_cand, exc)


STATE = ModelState()


async def verify_internal_key(x_internal_api_key: Optional[str] = Header(default=None)) -> None:
    if INTERNAL_API_KEY and x_internal_api_key != INTERNAL_API_KEY:
        raise HTTPException(status_code=401, detail="Invalid internal AI service API key")


class QuoteRequest(BaseModel):
    service_type: str = Field(..., min_length=2)
    job_subcategory: Optional[str] = None
    complexity_level: Optional[Literal["simple", "medium", "hard"]] = None
    day_of_week: str = "Monday"
    time_of_day: str = "Morning"
    weather_condition: str = "Clear"
    pricing_type: Literal["fixed", "hourly"] = "fixed"
    complexity_factor: float = Field(default=1.0, ge=0.5, le=3.0)


class CandidateTechnician(BaseModel):
    technician_id: str | int
    technician_name: str
    service_type: str
    governorate: Optional[str] = None
    city: Optional[str] = None
    area: Optional[str] = None
    n_jobs: int = 0
    avg_rating: float = 4.5
    bayes_rating: Optional[float] = None
    avg_price: float = 250.0
    avg_response: float = 15.0


class RecommendRequest(BaseModel):
    service_type: str = Field(..., min_length=2)
    governorate: Optional[str] = None
    city: Optional[str] = None
    area: Optional[str] = None
    predicted_price: Optional[float] = None
    top_k: int = Field(default=5, ge=1, le=20)
    min_jobs: int = Field(default=1, ge=0, le=50)
    candidates: Optional[list[CandidateTechnician]] = None


class DiagnoseRequest(BaseModel):
    problem_text: str = Field(default="", max_length=2000)
    service_type: Optional[str] = None
    job_subcategory: Optional[str] = None
    complexity_level: Optional[Literal["simple", "medium", "hard"]] = None
    governorate: Optional[str] = None
    city: Optional[str] = None
    area: Optional[str] = None
    day_of_week: str = "Monday"
    time_of_day: str = "Morning"
    weather_condition: str = "Clear"
    top_k: int = Field(default=5, ge=1, le=10)
    candidates: Optional[list[CandidateTechnician]] = None


def _resolve_complexity(
    complexity_level: Optional[str],
    complexity_factor: float,
) -> tuple[str, float]:
    if complexity_level and complexity_level in COMPLEXITY_FACTORS:
        return complexity_level, COMPLEXITY_FACTORS[complexity_level]
    if complexity_factor <= 0.94:
        return "simple", round(complexity_factor, 2)
    if complexity_factor >= 1.15:
        return "hard", round(complexity_factor, 2)
    return "medium", round(complexity_factor, 2)


def _lookup_catalog_task(
    svc: str,
    job_subcategory: Optional[str],
) -> Optional[dict[str, Any]]:
    if STATE.catalog_df is None or not job_subcategory:
        return None
    sub = STATE.catalog_df[
        (STATE.catalog_df["service_type"] == svc)
        & (STATE.catalog_df["job_subcategory"] == job_subcategory.strip())
    ]
    if sub.empty:
        return None
    row = sub.iloc[0]
    svc_rows = STATE.catalog_df[STATE.catalog_df["service_type"] == svc]
    return {
        "job_subcategory": str(row["job_subcategory"]),
        "job_subcategory_ar": str(row["job_subcategory_ar"]),
        "typical_duration_minutes": float(row["typical_duration_minutes"]),
        "service_reference_minutes": float(svc_rows["typical_duration_minutes"].mean()),
        "estimate_basis": str(row["estimate_basis"]),
    }


def _match_catalog_task_from_text(svc: str, text_lower: str) -> Optional[dict[str, Any]]:
    if STATE.catalog_df is None:
        return None
    svc_rows = STATE.catalog_df[STATE.catalog_df["service_type"] == svc]
    if svc_rows.empty:
        return None

    task_rules = TASK_KEYWORDS.get(svc, {})
    best_key: Optional[str] = None
    best_hits = 0
    for task_key, kws in task_rules.items():
        hits = sum(2 if len(kw) > 5 else 1 for kw in kws if kw in text_lower)
        if hits > best_hits:
            best_hits = hits
            best_key = task_key

    if best_key:
        return _lookup_catalog_task(svc, best_key)
    return None


def _normalize_price_dict(
    svc: str,
    p: dict[str, Any],
    duration_minutes: float,
    range_low_minutes: float,
    range_high_minutes: float,
    total_low: float,
    total_high: float,
    pricing_type: str,
    pricing_source: str,
    complexity_level: str,
    complexity_factor: float,
    task_info: Optional[dict[str, Any]] = None,
) -> dict[str, Any]:
    return {
        "service_type": svc,
        "job_subcategory": task_info["job_subcategory"] if task_info else None,
        "job_subcategory_ar": task_info["job_subcategory_ar"] if task_info else None,
        "complexity_level": complexity_level,
        "complexity_factor": complexity_factor,
        "duration_minutes": round(float(duration_minutes), 1),
        "range_low_minutes": round(float(range_low_minutes), 1),
        "range_high_minutes": round(float(range_high_minutes), 1),
        "predicted_hours": round(float(duration_minutes) / 60.0, 2),
        "hours_low": round(float(range_low_minutes) / 60.0, 2),
        "hours_high": round(float(range_high_minutes) / 60.0, 2),
        "hourly_rate_egp": float(p["hourly_rate_egp"]),
        "labor_egp": float(p["labor_cost_egp"]),
        "commission_egp": float(p["app_commission_egp"]),
        "commission_rate": pricing_mod.COMMISSION_RATE,
        "total_egp": float(p["customer_total_egp"]),
        "total_low_egp": round(float(total_low), 2),
        "total_high_egp": round(float(total_high), 2),
        "provisional": svc in pricing_mod.PROVISIONAL_RATES,
        "pricing_type": pricing_type,
        "pricing_source": pricing_source,
        "model_version": STATE.model_version,
    }


def _compute_quote(req: QuoteRequest) -> dict[str, Any]:
    svc = normalize_service_type(req.service_type)
    if not svc or svc not in pricing_mod.HOURLY_RATES:
        raise HTTPException(status_code=400, detail=f"Unsupported service_type: {req.service_type}")

    complexity_level, factor = _resolve_complexity(req.complexity_level, req.complexity_factor)
    task_info = _lookup_catalog_task(svc, req.job_subcategory)

    # 1) Duration-based pricing model from deployment (`pricing.py` + `duration_model.joblib`)
    if STATE.mode == "duration_joblib" and STATE.duration_art is not None:
        try:
            if task_info is not None:
                q = pricing_mod.quote_task(
                    STATE.duration_art,
                    svc,
                    task_typical_minutes=task_info["typical_duration_minutes"],
                    service_reference_minutes=task_info["service_reference_minutes"],
                    complexity_factor=factor,
                )
                return _normalize_price_dict(
                    svc,
                    q,
                    duration_minutes=float(q["duration_minutes"]),
                    range_low_minutes=float(q["range_low_minutes"]),
                    range_high_minutes=float(q["range_high_minutes"]),
                    total_low=float(q["total_low_egp"]),
                    total_high=float(q["total_high_egp"]),
                    pricing_type=req.pricing_type,
                    pricing_source="duration_model_task",
                    complexity_level=complexity_level,
                    complexity_factor=factor,
                    task_info=task_info,
                )

            q = pricing_mod.quote(STATE.duration_art, svc)
            dur_min = float(q["duration_minutes"]) * factor
            lo_min = float(q["range_low_minutes"]) * factor
            hi_min = float(q["range_high_minutes"]) * factor
            if factor != 1.0:
                p = pricing_mod.calculate_service_price(svc, dur_min / 60.0)
                lo_p = pricing_mod.calculate_service_price(svc, lo_min / 60.0)
                hi_p = pricing_mod.calculate_service_price(svc, hi_min / 60.0)
                total_lo = float(lo_p["customer_total_egp"])
                total_hi = float(hi_p["customer_total_egp"])
            else:
                p = q
                total_lo = float(q["total_low_egp"])
                total_hi = float(q["total_high_egp"])

            return _normalize_price_dict(
                svc,
                p,
                duration_minutes=dur_min,
                range_low_minutes=lo_min,
                range_high_minutes=hi_min,
                total_low=total_lo,
                total_high=total_hi,
                pricing_type=req.pricing_type,
                pricing_source="duration_model",
                complexity_level=complexity_level,
                complexity_factor=factor,
                task_info=None,
            )
        except Exception as exc:
            logger.warning("duration_model fallback triggered due to runtime error: %s", exc)

    # 2) Deterministic fallback using exact ML baseline durations & pricing.py rates
    base_min, base_lo, base_hi = DEFAULT_SERVICE_MINUTES.get(svc, (90.0, 60.0, 120.0))
    scale = factor
    if task_info is not None:
        scale *= task_info["typical_duration_minutes"] / max(task_info["service_reference_minutes"], 1.0)
    dur_min = min(max(base_min * scale, pricing_mod.MIN_TASK_MINUTES), pricing_mod.MAX_TASK_MINUTES)
    lo_min = min(max(base_lo * scale, pricing_mod.MIN_TASK_MINUTES), dur_min)
    hi_min = max(min(base_hi * scale, pricing_mod.MAX_TASK_MINUTES), dur_min)

    p = pricing_mod.calculate_service_price(svc, dur_min / 60.0)
    lo_p = pricing_mod.calculate_service_price(svc, lo_min / 60.0)
    hi_p = pricing_mod.calculate_service_price(svc, hi_min / 60.0)
    return _normalize_price_dict(
        svc,
        p,
        duration_minutes=dur_min,
        range_low_minutes=lo_min,
        range_high_minutes=hi_min,
        total_low=float(lo_p["customer_total_egp"]),
        total_high=float(hi_p["customer_total_egp"]),
        pricing_type=req.pricing_type,
        pricing_source="heuristic_baseline_task" if task_info else "heuristic_baseline",
        complexity_level=complexity_level,
        complexity_factor=factor,
        task_info=task_info,
    )


def _candidates_to_dataframe(candidates: list[CandidateTechnician]) -> pd.DataFrame:
    rows = []
    for c in candidates:
        avg_r = float(c.avg_rating or 4.5)
        n_j = int(c.n_jobs or 0)
        bayes_r = c.bayes_rating if c.bayes_rating is not None else ((n_j * avg_r + 5 * 4.4) / (n_j + 5))
        rows.append(
            {
                "technician_id": str(c.technician_id),
                "technician_name": c.technician_name,
                "service_type": normalize_service_type(c.service_type) or c.service_type,
                "governorate": c.governorate or "",
                "city": c.city or "",
                "area": c.area or "",
                "n_jobs": n_j,
                "avg_rating": avg_r,
                "bayes_rating": round(float(bayes_r), 3),
                "avg_price": float(c.avg_price or 250.0),
                "avg_response": float(c.avg_response or 15.0),
            }
        )
    return pd.DataFrame(rows)


def _recommend_technicians(req: RecommendRequest) -> list[dict[str, Any]]:
    svc = normalize_service_type(req.service_type)
    if not svc:
        return []

    df: Optional[pd.DataFrame] = None
    if req.candidates is not None:
        if len(req.candidates) == 0:
            return []
        df = _candidates_to_dataframe(req.candidates)
    elif STATE.tech_df is not None:
        df = STATE.tech_df

    if df is None or df.empty:
        return []

    ranked = recommender_mod.recommend(
        tech=df,
        service_type=svc,
        governorate=req.governorate or None,
        city=req.city or None,
        area=req.area or None,
        predicted_price=req.predicted_price,
        top_k=req.top_k,
        min_jobs=req.min_jobs,
    )
    if ranked.empty:
        return []

    return ranked.replace({np.nan: None}).to_dict(orient="records")


def _diagnose_problem(
    problem_text: str,
    explicit_service: Optional[str] = None,
    explicit_task: Optional[str] = None,
    explicit_complexity: Optional[str] = None,
) -> dict[str, Any]:
    text = (problem_text or "").strip().lower()
    normalized_explicit = normalize_service_type(explicit_service)

    if normalized_explicit:
        detected = normalized_explicit
        confidence = 1.0
        matched: list[str] = []
    else:
        scores: dict[str, int] = {}
        matched_terms: dict[str, list[str]] = {}
        for svc, rule in DIAGNOSIS_KEYWORDS.items():
            hits = [kw for kw in rule["keywords"] if kw in text]
            if hits:
                scores[svc] = sum(2 if len(kw) > 5 else 1 for kw in hits)
                matched_terms[svc] = hits

        if not scores:
            detected = "electrical"
            confidence = 0.45
            matched = []
        else:
            ranked = sorted(scores.items(), key=lambda kv: kv[1], reverse=True)
            detected, best_score = ranked[0]
            total_score = sum(scores.values())
            confidence = round(
                min(0.97, max(0.55, best_score / max(total_score, 1) * 0.75 + min(best_score, 4) * 0.08)),
                2,
            )
            matched = matched_terms.get(detected, [])[:5]

    urgency_keywords = [
        "urgent", "emergency", "now", "fire", "flood", "spark", "burst", "shock",
        "طوارئ", "فورا", "فوراً", "بسرعة", "حالاً", "حالا", "بيخر", "ماس كهربائي", "خطر", "شرارة",
    ]
    is_urgent = any(u in text for u in urgency_keywords)

    if explicit_complexity and explicit_complexity in COMPLEXITY_FACTORS:
        complexity_level = explicit_complexity
        complexity_factor = COMPLEXITY_FACTORS[explicit_complexity]
    elif is_urgent or any(w in text for w in ("صعبة", "كبير", "كبيرة", "كتير", "hard", "major", "replace panel")):
        complexity_level = "hard"
        complexity_factor = COMPLEXITY_FACTORS["hard"]
    elif any(w in text for w in ("بسيطة", "بسيط", "صغير", "صغيرة", "simple", "minor", "quick")):
        complexity_level = "simple"
        complexity_factor = COMPLEXITY_FACTORS["simple"]
    else:
        complexity_level = "medium"
        complexity_factor = COMPLEXITY_FACTORS["medium"]

    task_info = _lookup_catalog_task(detected, explicit_task)
    if task_info is None and text:
        task_info = _match_catalog_task_from_text(detected, text)

    meta = SERVICE_META.get(detected, {"en": detected.replace("_", " ").title(), "ar": detected})
    rule = DIAGNOSIS_KEYWORDS.get(detected, {})

    return {
        "service_type": detected,
        "service_name_en": meta["en"],
        "service_name_ar": meta["ar"],
        "job_subcategory": task_info["job_subcategory"] if task_info else None,
        "job_subcategory_ar": task_info["job_subcategory_ar"] if task_info else None,
        "confidence": confidence,
        "urgency": "high" if is_urgent else "normal",
        "complexity_level": complexity_level,
        "complexity_factor": complexity_factor,
        "matched_keywords": matched,
        "advice_en": rule.get("advice_en", "Describe exact symptoms and share a photo if available."),
        "advice_ar": rule.get("advice_ar", "صف المشكلة بدقة وأرفق صورة إن أمكن لتقدير أدق."),
    }


app = FastAPI(title="San3a AI Service", version="2.0.0")


@app.get("/internal/ai/health")
def health() -> dict[str, Any]:
    return {
        "status": "ok",
        "model_mode": STATE.mode,
        "model_version": STATE.model_version,
        "load_error": STATE.load_error,
        "supported_services": list(APP_SPECIALTIES),
        "catalog_tasks_count": int(len(STATE.catalog_df)) if STATE.catalog_df is not None else 0,
        "tech_table_rows": int(len(STATE.tech_df)) if STATE.tech_df is not None else 0,
    }


@app.get("/internal/ai/catalog")
def get_catalog() -> dict[str, Any]:
    tasks_by_service: dict[str, list[dict[str, Any]]] = {s: [] for s in APP_SPECIALTIES}
    if STATE.catalog_df is not None:
        for _, row in STATE.catalog_df.iterrows():
            svc = str(row["service_type"])
            if svc in tasks_by_service:
                tasks_by_service[svc].append(
                    {
                        "job_subcategory": str(row["job_subcategory"]),
                        "job_subcategory_ar": str(row["job_subcategory_ar"]),
                        "min_duration_minutes": int(row["min_duration_minutes"]),
                        "typical_duration_minutes": int(row["typical_duration_minutes"]),
                        "max_duration_minutes": int(row["max_duration_minutes"]),
                        "estimate_basis": str(row["estimate_basis"]),
                    }
                )
    return {
        "services": [
            {
                "service_type": svc,
                "name_en": SERVICE_META[svc]["en"],
                "name_ar": SERVICE_META[svc]["ar"],
                "hourly_rate_egp": pricing_mod.HOURLY_RATES[svc],
                "tasks": tasks_by_service[svc],
            }
            for svc in APP_SPECIALTIES
        ]
    }


@app.post("/internal/ai/quote", dependencies=[Depends(verify_internal_key)])
def post_quote(req: QuoteRequest) -> dict[str, Any]:
    return _compute_quote(req)


@app.post("/internal/ai/recommend", dependencies=[Depends(verify_internal_key)])
def post_recommend(req: RecommendRequest) -> dict[str, Any]:
    svc = normalize_service_type(req.service_type)
    if not svc:
        raise HTTPException(status_code=400, detail=f"Unsupported service_type: {req.service_type}")

    predicted_price = req.predicted_price
    quote_data: Optional[dict[str, Any]] = None
    if predicted_price is None:
        quote_data = _compute_quote(QuoteRequest(service_type=svc))
        predicted_price = float(quote_data["total_egp"])

    recs = _recommend_technicians(
        RecommendRequest(
            service_type=svc,
            governorate=req.governorate,
            city=req.city,
            area=req.area,
            predicted_price=predicted_price,
            top_k=req.top_k,
            min_jobs=req.min_jobs,
            candidates=req.candidates,
        )
    )
    return {
        "service_type": svc,
        "predicted_price": predicted_price,
        "quote": quote_data,
        "model_version": STATE.model_version,
        "recommendations": recs,
    }


@app.post("/internal/ai/diagnose", dependencies=[Depends(verify_internal_key)])
def post_diagnose(req: DiagnoseRequest) -> dict[str, Any]:
    if not req.problem_text.strip() and not req.service_type:
        raise HTTPException(
            status_code=400,
            detail="Either problem_text or service_type must be provided.",
        )

    diag = _diagnose_problem(
        req.problem_text,
        explicit_service=req.service_type,
        explicit_task=req.job_subcategory,
        explicit_complexity=req.complexity_level,
    )
    quote_data = _compute_quote(
        QuoteRequest(
            service_type=diag["service_type"],
            job_subcategory=diag["job_subcategory"],
            complexity_level=diag["complexity_level"],
            day_of_week=req.day_of_week,
            time_of_day=req.time_of_day,
            weather_condition=req.weather_condition,
            complexity_factor=float(diag["complexity_factor"]),
        )
    )
    recs = _recommend_technicians(
        RecommendRequest(
            service_type=diag["service_type"],
            governorate=req.governorate,
            city=req.city,
            area=req.area,
            predicted_price=float(quote_data["total_egp"]),
            top_k=req.top_k,
            min_jobs=1,
            candidates=req.candidates,
        )
    )
    return {
        "diagnosis": diag,
        "quote": quote_data,
        "recommendations": recs,
    }
