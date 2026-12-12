import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/localization/search_helpers.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/san3a_background.dart';
import '../../core/widgets/san3a_tech_avatar.dart';
import '../../data/models/home_data.dart';
import '../../data/models/technician.dart';
import '../../data/repositories/home_repository.dart';

/// Route: AppRoutes.categories ('/categories') — "All Service" matching Frame 28.png.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({
    super.key,
    required this.repository,
    this.selectedCategoryId,
  });

  final HomeRepository repository;
  final String? selectedCategoryId;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final TextEditingController _search = TextEditingController();
  late String _selectedFilter = widget.selectedCategoryId ?? 'all';
  List<Technician> _technicians = <Technician>[];
  bool _loading = true;
  Timer? _debounce;

  static const List<MapEntry<String, String>> _filters =
      <MapEntry<String, String>>[
    MapEntry<String, String>('all', 'All'),
    MapEntry<String, String>('plumbing', 'Plumbing'),
    MapEntry<String, String>('cleaning', 'Cleaning'),
    MapEntry<String, String>('electrical', 'Electrical'),
    MapEntry<String, String>('carpentry', 'Carpentry'),
    MapEntry<String, String>('painting', 'Painting'),
    MapEntry<String, String>('ac_repair', 'AC Repair'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      if (widget.repository is ApiHomeRepository) {
        final List<Technician> list =
            await ApiHomeRepository.instance.fetchProviders(limit: 200);
        if (!mounted) return;
        setState(() {
          _technicians = list;
          _loading = false;
        });
        return;
      }
      final HomeData data = await widget.repository.fetchHome();
      if (!mounted) return;
      setState(() {
        _technicians = data.technicians;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  List<Technician> get _filtered {
    final String activeFilter = _selectedFilter.toLowerCase() == 'ac'
        ? 'ac_repair'
        : _selectedFilter.toLowerCase();

    return _technicians.where((Technician t) {
      final String tCat = t.categoryId.toLowerCase() == 'ac'
          ? 'ac_repair'
          : t.categoryId.toLowerCase();
      final bool catMatch = activeFilter == 'all' || tCat == activeFilter;
      if (!catMatch) return false;
      return ArabicSearchHelper.matchesTechnician(t, _search.text);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<Technician> items = _filtered;

    return Scaffold(
      body: San3aBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 16, 12),
                child: Row(
                  children: <Widget>[
                    const San3aBackButton(),
                    Expanded(
                      child: Text(
                        AppL10n.tr('All Service'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: Color(0xFF0F2A23)),
                  decoration: InputDecoration(
                    hintText: AppL10n.tr('Search for plumber, electrician...'),
                    hintStyle: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 14,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    suffixIcon: _search.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _search.clear();
                              setState(() {});
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Color(0xFF64748B),
                            ),
                          )
                        : const Icon(
                            Icons.search_rounded,
                            color: Color(0xFF94A3B8),
                          ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // White horizontal filter strip
              Container(
                width: double.infinity,
                color: const Color(0xFFF3F7F5),
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (BuildContext context, int i) {
                      final MapEntry<String, String> f = _filters[i];
                      final bool active = f.key == _selectedFilter;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedFilter = f.key),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: active ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: active
                                  ? AppColors.primary
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Text(
                            AppL10n.tr(f.value),
                            style: TextStyle(
                              color: active
                                  ? Colors.white
                                  : const Color(0xFF64748B),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : items.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                AppL10n.pick(
                                  'No craftsmen match your search.',
                                  'لا يوجد صنايعية مطابقين لبحثك حالياً.',
                                ),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                            itemCount: items.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 14),
                            itemBuilder: (BuildContext context, int i) {
                              final Technician t = items[i];
                              return Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF073123),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Column(
                                  children: <Widget>[
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        const San3aTechAvatar(size: 52),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Row(
                                                children: <Widget>[
                                                  Expanded(
                                                    child: Text(
                                                      AppL10n.tr(t.name),
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                    ),
                                                    child: Text(
                                                      AppL10n.tr(t.profession),
                                                      style: const TextStyle(
                                                        color:
                                                            AppColors.primary,
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Row(
                                                children: <Widget>[
                                                  Text(
                                                    AppL10n.egpAmount(
                                                        t.inspectionFee),
                                                    style: const TextStyle(
                                                      color: AppColors.primary,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                  Text(
                                                    AppL10n.pick(
                                                        ' / hr ', ' / ساعة '),
                                                    style: TextStyle(
                                                      color: Colors.white
                                                          .withValues(
                                                              alpha: 0.72),
                                                      fontSize: 12.5,
                                                    ),
                                                  ),
                                                  const Icon(
                                                    Icons.star_rounded,
                                                    color: AppColors.star,
                                                    size: 16,
                                                  ),
                                                  const SizedBox(width: 2),
                                                  Text(
                                                    '${t.rating.toStringAsFixed(1)} ${AppL10n.reviewsCount(t.reviewCount)}',
                                                    style: TextStyle(
                                                      color: Colors.white
                                                          .withValues(
                                                              alpha: 0.75),
                                                      fontSize: 12.5,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                AppL10n.tr(t.area),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.65),
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Divider(
                                      color:
                                          Colors.white.withValues(alpha: 0.12),
                                      height: 1,
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: <Widget>[
                                        TextButton.icon(
                                          onPressed: () =>
                                              Navigator.of(context).pushNamed(
                                            AppRoutes.technicianDetails,
                                            arguments: t,
                                          ),
                                          icon: const Icon(
                                            Icons.visibility_rounded,
                                            color: Colors.white70,
                                            size: 18,
                                          ),
                                          label: Text(
                                            AppL10n.pick(
                                                'View Profile', 'عرض الملف'),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const Spacer(),
                                        ElevatedButton(
                                          onPressed: () =>
                                              Navigator.of(context).pushNamed(
                                            AppRoutes.createRequest,
                                            arguments: <String, Object?>{
                                              'provider': t.name,
                                              'technician': t,
                                              'fee': t.inspectionFee,
                                            },
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primary,
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 20,
                                              vertical: 10,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                          child: Text(
                                            AppL10n.tr('Book Now'),
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
