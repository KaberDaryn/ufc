import 'package:flutter/foundation.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';

class AppSearchController extends ChangeNotifier {
  SearchFilters _filters = const SearchFilters();
  SearchResults? _results;
  bool _isLoading = false;
  String? _errorMessage;

  SearchFilters get filters => _filters;
  SearchResults? get results => _results;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool _sameFilters(SearchFilters a, SearchFilters b) {
    return a.query == b.query &&
        a.type == b.type &&
        a.status == b.status &&
        a.division == b.division &&
        a.style == b.style;
  }

  Future<void> search(UfcRepository repository, SearchFilters filters) async {
    if (_sameFilters(_filters, filters) && (_results != null || _isLoading)) {
      return;
    }
    _filters = filters;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await repository.search(filters);
      if (!_sameFilters(_filters, filters)) {
        return;
      }
      _results = result;
    } on Object catch (error) {
      if (!_sameFilters(_filters, filters)) {
        return;
      }
      _results = null;
      _errorMessage = 'Search failed: $error';
    } finally {
      if (_sameFilters(_filters, filters)) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void clear() {
    _filters = const SearchFilters();
    _results = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
