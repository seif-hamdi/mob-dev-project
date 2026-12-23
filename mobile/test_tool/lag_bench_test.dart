import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

/// Micro-benchmark of the work the self-drawing Rembo did on EVERY frame
/// (build 141 paths, measure them, cut them) against doing the measuring once.
/// It measures engine path work on this machine only; rendering on a phone
/// GPU can only be measured on the phone.
void main() {
  test('sketch path work per frame', () {
    final json = jsonDecode(File('assets/rembo/strokes.json').readAsStringSync()) as List;
    final strokes = [
      for (final s in json) [for (final p in s as List) ui.Offset((p[0] as num).toDouble(), (p[1] as num).toDouble())],
    ];
    const u = .27;
    double perFrame(void Function() f, int n) {
      f(); // warm up
      final sw = Stopwatch()..start();
      for (var i = 0; i < n; i++) {
        f();
      }
      return sw.elapsedMicroseconds / n / 1000;
    }

    // old: every frame
    final old = perFrame(() {
      final total = strokes.length;
      for (var i = 0; i < total; i++) {
        final f = (.5 * (total + 26) - i) / 26;
        if (f <= 0) continue;
        final path = ui.Path()..moveTo(strokes[i][0].dx * u, strokes[i][0].dy * u);
        for (final pt in strokes[i].skip(1)) {
          path.lineTo(pt.dx * u, pt.dy * u);
        }
        path.close();
        final m = path.computeMetrics().first;
        m.extractPath(0, m.length * (f > 1 ? 1 : f));
      }
    }, 200);

    // new: paths and metrics built once, only the cut is per frame
    final built = <ui.Path>[];
    final metrics = <ui.PathMetric>[];
    for (final s in strokes) {
      final path = ui.Path()..moveTo(s[0].dx, s[0].dy);
      for (final pt in s.skip(1)) {
        path.lineTo(pt.dx, pt.dy);
      }
      path.close();
      built.add(path);
      metrics.add(path.computeMetrics().first);
    }
    final fresh = perFrame(() {
      final total = built.length;
      for (var i = 0; i < total; i++) {
        final f = (.5 * (total + 26) - i) / 26;
        if (f <= 0) continue;
        metrics[i].extractPath(0, metrics[i].length * (f > 1 ? 1 : f));
      }
    }, 200);
    // ignore: avoid_print
    print('old per frame: ${old.toStringAsFixed(2)} ms, cached metrics: ${fresh.toStringAsFixed(2)} ms');
  });
}
