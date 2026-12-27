import 'package:flutter/widgets.dart' show Navigator, Scrollable;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rembo/app.dart';
import 'package:rembo/data/analysis_service.dart';
import 'package:rembo/data/models.dart';
import 'package:rembo/data/repository.dart';
import 'package:rembo/data/sample_data.dart';
import 'package:rembo/features/recording/recording_screen.dart';
import 'package:rembo/providers.dart';
import 'package:rembo/router.dart';
import 'package:rembo/widgets/common.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<InMemoryMeetingRepository> boot(WidgetTester t, {bool samples = true}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final repo = InMemoryMeetingRepository(samples ? sampleMeetings(DateTime.now()) : []);
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  router.go('/');
  await t.pumpWidget(ProviderScope(
    overrides: [
      repositoryProvider.overrideWithValue(repo),
      sharedPreferencesProvider.overrideWithValue(prefs),
      analysisServiceProvider.overrideWithValue(FakeAnalysisService(repo, tick: const Duration(milliseconds: 1))),
    ],
    child: const RemboApp(),
  ));
  await t.pump(const Duration(milliseconds: 300));
  return repo;
}

/// Tests draw text with a boxy test font unless we load the real ones.
Future<void> loadFonts() async {
  for (final (family, file) in [
    ('Archivo', 'Archivo.ttf'),
    ('Michroma', 'Michroma-Regular.ttf'),
    ('SpecialElite', 'SpecialElite-Regular.ttf'),
  ]) {
    final l = FontLoader(family)..addFont(rootBundle.load('assets/fonts/$file'));
    await l.load();
  }
}

void main() {
  setUpAll(loadFonts);
  testWidgets('a stopped recording waits for review and a connected server', (t) async {
    final repo = await boot(t, samples: false);
    await t.tap(find.text('Import a meeting'));
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('Record a meeting'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    Navigator.of(t.element(find.byType(RecordingScreen))).pop('meeting.m4a');
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Meeting name'), findsOneWidget);
    expect(find.text('Cassette colour'), findsOneWidget);
    expect(find.textContaining('Results in:'), findsOneWidget);
    final submit = find.widgetWithText(PrimaryButton, 'Transcribe and summarise');
    expect(t.widget<PrimaryButton>(submit).onTap, isNull);
    expect(await repo.isEmpty(), isTrue);
    final container = ProviderScope.containerOf(t.element(find.byType(RemboApp)));
    await container.read(serverUrlProvider.notifier).set('http://localhost:8001');
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(t.widget<PrimaryButton>(submit).onTap, isNotNull);
    await t.ensureVisible(find.text('Transcribe and summarise'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('Transcribe and summarise'));
    await t.pump();
    expect((await repo.watchAll().first).single.audioPath, 'meeting.m4a');
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 500));
  });

  testWidgets('meetings list shows the latest meeting and its stats', (t) async {
    await boot(t);
    expect(find.text('Client call: launch dates'), findsOneWidget);
    expect(find.text('decisions'), findsOneWidget);
    expect(find.text('open tasks'), findsOneWidget);
    expect(find.text('Last week'), findsOneWidget);
  });

  testWidgets('empty app shows Rembo and can load sample meetings', (t) async {
    await boot(t, samples: false);
    expect(find.text('No meetings yet'), findsOneWidget);
    await t.tap(find.text('Or try with sample meetings'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('No meetings yet'), findsNothing);
    expect(find.text('Client call: launch dates'), findsOneWidget);
  });

  testWidgets('ticking a task on the Tasks tab saves it', (t) async {
    final repo = await boot(t);
    await t.tap(find.text('Tasks'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('7 open'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Send the updated planning to the client'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('6 open'), findsOneWidget);
    expect((await repo.watch('client').first)!.tasks.first.done, isTrue);
  });

  testWidgets('filtering tasks by person', (t) async {
    await boot(t);
    await t.tap(find.text('Tasks'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('Karim'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('2 open', findRichText: true), findsOneWidget);
  });

  testWidgets('opening a meeting and flipping to the transcript', (t) async {
    await boot(t);
    await t.tap(find.text('Client call: launch dates'));
    await t.pump(const Duration(milliseconds: 500));
    await t.scrollUntilVisible(find.text('Decisions'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Decisions'), findsOneWidget);
    await t.tap(find.text('Transcript'));
    await t.pump(const Duration(milliseconds: 900));
    expect(find.text('Can we still make the first week of January?'), findsOneWidget);
    expect(find.text('14:05'), findsWidgets);
  });

  testWidgets('an import shows as processing, then becomes a finished meeting', (t) async {
    final repo = await boot(t);
    final container = ProviderScope.containerOf(t.element(find.byType(RemboApp)));
    final id = await container.read(meetingActionsProvider).startImport(const ImportRequest(
        kind: ImportKind.transcript,
        path: '/tmp/x.txt',
        fileName: 'x.txt',
        name: 'Sprint planning',
        cassette: Cassette.graphite));
    await t.pump(const Duration(milliseconds: 5));
    final during = (await repo.watch(id).first)!;
    expect(during.status, MeetingStatus.processing);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
    await t.pump(const Duration(milliseconds: 300));
    final after = (await repo.watch(id).first)!;
    expect(after.status, MeetingStatus.done);
    expect(after.title, 'Sprint planning'); // the name the person chose is kept
    expect(after.tasks, isNotEmpty);
  });

  testWidgets('back on a meeting opened by a link (nothing behind it) goes to the shelf', (t) async {
    final repo = await boot(t);
    final id = sampleMeetings(DateTime.now()).first.id;
    expect(await repo.watch(id).first, isNotNull);
    // Like arriving from the processing screen: the route stack is only the meeting.
    router.go('/meeting/$id');
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    await t.tap(find.byIcon(Icons.arrow_back_rounded));
    await t.pump(const Duration(milliseconds: 600));
    expect(router.state.uri.path, '/');
  });

  testWidgets('Open meeting after an analysis leaves the shelf underneath, so both Back buttons work', (t) async {
    await boot(t);
    final id = sampleMeetings(DateTime.now()).first.id;
    router.push('/processing/$id'); // a finished meeting: the screen offers "Open meeting"
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    await t.tap(find.text('Open meeting'));
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(router.state.uri.path, '/meeting/$id');
    expect(router.canPop(), isTrue);
    // the button at the top left
    await t.tap(find.byIcon(Icons.arrow_back_rounded));
    await t.pump(const Duration(milliseconds: 700));
    expect(router.state.uri.path, '/');
    // and Android's own back button
    router.push('/meeting/$id');
    await t.pump(const Duration(milliseconds: 700));
    expect(await t.binding.handlePopRoute(), isTrue);
    await t.pump(const Duration(milliseconds: 700));
    expect(router.state.uri.path, '/');
  });
}
