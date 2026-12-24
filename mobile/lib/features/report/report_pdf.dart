import 'dart:ui' as ui;

import 'package:flutter/painting.dart' as fl;
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/format.dart';
import '../../data/models.dart';
import 'report_labels.dart';

const _ink = PdfColor.fromInt(0xFF1F1D1B);
const _grey = PdfColor.fromInt(0xFF6A645D);
const _lightGrey = PdfColor.fromInt(0xFF9A948C);
const _red = PdfColor.fromInt(0xFFC93E1B); // Rembo's red: titles, numbers, marks
const _tint = PdfColor.fromInt(0xFFFBF1EC); // very light red, behind decisions
const _rule = PdfColor.fromInt(0xFFDDD6CD);


final _arabicLetter = RegExp(r'[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]');
final _latinLetter = RegExp(r'[A-Za-z\u00C0-\u024F]');

/// Draws small pieces of text with Flutter's own text engine and hands them to
/// the PDF as pictures.
///
/// Why: the `pdf` library joins Arabic letters and orders mixed Arabic and
/// English text with its own simplified code, which breaks words ("المل خص"),
/// reverses English sentences and lifts numbers above the line. Flutter's engine
/// (HarfBuzz for shaping, ICU for the bidirectional order) is the one that draws
/// the app itself, so what it draws is right. The price is that this text is a
/// picture, not selectable text, and that is only used for Arabic reports.
class _Raster {
  final _cache = <String, _Piece>{};

  /// Pieces are drawn 4 times larger than their size in the PDF, so they stay sharp when zoomed.
  static const _scale = 4.0;

  Future<_Piece> draw(String text, {required double size, double weight = 400, bool italic = false, required ui.Color color}) async {
    final key = '$text|$size|$weight|$italic|${color.toARGB32()}';
    final hit = _cache[key];
    if (hit != null) return hit;
    final family = ['NotoSansArabic'];
    final tp = fl.TextPainter(
      text: fl.TextSpan(
        text: text,
        style: fl.TextStyle(
          fontFamily: 'Archivo',
          fontFamilyFallback: family,
          fontSize: size,
          fontWeight: weight >= 700 ? ui.FontWeight.w700 : (weight >= 600 ? ui.FontWeight.w600 : ui.FontWeight.w400),
          fontStyle: italic ? ui.FontStyle.italic : ui.FontStyle.normal,
          fontVariations: [ui.FontVariation('wght', weight)],
          color: color,
        ),
      ),
      textDirection: ui.TextDirection.rtl,
      // Every piece gets the same line box and baseline, whatever fonts it uses,
      // so pieces placed side by side sit on one line.
      strutStyle: fl.StrutStyle(fontFamily: 'Archivo', fontFamilyFallback: family, fontSize: size, height: 1.55, forceStrutHeight: true),
    )..layout();
    final w = tp.width.ceilToDouble() + 1, h = tp.height.ceilToDouble();
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)..scale(_scale);
    tp.paint(canvas, ui.Offset.zero);
    final image = await recorder.endRecording().toImage((w * _scale).ceil(), (h * _scale).ceil());
    final png = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    image.dispose();
    tp.dispose();
    return _cache[key] = _Piece(pw.MemoryImage(png), w, h);
  }
}

class _Piece {
  const _Piece(this.image, this.w, this.h);
  final pw.MemoryImage image;
  final double w, h;
  pw.Widget get widget => pw.Image(image, width: w, height: h);
}

