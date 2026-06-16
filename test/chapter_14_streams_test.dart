import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ufc_app/data/local/local_saved_repository.dart';
import 'package:ufc_app/data/local/ufc_database.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/state/preferences_controller.dart';
import 'package:ufc_app/state/saved_items_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Chapter 14 recent searches stream emits updates', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = await PreferencesController.bootstrap();
    addTearDown(controller.dispose);

    final emitted = controller.recentSearchesStream.firstWhere(
      (items) => items.contains('Chimaev'),
    );

    await controller.addRecentSearch('Chimaev');

    expect(await emitted, contains('Chimaev'));
  });

  test('Chapter 14 saved reminders stream emits updates', () async {
    final database = UfcDatabase.memory();
    final controller = await SavedItemsController.bootstrap(
      repository: LocalSavedRepository(database),
    );
    addTearDown(controller.dispose);

    final reminder = SavedReminder(
      id: 'ufc-327-main-card',
      eventSlug: 'ufc-327',
      eventTitle: 'UFC 327',
      reminderType: 'Main card',
      watchMode: 'PPV + UFC Fight Pass',
      notificationWindow: '1h',
      remindAt: DateTime.utc(2026, 4, 11, 22),
      sourceUrl: 'https://www.ufc.com/event/ufc-327',
      createdAt: DateTime.utc(2026, 4, 1, 12),
    );

    final emitted = controller.remindersStream.firstWhere(
      (items) => items.any((item) => item.id == reminder.id),
    );

    await controller.addReminder(reminder);

    expect((await emitted).single.eventSlug, 'ufc-327');
  });
}
