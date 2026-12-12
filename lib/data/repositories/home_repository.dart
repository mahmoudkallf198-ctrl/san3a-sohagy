import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/network/token_storage.dart';
import '../mock/mock_home_data.dart';
import '../models/account_models.dart';
import '../models/home_data.dart';
import '../models/offer.dart';
import '../models/service_category.dart';
import '../models/service_item.dart';
import '../models/technician.dart';

/// Contract the UI depends on; an API implementation can replace MockHomeRepository.
abstract interface class HomeRepository {
  Future<HomeData> fetchHome();

  Technician? findTechnicianById(String id);
}

class ApiHomeRepository implements HomeRepository {
  ApiHomeRepository._();

  static final ApiHomeRepository instance = ApiHomeRepository._();

  final ApiClient _api = ApiClient.instance;
  final List<Technician> _cachedTechnicians = <Technician>[];
  List<ServiceCategory> _cachedCategories = <ServiceCategory>[];

  List<ServiceCategory> get cachedCategories =>
      List<ServiceCategory>.unmodifiable(_cachedCategories);

  int? resolveScId(String categorySlugOrId) {
    final int? parsed = int.tryParse(categorySlugOrId);
    if (parsed != null) return parsed;
    final String normalized = categorySlugOrId.toLowerCase();
    for (final ServiceCategory c in _cachedCategories) {
      if (c.id.toLowerCase() == normalized ||
          c.slug?.toLowerCase() == normalized ||
          (normalized == 'ac' && c.slug == 'ac_repair')) {
        return c.scId;
      }
    }
    return switch (normalized) {
      'plumbing' => 1,
      'electrical' => 2,
      'carpentry' => 3,
      'painting' => 4,
      'ac' || 'ac_repair' => 5,
      'cleaning' => 6,
      _ => null,
    };
  }

