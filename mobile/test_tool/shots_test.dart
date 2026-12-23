import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rembo/app.dart';
import 'package:rembo/data/repository.dart';
import 'package:rembo/data/sample_data.dart';
import 'package:rembo/providers.dart';
import 'package:rembo/router.dart';

Future<void> loadFont(String family, String asset) async {
  final l = FontLoader(family)..addFont(rootBundle.load(asset));
  await l.load();
}

void main() {
  final key = GlobalKey();
  testWidgets('shots', (tester) async {
    await loadFont('Archivo', 'assets/fonts/Archivo.ttf');
    await loadFont('Michroma', 'assets/fonts/Michroma-Regular.ttf');
    await loadFont('SpecialElite', 'assets/fonts/SpecialElite-Regular.ttf');
    await loadFont('MaterialIcons', 'fonts/MaterialIcons-Regular.otf');
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    final out = Platform.environment['SHOTS'] ?? '/tmp/shots';
    Directory(out).createSync(recursive: true);

    Future<void> shot(String name) async {
      await tester.pump(const Duration(milliseconds: 700));
      await tester.runAsync(() async {
        final b = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
        final img = await b.toImage(pixelRatio: 1);
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$out/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
      });
    }

    for (final dark in [false, true]) {
      final repo = InMemoryMeetingRepository(sampleMeetings(DateTime.now()));
      router.go('/');
      await tester.pumpWidget(ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(repo)],
        child: RepaintBoundary(
          key: key,
          child: MediaQuery(
            data: MediaQueryData(
              size: const Size(390, 844),
              platformBrightness: dark ? Brightness.dark : Brightness.light,
              padding: const EdgeInsets.only(top: 47, bottom: 34),
            ),
            child: const RemboApp(),
          ),
        ),
      ));
      await tester.pump(const Duration(seconds: 1));
      final s = dark ? 'dark' : 'light';
      await shot('$s-1-meetings');
      router.go('/tasks');
      await tester.pump(const Duration(milliseconds: 300));
      await shot('$s-2-tasks');
      router.go('/meeting/client');
      await tester.pump(const Duration(milliseconds: 300));
      await shot('$s-3-sideA');
      await tester.tap(find.text('Transcript'));
      await tester.pump(const Duration(milliseconds: 900));
      await shot('$s-4-sideB');
      router.go('/report/client');
      await tester.pump(const Duration(milliseconds: 300));
      await shot('$s-5-report');
      await tester.pump(const Duration(seconds: 1));
    }
  });
}
