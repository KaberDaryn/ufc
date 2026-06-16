import 'package:flutter/foundation.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/repositories/network_ufc_repository.dart';
import 'package:ufc_app/network/api_result.dart';

class NetworkFightersState {
  const NetworkFightersState({
    required this.fighters,
    required this.isLoading,
    required this.query,
    this.errorMessage,
  });

  factory NetworkFightersState.initial() {
    return const NetworkFightersState(
      fighters: <Athlete>[],
      isLoading: true,
      query: '',
    );
  }

  final List<Athlete> fighters;
  final bool isLoading;
  final String query;
  final String? errorMessage;

  bool get hasError => errorMessage != null && errorMessage!.isNotEmpty;

  List<Athlete> filtered(SearchFilters filters) {
    final normalizedQuery = (filters.query.isNotEmpty ? filters.query : query)
        .trim()
        .toLowerCase();
    return fighters.where((athlete) {
      final matchesQuery =
          normalizedQuery.isEmpty ||
          athlete.name.toLowerCase().contains(normalizedQuery) ||
          athlete.division.toLowerCase().contains(normalizedQuery) ||
          athlete.style.toLowerCase().contains(normalizedQuery) ||
          (athlete.nickname?.toLowerCase().contains(normalizedQuery) ?? false);
      final matchesStatus =
          filters.status == null ||
          athlete.status.toLowerCase() == filters.status!.toLowerCase();
      final matchesDivision =
          filters.division == null ||
          athlete.division.toLowerCase() == filters.division!.toLowerCase();
      final matchesStyle =
          filters.style == null ||
          athlete.style.toLowerCase() == filters.style!.toLowerCase();
      return matchesQuery && matchesStatus && matchesDivision && matchesStyle;
    }).toList(growable: false);
  }

  NetworkFightersState copyWith({
    List<Athlete>? fighters,
    bool? isLoading,
    String? query,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NetworkFightersState(
      fighters: fighters ?? this.fighters,
      isLoading: isLoading ?? this.isLoading,
      query: query ?? this.query,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class NetworkFightersController extends ChangeNotifier {
  NetworkFightersController(this._repository) {
    Future<void>.microtask(loadFighters);
  }

  final NetworkUfcRepository _repository;
  NetworkFightersState _state = NetworkFightersState.initial();
  bool _isDisposed = false;

  NetworkFightersState get state => _state;

  Future<void> loadFighters({bool simulateFailure = false}) async {
    _state = _state.copyWith(isLoading: true, clearError: true);
    notifyListeners();

    try {
      final result = await _repository.fetchNetworkFighters(
        simulateFailure: simulateFailure,
      );
      if (_isDisposed) {
        return;
      }
      _state = switch (result) {
        ApiSuccess<List<Athlete>>(:final data) => _state.copyWith(
          fighters: data,
          isLoading: false,
          clearError: true,
        ),
        ApiFailure<List<Athlete>>(:final message) => _state.copyWith(
          isLoading: false,
          errorMessage: message,
        ),
      };
    } on Object catch (error) {
      if (_isDisposed) {
        return;
      }
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Unexpected fighters error: $error',
      );
    }
    notifyListeners();
  }

  Future<void> refreshFighters() => loadFighters();

  void setSearchQuery(String query) {
    if (_state.query == query) {
      return;
    }
    _state = _state.copyWith(query: query, clearError: true);
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
