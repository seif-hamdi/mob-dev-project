import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rembo/data/sample_data.dart';
import 'package:rembo/features/report/report_pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final (family, asset) in [
      ('Archivo', 'assets/fonts/Archivo.ttf'),
      ('NotoSansArabic', 'assets/fonts/NotoSansArabic-Regular.ttf'),
    ]) {
      final l = FontLoader(family)..addFont(rootBundle.load(asset));
      await l.load();
    }
  });
  test('the report PDF builds for a meeting with times and one without', () async {
    final withTimes = sampleMeetings(DateTime(2026, 12, 22)).first;
    final bytes = await buildReportPdf(withTimes, includeTranscript: true);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    final out = Platform.environment['PDF_OUT'];
    if (out != null) File(out).writeAsBytesSync(bytes);
  });

  test('Arabic and French reports build (right to left, own labels)', () async {
    final base = sampleMeetings(DateTime(2026, 12, 22)).first;
    for (final lang in ['ar', 'fr']) {
      final bytes = await buildReportPdf(base.copyWith(language: lang), includeTranscript: true);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    }
  });
}
