import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/localization/search_helpers.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/category_visual_theme.dart';
import '../../core/widgets/san3a_tech_avatar.dart';
import '../../data/models/technician.dart';
import '../../data/repositories/home_repository.dart';

/// Category-themed technician list matching Plumbers.png, Electricians.png,
/// Carpenters.png, Painters.png, AC Repair.png, Cleaners.png.
class CategoryTechniciansScreen extends StatefulWidget {
  const CategoryTechniciansScreen({
    super.key,
    required this.categoryId,
  });

  final String categoryId;

  @override
  State<CategoryTechniciansScreen> createState() =>
      _CategoryTechniciansScreenState();
}

class _CategoryTechniciansScreenState extends State<CategoryTechniciansScreen> {
  final TextEditingController _search = TextEditingController();
  List<Technician> _technicians = <Technician>[];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final List<Technician> list = await ApiHomeRepository.instance
          .fetchProviders(categorySlug: widget.categoryId, limit: 200);
      if (!mounted) return;
      setState(() {
        _technicians = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CategoryVisualTheme theme =
        CategoryVisualTheme.fromCategoryId(widget.categoryId);
    final List<Technician> filtered = _technicians
        .where(
          (Technician t) =>
              ArabicSearchHelper.matchesTechnician(t, _search.text),
        )
        .toList();

    return Scaffold(
      backgroundColor: theme.bodyColor,
      body: Column(
        children: <Widget>[
          CategoryThemedHeader(
            theme: theme,
            title: AppL10n.tr(theme.pluralTitle),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                children: <Widget>[
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: Color(0xFF0F2A23)),
                    decoration: InputDecoration(
                      hintText: AppL10n.pick(
                        'Search by name or location...',
                        'ابحث بالاسم أو الموقع...',
                      ),
                      hintStyle: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 14,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: <Widget>[
                          Text(_error!, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _load,
                            child: Text(AppL10n.pick('Retry', 'إعادة المحاولة')),
                          ),
                        ],
                      ),
                    )
                  else if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Text(
                          AppL10n.pick(
                            'No providers available in this category yet.',
                            'لا يوجد فنيون متاحون في هذه الفئة حالياً.',
                          ),
                          style: const TextStyle(
                            color: Color(0xFF475569),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                  else
                    ...filtered.map((Technician t) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF073123),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: <Widget>[
                              const San3aTechAvatar(size: 58),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      AppL10n.tr(t.name),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      AppL10n.isAr
                                          ? '${AppL10n.tr(theme.singularTitle)} • ${AppL10n.tr(t.area)}'
                                          : '${theme.singularTitle} • ${t.area}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: <Widget>[
                                        const Icon(
                                          Icons.star_rounded,
                                          color: AppColors.star,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          t.rating.toStringAsFixed(1),
                                          style: const TextStyle(
                                            color: Color(0xFFFDE047),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          AppL10n.reviewsCount(t.reviewCount),
                                          style: const TextStyle(
                                            color: Colors.white60,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () => Navigator.of(context).pushNamed(
                                  AppRoutes.technicianDetails,
                                  arguments: <String, Object?>{
                                    'technician': t,
                                    'categoryTheme': theme.id,
                                  },
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 11,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  AppL10n.tr('Profile'),
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
