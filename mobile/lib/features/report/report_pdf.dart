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

  // The PDF library sometimes breaks an Arabic word in two at the end of a line.
  // For right-to-left text each word is its own widget in a Wrap, so lines only
  // break between words.
  pw.Widget para(String text, pw.TextStyle st, {pw.TextAlign? align}) {
    if (!labels.rtl) return pw.Text(text, style: st, textAlign: align);
    return pw.Wrap(
      spacing: st.fontSize! * .28,
      runSpacing: (st.lineSpacing ?? 0) + 2,
      children: [for (final w in text.split(RegExp(r'\s+'))) if (w.isNotEmpty) pw.Text(w, style: st)],
    );
  }

  List<T> cols<T>(List<T> l) => labels.rtl ? l.reversed.toList() : l;

  // Section title: Rembo's red, small, bold, with a hairline under it.
  pw.Widget h(String t) => pw.Container(
        width: double.infinity,
        margin: const pw.EdgeInsets.only(top: 20, bottom: 8),
        padding: const pw.EdgeInsets.only(bottom: 4),
        decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _rule, width: .6))),
        // Letter spacing would pull Arabic letters apart, so it is only for Latin text.
        child: pw.Text(t.toUpperCase(), style: strong(9, color: _red).copyWith(letterSpacing: labels.rtl ? 0 : 1)),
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

  pw.Widget timeline() {
    final len = m.durationSec.toDouble();
    if (len < 120 || marks == 0) return pw.SizedBox();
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
          pw.Text(labels.decisions, style: small.copyWith(fontSize: 8)),
          pw.SizedBox(width: 14),
          legendMark(diamond: false),
          pw.SizedBox(width: 4),
          pw.Text(labels.tasks, style: small.copyWith(fontSize: 8)),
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

  pw.Widget decision(int i, Decision d) {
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
            para(d.text, body),
            if (showQuote) ...[
              pw.SizedBox(height: 3),
              para('“$quote”', style(italic, 8.5, color: _grey, spacing: 2)),
            ],
          ]),
        ),
        if (d.start != null) pw.Text(clock(d.start!), style: small.copyWith(color: _red)),
      ]),
    );
  }

  pw.Widget tasksTable() {
    pw.Widget head(String t) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 4),
          child: pw.Text(t.toUpperCase(), style: style(semi, 7.5, color: _grey, fallback: arabicBold).copyWith(letterSpacing: labels.rtl ? 0 : .6)),
        );
    pw.Widget cell(pw.Widget child) =>
        pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 4), child: child);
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
          children: cols([head(labels.task), head(labels.owner), head(labels.due), head('')]),
        ),
        for (final t in m.tasks)
          pw.TableRow(
            verticalAlignment: pw.TableCellVerticalAlignment.middle,
            children: cols([
              cell(para(t.text, body)),
              cell(pw.Text(t.owner ?? labels.unassigned,
                  style: t.owner == null ? style(italic, 9.5, color: _lightGrey) : body.copyWith(fontSize: 10))),
              cell(pw.Text(t.due ?? '-', style: body.copyWith(fontSize: 10, color: t.due == null ? _lightGrey : _ink))),
              cell(pw.Align(alignment: pw.Alignment.center, child: tick(t.done))),
            ]),
          ),
      ],
    );
  }

  // Header: Rembo next to the title, with date, length, counts and people under it.
  final facts = reportFacts(m, labels, longDate(m.date, language: m.language));
  // One widget per fact (not one joined string), so right-to-left lines keep each fact intact.
  pw.Widget factsLine() => pw.Wrap(spacing: 8, runSpacing: 2, crossAxisAlignment: pw.WrapCrossAlignment.center, children: [
        for (final (i, f) in facts.indexed) ...[
          if (i > 0) pw.Text('·', style: small.copyWith(color: _lightGrey)),
          pw.Text(f, style: small.copyWith(fontSize: 9.5)),
        ],
      ]);
  pw.Widget header() => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
          pw.Image(rembo, width: 54),
          pw.SizedBox(width: 16),
          pw.Expanded(
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text(m.title, style: strong(21).copyWith(lineSpacing: 2)),
              pw.SizedBox(height: 5),
              factsLine(),
              if (m.participants.isNotEmpty) ...[
                pw.SizedBox(height: 2),
                pw.Text('${labels.participants}: ${m.participants.join(', ')}', style: small.copyWith(fontSize: 9.5)),
              ],
            ]),
          ),
        ]),
        pw.SizedBox(height: 14),
        pw.Container(height: 1.6, color: _red),
      ]);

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
          pw.Text(m.title, style: small.copyWith(fontSize: 8, color: _lightGrey)),
        ]),
        pw.Text('${c.pageNumber} / ${c.pagesCount}', style: small.copyWith(fontSize: 8, color: _lightGrey)),
      ]),
    ),
    build: (c) => [
      header(),
      timeline(),
      if (m.summary.trim().isNotEmpty) ...[h(labels.summary), para(m.summary, body)],
      if (m.decisions.isNotEmpty) ...[
        h(labels.decisions),
        for (final (i, d) in m.decisions.indexed) decision(i, d),
      ],
      if (m.tasks.isNotEmpty) ...[h(labels.tasks), tasksTable()],
      if (includeTranscript && m.transcript.isNotEmpty) ...[
        h('${labels.annex}: ${labels.transcript}'),
        for (final s in m.transcript)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 3),
            child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.SizedBox(
                  width: 38,
                  child: pw.Text(m.durationSec > 0 ? clock(s.start) : '', style: small.copyWith(fontSize: 8, color: _lightGrey))),
              pw.Expanded(child: para(s.text, small.copyWith(fontSize: 8.5, color: _grey, lineSpacing: 2))),
            ]),
          ),
      ],
    ],
  ));
  return doc.save();
}
