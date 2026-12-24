import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rembo/widgets/sketch.dart';

/// Kept in its own file: the sketch's images are cached for the whole run, and
/// a cached image does not survive from one widget test to the next.
void main() {
  testWidgets('with reduced motion nothing moves by itself', (t) async {
    final key = GlobalKey();
    await t.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Scaffold(
          body: Center(child: RepaintBoundary(key: key, child: const SketchRembo(progress: 20, width: 270))),
        ),
      ),
    ));
    Future<Uint8List> shot() async => (await t.runAsync(() async {
          final b = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
          final img = await b.toImage(pixelRatio: 1);
          final bd = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
          img.dispose();
          return bd!.buffer.asUint8List();
        }))!;
    for (var i = 0; i < 40; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
      await t.pump(const Duration(milliseconds: 100));
      if ((await shot()).any((x) => x != 0)) break;
    }
    final a = await shot();
    expect(a.any((x) => x != 0), isTrue);
    await t.pump(const Duration(seconds: 20));
    final b = await shot();
    expect(a, equals(b));
  });
}
