import '../../data/models/service_item.dart';
import '../../data/models/technician.dart';

class AiCatalogTask {
  const AiCatalogTask({
    required this.jobSubcategory,
    required this.jobSubcategoryAr,
    required this.minDurationMinutes,
    required this.typicalDurationMinutes,
    required this.maxDurationMinutes,
    required this.estimateBasis,
  });

  final String jobSubcategory;
  final String jobSubcategoryAr;
  final int minDurationMinutes;
  final int typicalDurationMinutes;
  final int maxDurationMinutes;
  final String estimateBasis;

  String label({bool isArabic = false}) {
    if (isArabic) return jobSubcategoryAr;
    return jobSubcategory
        .split('_')
        .map((String w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  factory AiCatalogTask.fromJson(Map<String, dynamic> json) {
    return AiCatalogTask(
      jobSubcategory: (json['job_subcategory'] as String?) ?? '',
      jobSubcategoryAr: (json['job_subcategory_ar'] as String?) ?? '',
      minDurationMinutes: (json['min_duration_minutes'] as num?)?.toInt() ?? 30,
      typicalDurationMinutes: (json['typical_duration_minutes'] as num?)?.toInt() ?? 60,
      maxDurationMinutes: (json['max_duration_minutes'] as num?)?.toInt() ?? 90,
      estimateBasis: (json['estimate_basis'] as String?) ?? 'benchmark',
    );
  }
}

class AiServiceCatalogItem {
  const AiServiceCatalogItem({
    required this.serviceType,
    required this.scId,
    required this.seId,
    required this.nameEn,
    required this.nameAr,
    required this.hourlyRateEgp,
    required this.tasks,
  });

  final String serviceType;
  final int scId;
  final int seId;
  final String nameEn;
  final String nameAr;
  final double hourlyRateEgp;
  final List<AiCatalogTask> tasks;

  String label({bool isArabic = false}) => isArabic ? nameAr : nameEn;

  factory AiServiceCatalogItem.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawTasks = (json['tasks'] as List<dynamic>?) ?? <dynamic>[];
    return AiServiceCatalogItem(
      serviceType: (json['service_type'] as String?) ?? 'electrical',
      scId: (json['sc_id'] as num?)?.toInt() ?? 2,
      seId: (json['se_id'] as num?)?.toInt() ?? 2,
      nameEn: (json['name_en'] as String?) ?? 'Service',
      nameAr: (json['name_ar'] as String?) ?? 'خدمة',
      hourlyRateEgp: (json['hourly_rate_egp'] as num?)?.toDouble() ?? 160.0,
      tasks: rawTasks
          .whereType<Map<String, dynamic>>()
          .map(AiCatalogTask.fromJson)
          .toList(),
    );
  }
}

class AiQuote {
  const AiQuote({
    required this.serviceType,
    required this.seId,
    required this.scId,
    required this.serviceNameEn,
    required this.serviceNameAr,
    required this.predictedHours,
    required this.hoursLow,
    required this.hoursHigh,
    required this.hourlyRateEgp,
    required this.laborEgp,
    required this.commissionEgp,
    required this.totalEgp,
    required this.totalLowEgp,
    required this.totalHighEgp,
    required this.pricingSource,
    required this.source,
    this.jobSubcategory,
    this.jobSubcategoryAr,
    this.complexityLevel = 'medium',
    this.complexityFactor = 1.0,
    this.durationMinutes = 60.0,
    this.rangeLowMinutes = 40.0,
    this.rangeHighMinutes = 90.0,
  });

  final String serviceType;
  final int seId;
  final int scId;
  final String serviceNameEn;
  final String serviceNameAr;
  final String? jobSubcategory;
  final String? jobSubcategoryAr;
  final String complexityLevel;
  final double complexityFactor;
  final double durationMinutes;
  final double rangeLowMinutes;
  final double rangeHighMinutes;
  final double predictedHours;
  final double hoursLow;
  final double hoursHigh;
  final double hourlyRateEgp;
  final double laborEgp;
  final double commissionEgp;
  final double totalEgp;
  final double totalLowEgp;
  final double totalHighEgp;
  final String pricingSource;
  final String source;

  int get recommendedFeeInt => totalEgp.round();

  String rangeLabel({bool isArabic = false}) {
    final int lo = totalLowEgp.round();
    final int hi = totalHighEgp.round();
    return isArabic ? '$lo - $hi ج.م' : '$lo - $hi EGP';
  }

  static String formatMinutes(double minutes, {bool isArabic = false}) {
    final int total = minutes.round();
    final int h = total ~/ 60;
    final int m = total % 60;
    if (!isArabic) {
      if (h > 0 && m > 0) return '$h hr $m min';
      if (h > 0) return '$h hr${h > 1 ? 's' : ''}';
      return '$m mins';
    }
    String arUnit(int n, String s, String d, String p, String many) {
      if (n == 1) return '$n $s';
      if (n == 2) return '$n $d';
      if (n >= 3 && n <= 10) return '$n $p';
      return '$n $many';
    }

    final String hStr = h > 0 ? arUnit(h, 'ساعة', 'ساعتين', 'ساعات', 'ساعة') : '';
    final String mStr = m > 0 ? arUnit(m, 'دقيقة', 'دقيقتين', 'دقائق', 'دقيقة') : '';
    if (hStr.isNotEmpty && mStr.isNotEmpty) return '$hStr و$mStr';
    if (hStr.isNotEmpty) return hStr;
    return mStr.isNotEmpty ? mStr : '0 دقيقة';
  }

  String durationLabel({bool isArabic = false}) =>
      formatMinutes(durationMinutes, isArabic: isArabic);

  String durationRangeLabel({bool isArabic = false}) =>
      '${formatMinutes(rangeLowMinutes, isArabic: isArabic)} – ${formatMinutes(rangeHighMinutes, isArabic: isArabic)}';

  factory AiQuote.fromJson(Map<String, dynamic> json) {
    final double predHrs = (json['predicted_hours'] as num?)?.toDouble() ?? 1.5;
    final double loHrs = (json['hours_low'] as num?)?.toDouble() ?? (predHrs * 0.78);
    final double hiHrs = (json['hours_high'] as num?)?.toDouble() ?? (predHrs * 1.28);

    return AiQuote(
      serviceType: (json['service_type'] as String?) ?? 'electrical',
      seId: (json['se_id'] as num?)?.toInt() ?? 2,
      scId: (json['sc_id'] as num?)?.toInt() ?? 2,
      serviceNameEn: (json['service_name_en'] as String?) ?? 'Service',
      serviceNameAr: (json['service_name_ar'] as String?) ?? 'خدمة',
      jobSubcategory: json['job_subcategory'] as String?,
      jobSubcategoryAr: json['job_subcategory_ar'] as String?,
      complexityLevel: (json['complexity_level'] as String?) ?? 'medium',
      complexityFactor: (json['complexity_factor'] as num?)?.toDouble() ?? 1.0,
      durationMinutes: (json['duration_minutes'] as num?)?.toDouble() ?? (predHrs * 60.0),
      rangeLowMinutes: (json['range_low_minutes'] as num?)?.toDouble() ?? (loHrs * 60.0),
      rangeHighMinutes: (json['range_high_minutes'] as num?)?.toDouble() ?? (hiHrs * 60.0),
      predictedHours: predHrs,
      hoursLow: loHrs,
      hoursHigh: hiHrs,
      hourlyRateEgp: (json['hourly_rate_egp'] as num?)?.toDouble() ?? 160,
      laborEgp: (json['labor_egp'] as num?)?.toDouble() ?? 200,
      commissionEgp: (json['commission_egp'] as num?)?.toDouble() ?? 30,
      totalEgp: (json['total_egp'] as num?)?.toDouble() ?? 230,
      totalLowEgp: (json['total_low_egp'] as num?)?.toDouble() ?? 190,
      totalHighEgp: (json['total_high_egp'] as num?)?.toDouble() ?? 290,
      pricingSource: (json['pricing_source'] as String?) ?? 'ai',
      source: (json['source'] as String?) ?? 'ts_fallback',
    );
  }
}

class AiRecommendedTechnician {
  const AiRecommendedTechnician({
    required this.srId,
    required this.uId,
    required this.technicianId,
    required this.technicianName,
    required this.avatarUrl,
    required this.isOnline,
    required this.serviceType,
    required this.governorate,
    required this.city,
    required this.area,
    required this.completedJobs,
    required this.avgRating,
    required this.avgPrice,
    required this.avgResponse,
    required this.score,
    this.priceFrom,
    this.priceTo,
  });

  final int? srId;
  final int? uId;
  final String technicianId;
  final String technicianName;
  final String? avatarUrl;
  final bool isOnline;
  final String serviceType;
  final String? governorate;
  final String? city;
  final String? area;
  final int completedJobs;
  final double avgRating;
  final double avgPrice;
  final double avgResponse;
  final double score;
  final double? priceFrom;
  final double? priceTo;

  int get matchPercent => (score * 100).round().clamp(1, 99);

  Technician toTechnician({int? seId, String? profession}) {
    return Technician(
      id: (srId ?? technicianId).toString(),
      srId: srId,
      uId: uId,
      seId: seId,
      name: technicianName,
      categoryId: serviceType,
      profession: profession ?? serviceType,
      rating: avgRating,
      reviewCount: completedJobs,
      distanceKm: 2.0,
      inspectionFee: (priceFrom ?? avgPrice).round(),
      isVerified: true,
      isAvailable: isOnline,
      area: area ?? city ?? governorate ?? 'Beheira',
      completedJobs: completedJobs,
      profileImage: avatarUrl,
    );
  }

  factory AiRecommendedTechnician.fromJson(Map<String, dynamic> json) {
    return AiRecommendedTechnician(
      srId: (json['sr_id'] as num?)?.toInt(),
      uId: (json['u_id'] as num?)?.toInt(),
      technicianId: (json['technician_id'] ?? '').toString(),
      technicianName: (json['technician_name'] as String?) ?? 'Technician',
      avatarUrl: json['avatar_url'] as String?,
      isOnline: (json['is_online'] as bool?) ?? false,
      serviceType: (json['service_type'] as String?) ?? 'electrical',
      governorate: json['governorate'] as String?,
      city: json['city'] as String?,
      area: json['area'] as String?,
      completedJobs: (json['n_jobs'] as num?)?.toInt() ?? 0,
      avgRating: (json['avg_rating'] as num?)?.toDouble() ?? 4.5,
      avgPrice: (json['avg_price'] as num?)?.toDouble() ?? 250,
      avgResponse: (json['avg_response'] as num?)?.toDouble() ?? 15,
      score: (json['score'] as num?)?.toDouble() ?? 0.75,
      priceFrom: (json['price_from'] as num?)?.toDouble(),
      priceTo: (json['price_to'] as num?)?.toDouble(),
    );
  }
}

class AiDiagnosisResult {
  const AiDiagnosisResult({
    required this.serviceType,
    required this.seId,
    required this.scId,
    required this.serviceNameEn,
    required this.serviceNameAr,
    required this.confidence,
    required this.urgency,
    required this.adviceEn,
    required this.adviceAr,
    required this.quote,
    required this.recommendations,
    required this.source,
    this.jobSubcategory,
    this.jobSubcategoryAr,
    this.complexityLevel = 'medium',
    this.complexityFactor = 1.0,
  });

  final String serviceType;
  final int seId;
  final int scId;
  final String serviceNameEn;
  final String serviceNameAr;
  final String? jobSubcategory;
  final String? jobSubcategoryAr;
  final String complexityLevel;
  final double complexityFactor;
  final double confidence;
  final String urgency;
  final String adviceEn;
  final String adviceAr;
  final AiQuote quote;
  final List<AiRecommendedTechnician> recommendations;
  final String source;

  bool get isUrgent => urgency == 'high';

  HomeService toHomeService() {
    return HomeService(
      id: seId.toString(),
      seId: seId,
      scId: scId,
      name: serviceNameEn,
      description: adviceEn,
      icon: HomeService.fromJson(<String, dynamic>{
        'se_id': seId,
        'sc_id': scId,
        'se_name': serviceNameEn,
      }).icon,
      minPrice: quote.totalLowEgp.round(),
      maxPrice: quote.totalHighEgp.round(),
      categoryId: serviceType,
      estimatedDuration: quote.durationMinutes.round(),
    );
  }

  factory AiDiagnosisResult.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> diag =
        (json['diagnosis'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final Map<String, dynamic> quoteJson =
        (json['quote'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final List<dynamic> rawRecs =
        (json['recommendations'] as List<dynamic>?) ?? <dynamic>[];

    return AiDiagnosisResult(
      serviceType: (diag['service_type'] as String?) ?? 'electrical',
      seId: (diag['se_id'] as num?)?.toInt() ?? 2,
      scId: (diag['sc_id'] as num?)?.toInt() ?? 2,
      serviceNameEn: (diag['service_name_en'] as String?) ?? 'Service',
      serviceNameAr: (diag['service_name_ar'] as String?) ?? 'خدمة',
      jobSubcategory: diag['job_subcategory'] as String?,
      jobSubcategoryAr: diag['job_subcategory_ar'] as String?,
      complexityLevel: (diag['complexity_level'] as String?) ?? 'medium',
      complexityFactor: (diag['complexity_factor'] as num?)?.toDouble() ?? 1.0,
      confidence: (diag['confidence'] as num?)?.toDouble() ?? 0.8,
      urgency: (diag['urgency'] as String?) ?? 'normal',
      adviceEn: (diag['advice_en'] as String?) ?? '',
      adviceAr: (diag['advice_ar'] as String?) ?? '',
      quote: AiQuote.fromJson(quoteJson),
      recommendations: rawRecs
          .whereType<Map<String, dynamic>>()
          .map(AiRecommendedTechnician.fromJson)
          .toList(),
      source: (json['source'] as String?) ?? 'ts_fallback',
    );
  }
}
