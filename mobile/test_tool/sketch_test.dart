import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rembo/widgets/sketch.dart';

void main() {
  testWidgets('sketch frames', (t) async {
    final key = GlobalKey();
    final p = ValueNotifier(10.0);
    await t.pumpWidget(MaterialApp(
      home: ValueListenableBuilder(
        valueListenable: p,
        builder: (_, v, __) => Scaffold(
          backgroundColor: const Color(0xFFFDFAF3),
          body: Center(child: RepaintBoundary(key: key, child: SketchRembo(progress: v, width: 300))),
        ),
      ),
    ));
    Future<void> wait(int ms) async {
      await t.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
      for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 50)); }
    }
    await wait(1500);
    for (final v in [10.0, 25.0, 60.0, 80.0]) {
      p.value = v;
      await wait(300);
      await t.runAsync(() async {
        final b = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
        final img = await b.toImage(pixelRatio: 1);
        File('/tmp/sk_${v.toInt()}.png').writeAsBytesSync((await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      });
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
