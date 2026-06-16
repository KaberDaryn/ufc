import 'package:flutter/foundation.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/repositories/network_ufc_repository.dart';
import 'package:ufc_app/network/api_result.dart';

enum EventScheduleFilter { all, upcoming, past }

extension EventScheduleFilterX on EventScheduleFilter {
  String get label => switch (this) {
    EventScheduleFilter.all => 'All',
    EventScheduleFilter.upcoming => 'Upcoming',
    EventScheduleFilter.past => 'Past',
  };
}

class NetworkEventsState {
  const NetworkEventsState({
    required this.events,
    required this.isLoading,
    required this.isRefreshing,
    required this.filter,
    this.errorMessage,
  });

  factory NetworkEventsState.initial() {
    return const NetworkEventsState(
      events: <Event>[],
      isLoading: true,
      isRefreshing: false,
      filter: EventScheduleFilter.upcoming,
    );
  }

  final List<Event> events;
  final bool isLoading;
  final bool isRefreshing;
  final EventScheduleFilter filter;
  final String? errorMessage;

  bool get hasError => errorMessage != null && errorMessage!.isNotEmpty;

  List<Event> get visibleEvents {
    final now = DateTime.now().toUtc();
    return events.where((event) {
      return switch (filter) {
        EventScheduleFilter.all => true,
        EventScheduleFilter.upcoming => event.date.isAfter(now),
        EventScheduleFilter.past => event.date.isBefore(now),
      };
    }).toList(growable: false)
      ..sort((a, b) {
        final aFuture = a.date.isAfter(now);
        final bFuture = b.date.isAfter(now);
        if (aFuture != bFuture) {
          return aFuture ? -1 : 1;
        }
        return a.date.compareTo(b.date);
      });
  }

  NetworkEventsState copyWith({
    List<Event>? events,
    bool? isLoading,
    bool? isRefreshing,
    EventScheduleFilter? filter,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NetworkEventsState(
      events: events ?? this.events,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      filter: filter ?? this.filter,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class NetworkEventsController extends ChangeNotifier {
  NetworkEventsController(this._repository) {
    Future<void>.microtask(loadEvents);
  }

  final NetworkUfcRepository _repository;
  NetworkEventsState _state = NetworkEventsState.initial();
  bool _isDisposed = false;

  NetworkEventsState get state => _state;

  Future<void> loadEvents({bool simulateFailure = false}) async {
    _state = _state.copyWith(
      isLoading: true,
      isRefreshing: false,
      clearError: true,
    );
    notifyListeners();

    try {
      final result = await _repository.fetchNetworkEvents(
        simulateFailure: simulateFailure,
      );
      if (_isDisposed) {
        return;
      }

      _state = switch (result) {
        ApiSuccess<List<Event>>(:final data) => _state.copyWith(
          events: data,
          isLoading: false,
          clearError: true,
        ),
        ApiFailure<List<Event>>(:final message) => _state.copyWith(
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
        errorMessage: 'Unexpected events error: $error',
      );
    }
    notifyListeners();
  }

  Future<void> refreshEvents() async {
    _state = _state.copyWith(isRefreshing: true, clearError: true);
    notifyListeners();

    try {
      final result = await _repository.fetchNetworkEvents();
      if (_isDisposed) {
        return;
      }
      _state = switch (result) {
        ApiSuccess<List<Event>>(:final data) => _state.copyWith(
          events: data,
          isRefreshing: false,
          clearError: true,
        ),
        ApiFailure<List<Event>>(:final message) => _state.copyWith(
          isRefreshing: false,
          errorMessage: message,
        ),
      };
    } on Object catch (error) {
      if (_isDisposed) {
        return;
      }
      _state = _state.copyWith(
        isRefreshing: false,
        errorMessage: 'Unexpected refresh error: $error',
      );
    }
    notifyListeners();
  }

  void setFilter(EventScheduleFilter filter) {
    if (_state.filter == filter) {
      return;
    }
    _state = _state.copyWith(filter: filter);
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