/// Builds the meeting report (compte rendu) as PDF bytes.
/// Pure function of the meeting: easy to test, nothing global.
///
/// Layout, top to bottom: header (Rembo, title, date, length, people), a
/// timeline (only for recordings long enough to need one), the summary,
/// decisions in light boxes with their quote, tasks as a table with a tick box,
/// and the transcript last, smaller, under "Appendix". Every page has the same
/// footer.
Future<List<int>> buildReportPdf(Meeting m, {required bool includeTranscript}) async {
  Future<pw.Font> font(String asset) async => pw.Font.ttf(await rootBundle.load(asset));
  final regular = await font('assets/fonts/pdf/Archivo-Regular.ttf');
  final semi = await font('assets/fonts/pdf/Archivo-SemiBold.ttf');
  final bold = await font('assets/fonts/pdf/Archivo-Bold.ttf');
  final italic = await font('assets/fonts/pdf/Archivo-Italic.ttf');
  final arabic = await font('assets/fonts/NotoSansArabic-Regular.ttf');
  final arabicBold = await font('assets/fonts/pdf/NotoSansArabic-Bold.ttf');
  final logo = await font('assets/fonts/Michroma-Regular.ttf');
  final rembo = pw.MemoryImage((await rootBundle.load('assets/img/rembo-pdf.png')).buffer.asUint8List());
  final labels = ReportLabels.of(m.language);

  // Archivo has no Arabic letters: Latin text uses it, Arabic falls back to Noto Sans Arabic.
  pw.TextStyle style(pw.Font f, double size, {PdfColor color = _ink, pw.Font? fallback, double spacing = 3}) =>
      pw.TextStyle(font: f, fontFallback: [fallback ?? arabic], fontSize: size, color: color, lineSpacing: spacing);
  final body = style(regular, 10.5);
  pw.TextStyle strong(double size, {PdfColor color = _ink}) => style(bold, size, color: color, fallback: arabicBold);
  final small = style(regular, 9, color: _grey);

  // Arabic reports draw their text with Flutter's text engine (see _Raster); other
  // languages use the PDF library's own text, which is selectable.
  final raster = _Raster();
  ui.Color flutterColor(PdfColor c) => ui.Color(c.toInt());
  Future<_Piece> piece(String text, pw.TextStyle st) => raster.draw(
        text,
        size: st.fontSize ?? 10,
        weight: (st.font == bold || st.font == arabicBold) ? 700 : (st.font == semi ? 600 : 400),
        italic: st.font == italic,
        color: flutterColor(st.color ?? _ink),
      );

  /// One line of text that is never wrapped (labels, numbers, names).
  Future<pw.Widget> line(String text, pw.TextStyle st) async {
    if (!labels.rtl) return pw.Text(text, style: st);
    // English only inside an Arabic report: normal left-to-right text, placed at the right edge.
    if (!_arabicLetter.hasMatch(text)) {
      return pw.Text(text, style: st, textDirection: pw.TextDirection.ltr);
    }
    return (await piece(text, st)).widget;
  }

  /// A paragraph that wraps. In Arabic reports it is cut into words (or short runs of
  /// English words), each drawn as a picture, and put in a Wrap that flows from the
  /// right. A run of English words keeps its left-to-right order inside its picture.
  Future<pw.Widget> para(String text, pw.TextStyle st) async {
    if (!labels.rtl) return pw.Text(text, style: st);
    if (!_arabicLetter.hasMatch(text)) {
      return pw.Text(text, style: st, textDirection: pw.TextDirection.ltr, textAlign: pw.TextAlign.right);
    }
    final tokens = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    // R = has Arabic letters, L = has Latin letters, N = only digits and punctuation.
    String kind(String w) => _arabicLetter.hasMatch(w) ? 'R' : (_latinLetter.hasMatch(w) ? 'L' : 'N');
    final kinds = [for (final w in tokens) kind(w)];
    // Group English words (with numbers next to them) into runs, kept in reading order.
    final units = <(List<String>, bool)>[]; // (words, isLatinRun)
    var i = 0;
    while (i < tokens.length) {
      final nextIsL = i + 1 < tokens.length && kinds[i + 1] == 'L';
      if (kinds[i] == 'L' || (kinds[i] == 'N' && nextIsL)) {
        final run = <String>[];
        while (i < tokens.length && (kinds[i] == 'L' || (kinds[i] == 'N' && (run.isNotEmpty || (i + 1 < tokens.length && kinds[i + 1] == 'L'))))) {
          run.add(tokens[i]);
          i++;
        }
        units.add((run, true));
      } else {
        units.add(([tokens[i]], false));
        i++;
      }
    }
    final children = <pw.Widget>[];
    for (final (words, latin) in units) {
      if (!latin) {
        children.add((await piece(words.first, st)).widget);
        continue;
      }
      // Up to 5 English words per picture so long runs can still wrap. The pieces of a run
      // are added last-first, because the Wrap flows right to left and English reads left to right.
      final chunks = [for (var k = 0; k < words.length; k += 5) words.sublist(k, k + 5 > words.length ? words.length : k + 5).join(' ')];
      for (final c in chunks.reversed) {
        children.add((await piece(c, st)).widget);
      }
    }
    return pw.Wrap(spacing: (st.fontSize ?? 10) * .28, runSpacing: 1, children: children);
  }

  List<T> cols<T>(List<T> l) => labels.rtl ? l.reversed.toList() : l;

  // Section title: Rembo's red, small, bold, with a hairline under it.
  Future<pw.Widget> h(String t) async => pw.Container(
        width: double.infinity,
        margin: const pw.EdgeInsets.only(top: 20, bottom: 8),
        padding: const pw.EdgeInsets.only(bottom: 4),
        decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _rule, width: .6))),
        // Letter spacing would pull Arabic letters apart, so it is only for Latin text.
        child: await line(t.toUpperCase(), strong(9, color: _red).copyWith(letterSpacing: labels.rtl ? 0 : 1)),
      );

  // The timeline: one line, ticks, a red diamond per decision and a red circle
  // per task, only with real times, and only when the recording is long enough
  // for the picture to say something.
  final marks = [for (final d in m.decisions) d.start, for (final t in m.tasks) t.start].whereType<double>().length;
  pw.Widget legendMark({required bool diamond}) => pw.SizedBox(
        width: 9,
        height: 9,
        child: pw.CustomPaint(painter: (canvas, size) {
          final c = size.x / 2;
          if (diamond) {
            canvas
              ..setFillColor(_red)
              ..moveTo(c, 0.5)
              ..lineTo(size.x - 0.5, c)
              ..lineTo(c, size.y - 0.5)
              ..lineTo(0.5, c)
              ..closePath()
              ..fillPath();
          } else {
            canvas
              ..setStrokeColor(_red)
              ..setFillColor(PdfColors.white)
              ..setLineWidth(1)
              ..drawEllipse(c, c, 3.2, 3.2)
              ..fillAndStrokePath();
          }
        }),
      );

  Future<pw.Widget> timeline() async {
    final len = m.durationSec.toDouble();
    if (len < 120 || marks == 0) return pw.SizedBox();
    final legendDecisions = await line(labels.decisions, small.copyWith(fontSize: 8));
    final legendTasks = await line(labels.tasks, small.copyWith(fontSize: 8));
    final q = len > 1500 ? 600 : 300;
    return pw.Column(children: [
      pw.SizedBox(height: 14),
      pw.SizedBox(
        height: 30,
        width: double.infinity,
        child: pw.CustomPaint(
          painter: (canvas, size) {
            // Right-to-left reports run the time axis from the right edge.
            double at(double t) => labels.rtl ? size.x - 1 - t / len * (size.x - 2) : 1 + t / len * (size.x - 2);
            canvas
              ..setStrokeColor(_grey)
              ..setLineWidth(.8)
              ..moveTo(1, 22)
              ..lineTo(size.x - 1, 22)
              ..strokePath();
            for (var t = 0.0; t <= len; t += q) {
              canvas
                ..setStrokeColor(_lightGrey)
                ..setLineWidth(.5)
                ..moveTo(at(t), 22)
                ..lineTo(at(t), 17)
                ..strokePath();
            }
            for (final d in m.decisions) {
              if (d.start == null) continue;
              final x = at(d.start!);
              canvas
                ..setFillColor(_red)
                ..moveTo(x, 28)
                ..lineTo(x + 4, 22)
                ..lineTo(x, 16)
                ..lineTo(x - 4, 22)
                ..closePath()
                ..fillPath();
            }
            for (final t in m.tasks) {
              if (t.start == null) continue;
              canvas
                ..setStrokeColor(_red)
                ..setFillColor(PdfColors.white)
                ..setLineWidth(1)
                ..drawEllipse(at(t.start!), 22, 3, 3)
                ..fillAndStrokePath();
            }
          },
        ),
      ),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text('00:00', style: small.copyWith(fontSize: 8)),
        // Legend: what the marks on the line mean.
        pw.Row(children: [
          legendMark(diamond: true),
          pw.SizedBox(width: 4),
          legendDecisions,
          pw.SizedBox(width: 14),
          legendMark(diamond: false),
          pw.SizedBox(width: 4),
          legendTasks,
        ]),
        pw.Text(clock(len), style: small.copyWith(fontSize: 8)),
      ]),
    ]);
  }

  pw.Widget tick(bool done) => pw.SizedBox(
        width: 11,
        height: 11,
        child: pw.CustomPaint(painter: (canvas, size) {
          canvas
            ..setStrokeColor(done ? _red : _grey)
            ..setLineWidth(.9)
            ..drawRRect(.5, .5, size.x - 1, size.y - 1, 2, 2)
            ..strokePath();
          if (done) {
            canvas
              ..setStrokeColor(_red)
              ..setLineWidth(1.4)
              ..moveTo(2.5, 5.5)
              ..lineTo(4.8, 3)
              ..lineTo(8.8, 8.2)
              ..strokePath();
          }
        }),
      );

  Future<pw.Widget> decision(int i, Decision d) async {
    final quote = d.quote?.trim();
    final showQuote = quote != null && quote.isNotEmpty && quote.toLowerCase() != d.text.trim().toLowerCase();
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 6),
      padding: const pw.EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: pw.BoxDecoration(color: _tint, borderRadius: pw.BorderRadius.circular(4)),
      child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.SizedBox(width: 20, child: pw.Text('${i + 1}', style: strong(11, color: _red))),
        pw.Expanded(
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            await para(d.text, body),
            if (showQuote) ...[
              pw.SizedBox(height: 3),
              await para('“$quote”', style(italic, 8.5, color: _grey, spacing: 2)),
            ],
          ]),
        ),
        if (d.start != null) pw.Text(clock(d.start!), style: small.copyWith(color: _red)),
      ]),
    );
  }

  Future<pw.Widget> tasksTable() async {
    // Arabic reports read from the right, so cell content starts at the right edge.
    pw.Widget atStart(pw.Widget child) =>
        labels.rtl ? pw.Align(alignment: pw.Alignment.centerRight, child: child) : child;
    Future<pw.Widget> head(String t) async => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 4),
          child: t.isEmpty
              ? pw.SizedBox()
              : atStart(await line(t.toUpperCase(), style(semi, 7.5, color: _grey, fallback: arabicBold).copyWith(letterSpacing: labels.rtl ? 0 : .6))),
        );
    pw.Widget cell(pw.Widget child) =>
        pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 4), child: atStart(child));
    return pw.Table(
      columnWidths: {
        for (final (i, w) in cols(const [3.6, 1.5, 1.2, .5]).indexed) i: pw.FlexColumnWidth(w),
      },
      border: const pw.TableBorder(
        horizontalInside: pw.BorderSide(color: _rule, width: .4),
        bottom: pw.BorderSide(color: _rule, width: .4),
      ),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _grey, width: .6))),
          children: cols([await head(labels.task), await head(labels.owner), await head(labels.due), await head('')]),
        ),
        for (final t in m.tasks)
          pw.TableRow(
            verticalAlignment: pw.TableCellVerticalAlignment.middle,
            children: cols([
              cell(await para(t.text, body)),
              cell(await line(t.owner ?? labels.unassigned,
                  t.owner == null ? style(italic, 9.5, color: _lightGrey) : body.copyWith(fontSize: 10))),
              cell(await line(t.due ?? '-', body.copyWith(fontSize: 10, color: t.due == null ? _lightGrey : _ink))),
              cell(pw.Align(alignment: pw.Alignment.center, child: tick(t.done))),
            ]),
          ),
      ],
    );
  }

  // Header: Rembo next to the title, with date, length, counts and people under it.
  final facts = reportFacts(m, labels, longDate(m.date, language: m.language));
  // One widget per fact (not one joined string), so right-to-left lines keep each fact intact.
  Future<pw.Widget> factsLine() async => pw.Wrap(spacing: 8, runSpacing: 2, crossAxisAlignment: pw.WrapCrossAlignment.center, children: [
        for (final (i, f) in facts.indexed) ...[
          if (i > 0) pw.Text('·', style: small.copyWith(color: _lightGrey)),
          await line(f, small.copyWith(fontSize: 9.5)),
        ],
      ]);
  Future<pw.Widget> header() async => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
          pw.Image(rembo, width: 54),
          pw.SizedBox(width: 16),
          pw.Expanded(
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              await para(m.title, strong(21).copyWith(lineSpacing: 2)),
              pw.SizedBox(height: 5),
              await factsLine(),
              if (m.participants.isNotEmpty) ...[
                pw.SizedBox(height: 2),
                await para('${labels.participants}: ${m.participants.join(', ')}', small.copyWith(fontSize: 9.5)),
              ],
            ]),
          ),
        ]),
        pw.SizedBox(height: 14),
        pw.Container(height: 1.6, color: _red),
      ]);

  // Everything is built before the page is added, because drawing Arabic text is asynchronous.
  final footerTitle = await line(m.title, small.copyWith(fontSize: 8, color: _lightGrey));
  final body0 = <pw.Widget>[
    await header(),
    await timeline(),
    if (m.summary.trim().isNotEmpty) ...[await h(labels.summary), await para(m.summary, body)],
    if (m.decisions.isNotEmpty) ...[
      await h(labels.decisions),
      for (final (i, d) in m.decisions.indexed) await decision(i, d),
    ],
    if (m.tasks.isNotEmpty) ...[await h(labels.tasks), await tasksTable()],
    if (includeTranscript && m.transcript.isNotEmpty) ...[
      await h('${labels.annex}: ${labels.transcript}'),
      for (final s in m.transcript)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 3),
          child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.SizedBox(
                width: 38,
                child: pw.Text(m.durationSec > 0 ? clock(s.start) : '', style: small.copyWith(fontSize: 8, color: _lightGrey))),
            pw.Expanded(child: await para(s.text, small.copyWith(fontSize: 8.5, color: _grey, lineSpacing: 2))),
          ]),
        ),
    ],
  ];

  final doc = pw.Document(title: m.title, author: 'Rembo');
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.fromLTRB(44, 40, 44, 52),
    textDirection: labels.rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
    footer: (c) => pw.Container(
      margin: const pw.EdgeInsets.only(top: 14),
      padding: const pw.EdgeInsets.only(top: 6),
      decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: _rule, width: .6))),
      child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Row(children: [
          pw.Text('REMBO', style: pw.TextStyle(font: logo, fontSize: 7.5, color: _red)),
          pw.SizedBox(width: 8),
          footerTitle,
        ]),
        pw.Text('${c.pageNumber} / ${c.pagesCount}', style: small.copyWith(fontSize: 8, color: _lightGrey)),
      ]),
    ),
    build: (c) => body0,
  ));
  return doc.save();
}
