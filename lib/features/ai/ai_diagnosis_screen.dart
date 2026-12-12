import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/san3a_background.dart';
import '../../data/models/ai_models.dart';
import '../../data/models/service_item.dart';
import '../../data/repositories/ai_repository.dart';
import '../../state/account_controller.dart';

/// Interactive AI Duration & Price Estimator and Smart Technician Recommender,
/// aligned with the deployment catalog (`duration_model.joblib` + `job_catalog.csv`)
/// and scoped strictly to the 6 specialties available in San3a.
class AiDiagnosisScreen extends StatefulWidget {
  const AiDiagnosisScreen({super.key, this.initialProblem});

  final String? initialProblem;

  @override
  State<AiDiagnosisScreen> createState() => _AiDiagnosisScreenState();
}

class _AiDiagnosisScreenState extends State<AiDiagnosisScreen> {
  final TextEditingController _areaCtrl = TextEditingController();

  List<AiServiceCatalogItem> _catalog = _defaultCatalog;
  String _selectedServiceType = 'plumbing';
  String? _selectedTaskKey = 'leaking_faucet';
  String? _userCity;
  String? _userArea;

  bool _loading = false;
  String? _error;
  AiDiagnosisResult? _result;

  static const List<AiServiceCatalogItem> _defaultCatalog =
      <AiServiceCatalogItem>[
    AiServiceCatalogItem(
      serviceType: 'plumbing',
      scId: 1,
      seId: 1,
      nameEn: 'Plumbing',
      nameAr: 'سباكة',
      hourlyRateEgp: 160.0,
      tasks: <AiCatalogTask>[
        AiCatalogTask(jobSubcategory: 'leaking_faucet', jobSubcategoryAr: 'إصلاح تسريب حنفية', minDurationMinutes: 30, typicalDurationMinutes: 45, maxDurationMinutes: 60, estimateBasis: 'benchmark'),
        AiCatalogTask(jobSubcategory: 'replace_faucet', jobSubcategoryAr: 'تغيير حنفية', minDurationMinutes: 60, typicalDurationMinutes: 90, maxDurationMinutes: 120, estimateBasis: 'benchmark'),
        AiCatalogTask(jobSubcategory: 'unclog_sink', jobSubcategoryAr: 'تسليك حوض أو صرف', minDurationMinutes: 30, typicalDurationMinutes: 60, maxDurationMinutes: 90, estimateBasis: 'benchmark'),
        AiCatalogTask(jobSubcategory: 'leaking_pipe', jobSubcategoryAr: 'إصلاح تسريب ماسورة ظاهرة', minDurationMinutes: 60, typicalDurationMinutes: 120, maxDurationMinutes: 180, estimateBasis: 'benchmark'),
      ],
    ),
    AiServiceCatalogItem(
      serviceType: 'electrical',
      scId: 2,
      seId: 2,
      nameEn: 'Electrical',
      nameAr: 'كهرباء',
      hourlyRateEgp: 160.0,
      tasks: <AiCatalogTask>[
        AiCatalogTask(jobSubcategory: 'replace_outlet', jobSubcategoryAr: 'تغيير بريزة', minDurationMinutes: 20, typicalDurationMinutes: 40, maxDurationMinutes: 60, estimateBasis: 'benchmark'),
        AiCatalogTask(jobSubcategory: 'install_light', jobSubcategoryAr: 'تركيب نجفة أو وحدة إضاءة', minDurationMinutes: 30, typicalDurationMinutes: 60, maxDurationMinutes: 90, estimateBasis: 'benchmark'),
        AiCatalogTask(jobSubcategory: 'breaker_repair', jobSubcategoryAr: 'تغيير قاطع كهرباء', minDurationMinutes: 60, typicalDurationMinutes: 90, maxDurationMinutes: 120, estimateBasis: 'benchmark'),
        AiCatalogTask(jobSubcategory: 'short_circuit', jobSubcategoryAr: 'تشخيص وإصلاح قفلة كهرباء', minDurationMinutes: 60, typicalDurationMinutes: 120, maxDurationMinutes: 240, estimateBasis: 'benchmark'),
      ],
    ),
    AiServiceCatalogItem(
      serviceType: 'carpentry',
      scId: 3,
      seId: 4,
      nameEn: 'Carpentry',
      nameAr: 'نجارة',
      hourlyRateEgp: 158.33,
      tasks: <AiCatalogTask>[
        AiCatalogTask(jobSubcategory: 'door_adjust', jobSubcategoryAr: 'ضبط باب بيحك أو لا يغلق', minDurationMinutes: 30, typicalDurationMinutes: 60, maxDurationMinutes: 90, estimateBasis: 'benchmark'),
        AiCatalogTask(jobSubcategory: 'replace_door_handle', jobSubcategoryAr: 'تغيير مقبض باب', minDurationMinutes: 20, typicalDurationMinutes: 30, maxDurationMinutes: 45, estimateBasis: 'benchmark'),
        AiCatalogTask(jobSubcategory: 'cabinet_hinge', jobSubcategoryAr: 'ضبط أو تغيير مفصلات دولاب', minDurationMinutes: 20, typicalDurationMinutes: 40, maxDurationMinutes: 60, estimateBasis: 'benchmark'),
        AiCatalogTask(jobSubcategory: 'cabinet_repair', jobSubcategoryAr: 'إصلاح درج أو ضلفة دولاب', minDurationMinutes: 45, typicalDurationMinutes: 90, maxDurationMinutes: 180, estimateBasis: 'benchmark'),
      ],
    ),
    AiServiceCatalogItem(
      serviceType: 'painting',
      scId: 4,
      seId: 5,
      nameEn: 'Painting',
      nameAr: 'نقاشة ودهانات',
      hourlyRateEgp: 65.63,
      tasks: <AiCatalogTask>[
        AiCatalogTask(jobSubcategory: 'paint_one_wall', jobSubcategoryAr: 'دهان حائط واحد', minDurationMinutes: 60, typicalDurationMinutes: 90, maxDurationMinutes: 120, estimateBasis: 'benchmark'),
        AiCatalogTask(jobSubcategory: 'paint_small_room', jobSubcategoryAr: 'دهان غرفة صغيرة', minDurationMinutes: 240, typicalDurationMinutes: 360, maxDurationMinutes: 480, estimateBasis: 'benchmark'),
        AiCatalogTask(jobSubcategory: 'wall_crack_repair', jobSubcategoryAr: 'معالجة شروخ بسيطة', minDurationMinutes: 60, typicalDurationMinutes: 120, maxDurationMinutes: 180, estimateBasis: 'benchmark'),
      ],
    ),
    AiServiceCatalogItem(
      serviceType: 'ac_repair',
      scId: 5,
      seId: 6,
      nameEn: 'AC Repair',
      nameAr: 'صيانة وتصليح تكييفات',
      hourlyRateEgp: 141.67,
      tasks: <AiCatalogTask>[
        AiCatalogTask(jobSubcategory: 'ac_cleaning', jobSubcategoryAr: 'تنظيف تكييف سبليت', minDurationMinutes: 60, typicalDurationMinutes: 90, maxDurationMinutes: 120, estimateBasis: 'provisional'),
        AiCatalogTask(jobSubcategory: 'ac_weak_cooling', jobSubcategoryAr: 'تشخيص ضعف التبريد', minDurationMinutes: 45, typicalDurationMinutes: 90, maxDurationMinutes: 150, estimateBasis: 'provisional'),
        AiCatalogTask(jobSubcategory: 'ac_refrigerant_charge', jobSubcategoryAr: 'شحن فريون بعد الكشف والإصلاح', minDurationMinutes: 60, typicalDurationMinutes: 90, maxDurationMinutes: 150, estimateBasis: 'provisional'),
      ],
    ),
    AiServiceCatalogItem(
      serviceType: 'cleaning',
      scId: 6,
      seId: 7,
      nameEn: 'Cleaning',
      nameAr: 'تنظيف',
      hourlyRateEgp: 81.25,
      tasks: <AiCatalogTask>[
        AiCatalogTask(jobSubcategory: 'small_apartment', jobSubcategoryAr: 'تنظيف شقة صغيرة', minDurationMinutes: 120, typicalDurationMinutes: 180, maxDurationMinutes: 240, estimateBasis: 'provisional'),
        AiCatalogTask(jobSubcategory: 'kitchen_deep_clean', jobSubcategoryAr: 'تنظيف عميق للمطبخ', minDurationMinutes: 90, typicalDurationMinutes: 150, maxDurationMinutes: 240, estimateBasis: 'provisional'),
        AiCatalogTask(jobSubcategory: 'post_maintenance_clean', jobSubcategoryAr: 'تنظيف بعد أعمال صيانة', minDurationMinutes: 90, typicalDurationMinutes: 180, maxDurationMinutes: 300, estimateBasis: 'provisional'),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    final addrs = AccountController.instance.addresses;
    if (addrs.isNotEmpty) {
      _userCity = addrs.first.city;
      _userArea = addrs.first.area;
      _areaCtrl.text = addrs.first.area.isNotEmpty
          ? addrs.first.area
          : addrs.first.city;
    }
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    try {
      final List<AiServiceCatalogItem> items =
          await ApiAiRepository.instance.fetchCatalog();
      if (!mounted || items.isEmpty) return;
      setState(() {
        _catalog = items;
        final AiServiceCatalogItem current = _selectedSpecialtyItem;
        if (current.tasks.isNotEmpty &&
            !current.tasks.any((t) => t.jobSubcategory == _selectedTaskKey)) {
          _selectedTaskKey = current.tasks.first.jobSubcategory;
        }
      });
    } catch (_) {
      // Keep built-in 6-specialty fallback catalog cleanly
    }
  }

  @override
  void dispose() {
    _areaCtrl.dispose();
    super.dispose();
  }

  AiServiceCatalogItem get _selectedSpecialtyItem {
    for (final AiServiceCatalogItem item in _catalog) {
      if (item.serviceType == _selectedServiceType) return item;
    }
    return _catalog.first;
  }

  Future<void> _analyze() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });

