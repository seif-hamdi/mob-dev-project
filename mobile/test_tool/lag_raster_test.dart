import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rembo/widgets/sketch.dart';

/// Times whole frames of the self-drawing Rembo (record + software raster) while
/// the progress glides from 5 to 44 %. Software raster on this machine is only
/// a RELATIVE measure: the GPU of a phone can only be measured on the phone.
void main() {
  testWidgets('sketch frame time', (t) async {
    final key = GlobalKey();
    final p = ValueNotifier(5.0);
    await t.pumpWidget(MaterialApp(
      home: ValueListenableBuilder(
        valueListenable: p,
        builder: (_, v, __) => Scaffold(
          body: Center(child: RepaintBoundary(key: key, child: SketchRembo(progress: v, width: 270))),
        ),
      ),
    ));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1500)));
    await t.pump(const Duration(milliseconds: 50));
    p.value = 44;
    final times = <double>[];
    for (var i = 0; i < 120; i++) {
      await t.pump(const Duration(milliseconds: 16));
      await t.runAsync(() async {
        final b = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
        final sw = Stopwatch()..start();
        final img = await b.toImage(pixelRatio: 3);
        await img.toByteData(format: ui.ImageByteFormat.rawRgba);
        times.add(sw.elapsedMicroseconds / 1000);
        if (i == 100) {
          final bd = await img.toByteData(format: ui.ImageByteFormat.png);
          // ignore: avoid_print
          print('PNGLEN ${bd!.lengthInBytes}');
        }
        img.dispose();
      });
    }
    times.sort();
    double avg(List<double> l) => l.reduce((a, b) => a + b) / l.length;
    // ignore: avoid_print
    print('FRAME mean ${avg(times).toStringAsFixed(1)} ms, median ${times[times.length ~/ 2].toStringAsFixed(1)}, p95 ${times[(times.length * .95).floor()].toStringAsFixed(1)}, max ${times.last.toStringAsFixed(1)}');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
