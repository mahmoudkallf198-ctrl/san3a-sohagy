import 'package:flutter/foundation.dart';

import '../core/localization/search_helpers.dart';
import '../data/models/home_data.dart';
import '../data/models/service_category.dart';
import '../data/models/technician.dart';
import '../data/repositories/home_repository.dart';

enum SearchStatus { loading, ready, error }

class TechnicianSearchController extends ChangeNotifier {
  TechnicianSearchController(this._repository);

  final HomeRepository _repository;

  SearchStatus _status = SearchStatus.loading;
  HomeData? _data;
  String _query = '';
  String? _categoryId;
  bool _disposed = false;

  SearchStatus get status => _status;
  List<ServiceCategory> get categories =>
      _data?.categories ?? const <ServiceCategory>[];
  String get query => _query;
  String? get categoryId => _categoryId;
  bool get hasCriteria => _query.isNotEmpty || _categoryId != null;

  List<Technician> get results {
    if (!hasCriteria) return const <Technician>[];
    final String? catFilter = _categoryId?.toLowerCase() == 'ac'
        ? 'ac_repair'
        : _categoryId?.toLowerCase();

    final List<Technician> found = <Technician>[
      for (final Technician t in _data?.technicians ?? const <Technician>[])
        if ((catFilter == null ||
                (t.categoryId.toLowerCase() == 'ac'
                        ? 'ac_repair'
                        : t.categoryId.toLowerCase()) ==
                    catFilter) &&
            ArabicSearchHelper.matchesTechnician(t, _query))
          t,
    ];
    found.sort((Technician a, Technician b) => b.rating.compareTo(a.rating));
    return found;
  }

  Future<void> load() async {
    _status = SearchStatus.loading;
    _notify();
    try {
      _data = await _repository.fetchHome();
      _status = SearchStatus.ready;
    } on Exception {
      _status = SearchStatus.error;
    }
    _notify();
  }

  void setQuery(String value) {
    _query = value.trim();
    _notify();
  }

  void toggleCategory(String id) {
    _categoryId = _categoryId == id ? null : id;
    _notify();
  }

  void clear() {
    _query = '';
    _categoryId = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