    final String locInput = _areaCtrl.text.trim();
    final bool usingSavedArea = locInput.isEmpty ||
        locInput == (_userArea ?? '') ||
        locInput == (_userCity ?? '');
    try {
      final AiDiagnosisResult res = await ApiAiRepository.instance.diagnose(
        serviceType: _selectedServiceType,
        jobSubcategory: _selectedTaskKey,
        complexityLevel: 'medium',
        governorate: locInput.isNotEmpty ? locInput : (_userArea ?? 'Beheira'),
        city: usingSavedArea ? _userCity : locInput,
        area: locInput.isNotEmpty ? locInput : _userArea,
        topK: 5,
      );
      if (!mounted) return;
      setState(() {
        _result = res;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppL10n.pick(
          'Could not reach AI service. Check backend connection.',
          'تعذر الاتصال بخدمة الذكاء الاصطناعي. تأكد من تشغيل السيرفر.',
        );
        _loading = false;
      });
    }
  }

  void _bookWithService(
    AiDiagnosisResult res, {
    AiRecommendedTechnician? tech,
  }) {
    final HomeService svc = res.toHomeService();
    final String serviceLabel =
        AppL10n.isAr ? res.serviceNameAr : res.serviceNameEn;
    Navigator.of(context).pushNamed(
      AppRoutes.createRequest,
      arguments: <String, Object?>{
        'service': svc,
        if (tech != null)
          'technician': tech.toTechnician(
            seId: res.seId,
            profession: serviceLabel,
          ),
        'fee': res.quote.recommendedFeeInt,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = AppL10n.isAr;
    return Scaffold(
      body: San3aBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppL10n.pick(
                          'AI Duration, Quote & Craftsmen',
                          'تقدير المدة والسعر وترشيح الصنايعية',
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _buildInputCard(isAr),
                      if (_error != null) ...<Widget>[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3F1D2B),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.redAccent.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            _error!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ],
                      if (_result != null) ...<Widget>[
                        const SizedBox(height: 18),
                        _buildDiagnosisCard(_result!, isAr),
                        const SizedBox(height: 14),
                        _buildQuoteCard(_result!, isAr),
                        const SizedBox(height: 16),
                        _buildRecommendationsSection(_result!, isAr),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard(bool isAr) {
    final AiServiceCatalogItem selectedSpec = _selectedSpecialtyItem;
    final List<AiCatalogTask> tasks = selectedSpec.tasks;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.emeraldCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.emeraldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            AppL10n.pick('1. Craft Specialty', '١. التخصص المطلوب'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _catalog.map((AiServiceCatalogItem item) {
              final bool active = _selectedServiceType == item.serviceType;
              return ChoiceChip(
                label: Text(item.label(isArabic: isAr)),
                selected: active,
                selectedColor: AppColors.primary,
                backgroundColor: const Color(0xFF0A241E),
                side: const BorderSide(color: AppColors.emeraldBorder),
                labelStyle: TextStyle(
                  color: active ? const Color(0xFF052E20) : Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedServiceType = item.serviceType;
                    _selectedTaskKey = item.tasks.isNotEmpty
                        ? item.tasks.first.jobSubcategory
                        : null;
                  });
                },
              );
            }).toList(),
          ),
          if (tasks.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            Text(
              AppL10n.pick('2. Specific Job Type', '٢. نوع الشغلانة'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF0A241E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.emeraldBorder),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String?>(
                  value: tasks.any((t) => t.jobSubcategory == _selectedTaskKey)
                      ? _selectedTaskKey
                      : tasks.first.jobSubcategory,
                  isExpanded: true,
                  dropdownColor: const Color(0xFF0A241E),
                  iconEnabledColor: AppColors.primary,
                  style: const TextStyle(color: Colors.white, fontSize: 13.5),
                  items: tasks
                      .map(
                        (AiCatalogTask t) => DropdownMenuItem<String?>(
                          value: t.jobSubcategory,
                          child: Text(t.label(isArabic: isAr)),
                        ),
                      )
                      .toList(),
                  onChanged: (String? val) {
                    setState(() => _selectedTaskKey = val);
                  },
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            AppL10n.pick('3. Location', '٣. المنطقة / المحافظة'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _areaCtrl,
            style: const TextStyle(color: Colors.white, fontSize: 13.5),
            decoration: InputDecoration(
              prefixIcon: const Icon(
                Icons.location_on_outlined,
                color: AppColors.primary,
                size: 18,
              ),
              hintText: AppL10n.pick(
                'Area / Governorate (optional, e.g. Beheira)',
                'المنطقة / المحافظة (اختياري، مثال: البحيرة)',
              ),
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.45)),
              filled: true,
              fillColor: const Color(0xFF0A241E),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.emeraldBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.emeraldBorder),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _loading ? null : _analyze,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: const Color(0xFF052E20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF052E20),
                      ),
                    )
                  : const Icon(Icons.auto_awesome_rounded, size: 20),
              label: Text(
                _loading
                    ? AppL10n.pick('Estimating...', 'جاري التقدير...')
                    : AppL10n.pick(
                        'Estimate Duration, Price & Craftsmen',
                        'قدّر المدة والسعر ورشّح صنايعية',
                      ),
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnosisCard(AiDiagnosisResult res, bool isAr) {
    final String craft = isAr ? res.serviceNameAr : res.serviceNameEn;
    final String? taskName = isAr
        ? res.jobSubcategoryAr
        : res.jobSubcategory?.replaceAll('_', ' ');
    final String advice = isAr ? res.adviceAr : res.adviceEn;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.emeraldCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  craft,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
              ),
              if (taskName != null && taskName.isNotEmpty) ...<Widget>[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    taskName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
          if (advice.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.tips_and_updates_rounded,
                  color: AppColors.creamCircle,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    advice,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuoteCard(AiDiagnosisResult res, bool isAr) {
    final AiQuote q = res.quote;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.emeraldCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.emeraldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                AppL10n.pick('AI Price & Duration Estimate', 'تقدير الوقت والتكلفة'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${q.recommendedFeeInt} ${AppL10n.pick('EGP', 'ج.م')}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _kvRow(
            AppL10n.pick('Expected Duration', 'المدة المتوقعة'),
            q.durationLabel(isArabic: isAr),
          ),
          const SizedBox(height: 6),
          _kvRow(
            AppL10n.pick('Duration Range (10–90%)', 'مدى الوقت المتوقع'),
            q.durationRangeLabel(isArabic: isAr),
          ),
          const SizedBox(height: 6),
          _kvRow(
            AppL10n.pick('Hourly Rate', 'سعر الساعة'),
            '${q.hourlyRateEgp.toStringAsFixed(0)} ${AppL10n.pick('EGP/hr', 'ج.م/ساعة')}',
          ),
          const SizedBox(height: 6),
          _kvRow(
            AppL10n.pick('Craftsman Labor', 'أجر العمل (المصنعية)'),
            '${q.laborEgp.round()} ${AppL10n.pick('EGP', 'ج.م')}',
          ),
          const SizedBox(height: 6),
          _kvRow(
            AppL10n.pick('Platform Fee (15%)', 'عمولة المنصة (١٥٪)'),
            '${q.commissionEgp.round()} ${AppL10n.pick('EGP', 'ج.م')}',
          ),
          const SizedBox(height: 6),
          _kvRow(
            AppL10n.pick('Expected Price Range', 'مدى السعر المتوقع'),
            q.rangeLabel(isArabic: isAr),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              onPressed: () => _bookWithService(res),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: const Color(0xFF052E20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                AppL10n.pick(
                  'Book Now (${q.recommendedFeeInt} EGP Budget)',
                  'اطلب الخدمة الآن (${q.recommendedFeeInt} ج.م)',
                ),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kvRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.72),
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationsSection(AiDiagnosisResult res, bool isAr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          AppL10n.pick(
            'Top AI-Recommended Craftsmen',
            'أفضل الصنايعية المرشحين ليك',
          ),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        if (res.recommendations.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.emeraldCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.emeraldBorder),
            ),
            child: Text(
              AppL10n.pick(
                'No matching craftsmen found in this specialty yet. Submit an open request and nearby providers will send offers.',
                'لا يوجد صنايعية متاحون حالياً لهذا التخصص، يمكنك إرسال طلب عام لاستقبال عروض الأسعار.',
              ),
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          )
        else
          ...res.recommendations.map(
            (AiRecommendedTechnician tech) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.emeraldCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.emeraldBorder),
              ),
              child: Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.18),
                    child: Text(
                      tech.technicianName.isNotEmpty
                          ? tech.technicianName[0].toUpperCase()
                          : 'S',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                tech.technicianName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${tech.matchPercent}% ${AppL10n.pick('Fit', 'تطابق')}',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '★ ${tech.avgRating.toStringAsFixed(1)} • ${tech.completedJobs} ${AppL10n.pick('jobs', 'عمل')} • ~${tech.avgPrice.round()} ${AppL10n.pick('EGP', 'ج.م')}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => _bookWithService(res, tech: tech),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: const Color(0xFF052E20),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      AppL10n.pick('Book', 'احجز'),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
