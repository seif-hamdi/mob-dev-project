import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rembo/data/models.dart';
import 'package:rembo/features/report/report_pdf.dart';

/// Renders sample reports to PDF files so they can be looked at:
/// PDF_DIR=/tmp/pdfs flutter test test_tool/pdf_shots_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The Arabic report draws its text with Flutter's text engine, which needs the app's fonts.
  setUpAll(() async {
    for (final (family, asset) in [
      ('Archivo', 'assets/fonts/Archivo.ttf'),
      ('NotoSansArabic', 'assets/fonts/NotoSansArabic-Regular.ttf'),
    ]) {
      final l = FontLoader(family)..addFont(rootBundle.load(asset));
      await l.load();
    }
  });
  final dir = Platform.environment['PDF_DIR'];

  final short = Meeting(
    id: 's',
    title: 'Résultats à examiner lundi',
    date: DateTime(2026, 12, 23),
    durationSec: 13,
    cassette: Cassette.teal,
    language: 'fr',
    summary:
        'Le groupe a convenu de se réunir pour examiner les résultats le lundi prochain, en début d’après-midi. Cette réunion permettra de discuter des conclusions et des prochaines étapes.',
    decisions: const [
      Decision('Voir les résultats le lundi prochain après-midi', start: 0, quote: 'On va voir les résultats le lundi prochain, après-midi à peu près.'),
    ],
    transcript: const [Segment(0, 'On va voir les résultats le lundi prochain, après-midi à peu près.')],
  );

  final lines = <String>[
    'Bonjour à tous, on commence par le point sur la bêta.',
    'Le paiement n’est pas encore stable, on a trouvé deux nouveaux problèmes vendredi.',
    'Alors on repousse la bêta au 12 janvier et on la teste correctement.',
    'D’accord pour nous, à condition d’avoir une courte démo chaque vendredi.',
    'Amira, peux-tu envoyer le planning mis à jour au client demain ?',
    'Oui, je m’en occupe demain matin.',
    'Karim, tu prends la correction du paiement ?',
    'Je la prends, elle sera finie pour le 28.',
    'Et la salle pour la démo du vendredi, qui la réserve ?',
    'Personne pour l’instant, il faut que quelqu’un s’en charge.',
    'Les coûts d’hébergement restent à vérifier avant de signer.',
    'On approuve cette version et on demande un deuxième devis.',
    ...List.generate(60, (i) => 'Ligne de discussion numéro ${i + 1} : on revient sur le planning, les risques et les points ouverts avec l’équipe.'),
  ];
  final long = Meeting(
    id: 'l',
    title: 'Point de lancement de la bêta',
    date: DateTime(2026, 12, 23),
    durationSec: 1512,
    cassette: Cassette.ochre,
    language: 'fr',
    participants: const ['Amira', 'Karim', 'Sami', 'Lina'],
    summary:
        'L’équipe a fait le point sur la bêta. Le système de paiement n’est pas assez stable : la bêta est repoussée au 12 janvier, avec une démo courte chaque vendredi jusque-là. Le planning mis à jour doit être envoyé au client et la correction du paiement est assignée. Deux points restent ouverts : la réservation de la salle pour les démos et les coûts d’hébergement.',
    decisions: const [
      Decision('Repousser la bêta au 12 janvier', start: 180, quote: 'on repousse la bêta au 12 janvier et on la teste correctement'),
      Decision('Faire une courte démo chaque vendredi jusqu’à la bêta', start: 330, quote: 'à condition d’avoir une courte démo chaque vendredi'),
      Decision('Approuver cette version du budget et demander un deuxième devis', start: 1290, quote: 'On approuve cette version et on demande un deuxième devis'),
    ],
    tasks: const [
      TaskItem(text: 'Envoyer le planning mis à jour au client', owner: 'Amira', due: 'Demain', start: 420),
      TaskItem(text: 'Corriger le flux de paiement', owner: 'Karim', due: 'Le 28', start: 600, done: true),
      TaskItem(text: 'Réserver la salle pour les démos du vendredi', start: 760),
      TaskItem(text: 'Vérifier les coûts d’hébergement avant de signer', owner: 'Sami', start: 1180),
    ],
    transcript: [for (final (i, l) in lines.indexed) Segment(i * 24.0, l)],
  );

  final ar = long.copyWith(
    language: 'ar',
    title: 'اجتماع إطلاق النسخة التجريبية',
    participants: ['أميرة', 'كريم'],
    summary: 'ناقش الفريق موعد الإطلاق وقرر تأجيله إلى الثاني عشر من يناير بعد اختبار نظام الدفع، مع عرض تجريبي قصير كل يوم جمعة.',
    decisions: const [
      Decision('تأجيل النسخة التجريبية إلى 12 يناير', start: 180, quote: 'نؤجل النسخة التجريبية إلى الثاني عشر من يناير'),
      Decision('عرض تجريبي قصير كل يوم جمعة', start: 330),
    ],
    tasks: const [
      TaskItem(text: 'إرسال الجدول المحدث إلى العميل', owner: 'أميرة', due: 'غداً', start: 420),
      TaskItem(text: 'إصلاح نظام الدفع', owner: 'كريم', due: 'الجمعة', start: 600, done: true),
      TaskItem(text: 'حجز القاعة للعروض', start: 760),
    ],
    transcript: const [Segment(30, 'هل يمكننا إطلاق النسخة في الأسبوع الأول؟'), Segment(54, 'بصراحة لا، نظام الدفع غير مستقر بعد.')],
  );


  // An English recording reported in Arabic: Arabic text mixed with English quotes,
  // Latin names, numbers and deadlines the server left in English.
  final mixed = Meeting(
    id: 'x',
    title: 'Testing english meeting',
    date: DateTime(2026, 12, 23),
    durationSec: 149,
    cassette: Cassette.teal,
    language: 'ar',
    participants: const ['Amira', 'Karim', 'Lina', 'Sami', 'Sammy'],
    summary:
        'بدأ الاجتماع بتحية أميرة وتأكيد حضور كريم ولينا وسامي. تمت مناقشة حالة التطبيق حيث يعمل تسجيل الدخول والتصميم، لكن صفحة الدفع لا تعمل على الهواتف القديمة. قرر الفريق نقل موعد الغداء إلى 4 يناير وتحديد موعد لإصلاح صفحة الدفع بحلول الأربعاء. تمت طرح أسئلة حول تمويل الإعلانات وإصدار نسخة iPhone، وتم الاتفاق على عقد اجتماع أسبوعي كل ثلاثاء الساعة 10 صباحًا حتى موعد الغداء.',
    decisions: const [
      Decision('تم الاتفاق على نقل موعد الغداء إلى 4 يناير',
          start: 23, quote: 'We agreed to decided move the lunch from 28 December to January 4th.'),
      Decision('تم اتخاذ قرار بعدم تضمين الوضع الداكن في النسخة الأولى',
          start: 41, quote: 'Okay, then decision made. Most students who tested the app asked for a dark mode.'),
      Decision('تم الاتفاق على عقد اجتماع كل ثلاثاء الساعة 10 صباحًا حتى موعد الغداء',
          start: 85, quote: 'We decided to meet every Tuesday at 10 until the lunch'),
    ],
    tasks: const [
      TaskItem(text: 'إصلاح صفحة الدفع بحلول الأربعاء', owner: 'Karim', due: 'Wednesday', start: 32),
      TaskItem(text: 'إرسال فيديو الإطلاق للجميع بحلول الخميس', owner: 'Lina', due: 'Thursday', start: 52),
      TaskItem(text: 'كتابة دليل المستخدم قبل الجمعة', owner: 'Sammy', due: 'Friday', start: 62),
      TaskItem(text: 'حجز القاعة للعرض', start: 74),
    ],
    transcript: const [
      Segment(0, 'Good morning everyone! Did Amira, Karim, Lina and Sami join? Are you there?'),
      Segment(7, 'Yes we are. Okay so, where are we with the app? Karim, the login works and the design is finished.'),
      Segment(23, 'We agreed to move the lunch from 28 December to January 4th.'),
    ],
  );

  test('sample reports build', () async {
    for (final (name, m) in [('short', short), ('long', long), ('ar', ar), ('ar-mixed', mixed)]) {
      final bytes = await buildReportPdf(m, includeTranscript: true);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
      if (dir != null) File('$dir/$name.pdf').writeAsBytesSync(bytes);
    }
  });
}