  @override
  Future<HomeData> fetchHome() async {
    final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
      fetchCategories(),
      fetchProviders(sort: 'top_rated', limit: 200),
      _tryFetchDefaultLocation(),
    ]);

    final List<ServiceCategory> categories =
        results[0] as List<ServiceCategory>;
    final List<Technician> technicians = results[1] as List<Technician>;
    final String location = results[2] as String;

    _cachedCategories = categories;
    _cachedTechnicians
      ..clear()
      ..addAll(technicians);

    final List<Offer> offers = categories
        .take(3)
        .map(
          (ServiceCategory c) => Offer(
            id: 'cat_${c.id}',
            title: c.name,
            subtitle: c.description ?? 'Verified local specialists',
            icon: c.icon,
            categoryId: c.id,
          ),
        )
        .toList();

    return HomeData(
      location: location,
      categories: categories,
      offers: offers,
      technicians: technicians,
    );
  }

  Future<String> _tryFetchDefaultLocation() async {
    final String? token = await TokenStorage.instance.getAccessToken();
    if (token == null || token.isEmpty) return 'El-Mahmoudeya, Beheira';
    try {
      final res = await _api.get('/addresses');
      final List<Map<String, dynamic>> rows = ApiClient.extractList(res);
      if (rows.isNotEmpty) {
        final SavedAddress addr = SavedAddress.fromJson(rows.first);
        return addr.displaySummary.isNotEmpty
            ? addr.displaySummary
            : 'El-Mahmoudeya, Beheira';
      }
    } catch (_) {
      // Ignore address fetch failure on home load.
    }
    return 'El-Mahmoudeya, Beheira';
  }

  Future<List<ServiceCategory>> fetchCategories() async {
    final res = await _api.get('/categories');
    final List<Map<String, dynamic>> rows = ApiClient.extractList(res);
    final List<ServiceCategory> list = rows
        .map((Map<String, dynamic> r) => ServiceCategory.fromJson(r))
        .toList();
    _cachedCategories = list;
    return list;
  }

  Future<List<HomeService>> fetchServices({int? scId, String? search}) async {
    final res = await _api.get(
      '/services',
      queryParameters: <String, dynamic>{
        if (scId != null) 'sc_id': scId,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );
    final List<Map<String, dynamic>> rows = ApiClient.extractList(res);
    return rows.map((Map<String, dynamic> r) => HomeService.fromJson(r)).toList();
  }

  Future<List<Technician>> fetchProviders({
    String? categorySlug,
    int? scId,
    int? seId,
    String? search,
    double? lat,
    double? lng,
    String sort = 'top_rated',
    int page = 1,
    int limit = 20,
  }) async {
    final int? resolvedScId =
        scId ?? (categorySlug != null ? resolveScId(categorySlug) : null);
    final res = await _api.get(
      '/providers',
      queryParameters: <String, dynamic>{
        if (resolvedScId != null) 'sc_id': resolvedScId,
        if (seId != null) 'se_id': seId,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        'sort': sort,
        'page': page,
        'limit': limit,
      },
    );
    final List<Map<String, dynamic>> rows = ApiClient.extractList(res);
    final List<Technician> list = rows
        .map(
          (Map<String, dynamic> r) => Technician.fromJson(
            r,
            fallbackCategoryId: categorySlug,
          ),
        )
        .toList();
    for (final Technician t in list) {
      final int idx = _cachedTechnicians.indexWhere((Technician c) => c.id == t.id);
      if (idx == -1) {
        _cachedTechnicians.add(t);
      } else {
        _cachedTechnicians[idx] = t;
      }
    }
    return list;
  }

  Future<Technician> fetchProviderDetails(int srId) async {
    final res = await _api.get('/providers/$srId');
    final Map<String, dynamic> data = ApiClient.extractMap(res);
    return Technician.fromJson(data);
  }

  Future<ProviderReviewsPage> fetchProviderReviews(
    int srId, {
    int? rating,
    int page = 1,
    int limit = 20,
  }) async {
    final res = await _api.get(
      '/providers/$srId/reviews',
      queryParameters: <String, dynamic>{
        if (rating != null) 'rating': rating,
        'page': page,
        'limit': limit,
      },
    );
    final Map<String, dynamic> data = ApiClient.extractMap(res);
    final Map<String, dynamic> summary = data['summary'] is Map
        ? Map<String, dynamic>.from(data['summary'] as Map)
        : <String, dynamic>{};
    final List<dynamic> rawReviews =
        data['reviews'] as List<dynamic>? ?? <dynamic>[];
    return ProviderReviewsPage(
      avgRating:
          double.tryParse((summary['avg_rating'] ?? '0').toString()) ?? 0.0,
      totalReviews: (summary['total_reviews'] as num?)?.toInt() ?? 0,
      reviews: rawReviews
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (Map<dynamic, dynamic> r) =>
                ProviderReview.fromJson(Map<String, dynamic>.from(r)),
          )
          .toList(),
    );
  }

  @override
  Technician? findTechnicianById(String id) {
    for (final Technician tech in _cachedTechnicians) {
      if (tech.id == id) return tech;
    }
    return null;
  }
}

class ProviderReviewsPage {
  const ProviderReviewsPage({
    required this.avgRating,
    required this.totalReviews,
    required this.reviews,
  });

  final double avgRating;
  final int totalReviews;
  final List<ProviderReview> reviews;
}

class MockHomeRepository implements HomeRepository {
  const MockHomeRepository({this.delay = const Duration(milliseconds: 500)});

  final Duration delay;

  @override
  Future<HomeData> fetchHome() =>
      Future<HomeData>.delayed(delay, () => MockHomeData.data);

  @override
  Technician? findTechnicianById(String id) {
    for (final Technician tech in MockHomeData.technicians) {
      if (tech.id == id) return tech;
    }
    return null;
  }
}

// Keep material Icons import referenced if needed
typedef UnusedIconRef = Icons;
