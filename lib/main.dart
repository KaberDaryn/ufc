import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:ufc_app/app/app.dart';
import 'package:ufc_app/state/app_session_controller.dart';
import 'package:ufc_app/state/preferences_controller.dart';
import 'package:ufc_app/state/saved_items_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  final sessionController = await AppSessionController.bootstrap();
  final preferencesController = await PreferencesController.bootstrap();
  final savedItemsController = await SavedItemsController.bootstrap();

  runApp(
    UfcApp(
      sessionController: sessionController,
      preferencesController: preferencesController,
      savedItemsController: savedItemsController,
    ),
  );
}
