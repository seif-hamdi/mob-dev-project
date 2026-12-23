import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rembo/widgets/rembo.dart';

void main() {
  testWidgets('rembo frames', (t) async {
    final key = GlobalKey();
    final mood = ValueNotifier(RemboMood.idle);
    await t.pumpWidget(MaterialApp(
      home: ValueListenableBuilder(
        valueListenable: mood,
        builder: (_, m, __) => Scaffold(
          backgroundColor: const Color(0xFFF5F3EE),
          body: Center(child: RepaintBoundary(key: key, child: RemboView(mood: m, width: 320))),
        ),
      ),
    ));
    Future<void> shot(String n) async {
      await t.runAsync(() async {
        final b = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
        final img = await b.toImage(pixelRatio: 1);
        File('/tmp/rb_$n.png').writeAsBytesSync((await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      });
    }
    Future<void> wait(int ms) async {
      await t.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
      await t.pump(const Duration(milliseconds: 16));
    }
    await wait(1500);
    for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 50)); }
    await shot('idle');
    // tap on an eye
    await t.tapAt(t.getTopLeft(find.byType(RemboView)) + const Offset(320 * .45, 320 * .38));
    for (var i = 0; i < 6; i++) { await wait(100); }
    for (var i = 0; i < 4; i++) { await t.pump(const Duration(milliseconds: 40)); }
    await shot('poke');
    for (var i = 0; i < 40; i++) { await t.pump(const Duration(milliseconds: 50)); }
    // drag
    final g = await t.startGesture(t.getTopLeft(find.byType(RemboView)) + const Offset(150, 200));
    await wait(500);
    for (var i = 0; i < 8; i++) { await g.moveBy(const Offset(14, 0)); await t.pump(const Duration(milliseconds: 16)); }
    await wait(200);
    await shot('spin');
    await g.up();
    mood.value = RemboMood.think;
    for (var i = 0; i < 60; i++) { await t.pump(const Duration(milliseconds: 50)); }
    await wait(1500);
    for (var i = 0; i < 40; i++) { await t.pump(const Duration(milliseconds: 50)); }
    await shot('think');
    mood.value = RemboMood.error;
    await wait(1500);
    for (var i = 0; i < 40; i++) { await t.pump(const Duration(milliseconds: 50)); }
    await shot('error');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
