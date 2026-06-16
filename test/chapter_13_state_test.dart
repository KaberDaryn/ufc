import 'package:flutter_test/flutter_test.dart';
import 'package:ufc_app/data/repositories/network_ufc_repository.dart';
import 'package:ufc_app/state/network_events_controller.dart';
import 'package:ufc_app/state/network_fighters_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Chapter 13 EventsController moves from loading to data state', () async {
    final repository = NetworkUfcRepository();
    addTearDown(repository.dispose);
    final controller = NetworkEventsController(repository);
    addTearDown(controller.dispose);

    await controller.loadEvents();

    expect(controller.state.isLoading, isFalse);
    expect(controller.state.hasError, isFalse);
    expect(controller.state.events, isNotEmpty);

    controller.setFilter(EventScheduleFilter.all);
    expect(controller.state.filter, EventScheduleFilter.all);
  });

  test('Chapter 13 FightersController updates search query state', () async {
    final repository = NetworkUfcRepository();
    addTearDown(repository.dispose);
    final controller = NetworkFightersController(repository);
    addTearDown(controller.dispose);

    await controller.loadFighters();
    controller.setSearchQuery('Alex');

    expect(controller.state.isLoading, isFalse);
    expect(controller.state.hasError, isFalse);
    expect(controller.state.fighters, isNotEmpty);
    expect(controller.state.query, 'Alex');
  });
}
