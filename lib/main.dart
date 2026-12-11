import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/content_loader.dart';
import 'data/storage.dart';
import 'services/home_widget_service.dart';
import 'services/reminder_service.dart';
import 'services/sound_service.dart';
import 'state/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final content = await loadContent();
  final storage = PrefsStorage(await SharedPreferences.getInstance());
  final data = await storage.load();
  final ReminderService reminders = LocalReminderService();

  final container = ProviderContainer(
    overrides: [
      contentProvider.overrideWithValue(content),
      storageProvider.overrideWithValue(storage),
      initialDataProvider.overrideWithValue(data),
      reminderServiceProvider.overrideWithValue(reminders),
      soundServiceProvider.overrideWithValue(AudioSoundService()),
      homeWidgetServiceProvider.overrideWithValue(AndroidHomeWidgetService()),
    ],
  );

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const FiaeTrainerApp(),
    ),
  );

  // Erinnerungen bei jedem Start auf den aktuellen Stand bringen. Ein Fehler
  // dabei darf die App nicht am Starten hindern.
  try {
    await container.read(appStoreProvider.notifier).syncReminders();
  } on Object catch (error) {
    debugPrint('Erinnerungen konnten nicht geplant werden: $error');
  }
  // Auch ohne neue Antwort ändert sich der Stand des Widgets von Tag zu Tag.
  await container.read(appStoreProvider.notifier).syncHomeWidget();
}
