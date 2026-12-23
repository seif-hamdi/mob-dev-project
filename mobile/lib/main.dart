import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/database.dart';
import 'data/drift_repository.dart';
import 'data/repository.dart';
import 'data/sample_data.dart';
import 'providers.dart';

Future<void> main() async {
  // Needed before using plugins (database, preferences) ahead of runApp.
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // Browser demo: no database file there, so keep meetings in memory and
  // start with the sample meetings. Phones always use the Drift database.
  final MeetingRepository repo;
  if (kIsWeb) {
    repo = InMemoryMeetingRepository(sampleMeetings(DateTime.now()));
  } else {
    final db = DriftMeetingRepository(AppDatabase());
    await db.markInterruptedAsFailed();
    repo = db;
  }
  runApp(ProviderScope(
    // "Overrides" plug the real implementations into the providers that
    // were declared abstractly in providers.dart.
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      repositoryProvider.overrideWithValue(repo),
    ],
    child: const RemboApp(),
  ));
}
