import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rembo/widgets/sketch.dart';

/// The drawing must keep changing while the reported progress does not move
/// (the server can sit at 2 % for a long time during upload or queue).
void main() {
  testWidgets('drawing keeps changing while progress is held at 2 %', (t) async {
    final key = GlobalKey();
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(child: RepaintBoundary(key: key, child: const SketchRembo(progress: 2, width: 270))),
      ),
    ));
    Future<Uint8List> shot() async => (await t.runAsync(() async {
          final b = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
          final img = await b.toImage(pixelRatio: 1);
          final bd = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
          img.dispose();
          return bd!.buffer.asUint8List();
        }))!;

    int diff(Uint8List a, Uint8List b) {
      var n = 0;
      for (var i = 0; i < a.length; i++) {
        if (a[i] != b[i]) n++;
      }
      return n;
    }

    // advance the clock in 100 ms steps, then compare pictures 5 s, 30 s, 120 s apart
    Future<void> wait(int seconds) async {
      for (var i = 0; i < seconds * 10; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    // the images load in real time: wait until something is drawn
    for (var i = 0; i < 40; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
      await t.pump(const Duration(milliseconds: 100));
      if ((await shot()).any((x) => x != 0)) break;
    }
    await wait(2);
    final a = await shot();
    // ignore: avoid_print
    expect(a.any((x) => x != 0), isTrue, reason: 'something is drawn at 2 %');
    await wait(5);
    final b = await shot();
    await wait(30);
    final c = await shot();
    await wait(120);
    final d = await shot();
    expect(diff(a, b), greaterThan(0), reason: 'changes after 5 s at 2 %');
    expect(diff(b, c), greaterThan(0), reason: 'changes after 30 s at 2 %');
    expect(diff(c, d), greaterThan(0), reason: 'still changes after 2 minutes at 2 %');
    // and two shots a fraction of a second apart differ too (the pencil wobbles)
    final e = await shot();
    await t.pump(const Duration(milliseconds: 120));
    final f = await shot();
    expect(diff(e, f), greaterThan(0), reason: 'moves from frame to frame');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
