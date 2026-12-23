import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rembo/app.dart';
import 'package:rembo/data/repository.dart';
import 'package:rembo/data/models.dart';
import 'package:rembo/providers.dart';
import 'package:rembo/router.dart';

Future<void> loadFont(String family, String asset) async {
  final l = FontLoader(family)..addFont(rootBundle.load(asset));
  await l.load();
}

void main() {
  final key = GlobalKey();
  testWidgets('report in Arabic', (tester) async {
    await loadFont('Archivo', 'assets/fonts/Archivo.ttf');
    await loadFont('NotoSansArabic', 'assets/fonts/NotoSansArabic-Regular.ttf');
    await loadFont('Michroma', 'assets/fonts/Michroma-Regular.ttf');
    await loadFont('SpecialElite', 'assets/fonts/SpecialElite-Regular.ttf');
    await loadFont('MaterialIcons', 'fonts/MaterialIcons-Regular.otf');
    tester.view.physicalSize = const Size(1170, 4500);
    tester.view.devicePixelRatio = 3;
    final out = Platform.environment['SHOTS'] ?? '/tmp/shots';
    Directory(out).createSync(recursive: true);
    final m = Meeting(
      id: 'ar',
      title: 'اجتماع الإطلاق',
      date: DateTime(2026, 12, 23),
      durationSec: 600,
      cassette: Cassette.teal,
      summary: 'ناقش الفريق موعد الإطلاق وقرر تأجيله إلى الثاني عشر من يناير بعد اختبار نظام الدفع.',
      language: 'ar',
      minutes: '# x',
      decisions: const [Decision('تأجيل النسخة التجريبية إلى 12 يناير', start: 60)],
      tasks: const [TaskItem(text: 'إرسال الجدول المحدث إلى العميل', owner: 'أميرة', due: 'غداً', start: 90)],
      transcript: const [Segment(30, 'هل يمكننا إطلاق النسخة في الأسبوع الأول؟')],
    );
    final fr = Meeting(
      id: 'fr',
      title: 'Point bêta et paiement',
      date: DateTime(2026, 12, 23),
      durationSec: 1512,
      cassette: Cassette.teal,
      summary: 'L’équipe a fait le point sur la bêta. Le système de paiement n’est pas assez stable : la bêta est repoussée au 12 janvier.',
      language: 'fr',
      participants: const ['Amira', 'Karim', 'Sami'],
      decisions: const [
        Decision('Repousser la bêta au 12 janvier', start: 240, quote: 'on repousse la bêta au 12 janvier'),
        Decision('Geler les nouvelles fonctions jusqu’à la bêta', start: 700),
      ],
      tasks: const [
        TaskItem(text: 'Envoyer le planning mis à jour au client', owner: 'Amira', due: 'demain', start: 400),
        TaskItem(text: 'Corriger le timeout du paiement', start: 900),
        TaskItem(text: 'Préparer la démo', owner: 'Sami', done: true, start: 1300),
      ],
      transcript: const [Segment(30, 'Bonjour à tous, on commence par la bêta.'), Segment(240, 'On repousse la bêta au 12 janvier.')],
    );
    final repo = InMemoryMeetingRepository([m, fr]);
    router.go('/report/${Platform.environment['MID'] ?? 'ar'}');
    await tester.pumpWidget(ProviderScope(
      overrides: [repositoryProvider.overrideWithValue(repo)],
      child: RepaintBoundary(
        key: key,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(390, 1500), padding: EdgeInsets.only(top: 47, bottom: 34)),
          child: const RemboApp(),
        ),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    // Decode the logo for real: images load asynchronously and a plain pump never waits for them.
    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(Image).first);
      await precacheImage(const AssetImage('assets/img/rembo-pdf.png'), ctx);
    });
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(Image), findsWidgets);
    await tester.runAsync(() async {
      final b = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
      final img = await b.toImage(pixelRatio: 1);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$out/report-${Platform.environment['MID'] ?? 'ar'}.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  });
}
