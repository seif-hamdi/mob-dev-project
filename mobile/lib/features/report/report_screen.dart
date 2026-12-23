
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import 'report_labels.dart';
import 'report_pdf.dart';

/// Preview of the report exactly as the PDF lays it out, plus a share button.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  bool _transcript = false;
  bool _busy = false;

  Future<void> _share(Meeting m) async {
    setState(() => _busy = true);
    try {
      final bytes = await buildReportPdf(m, includeTranscript: _transcript);
      await Printing.sharePdf(
        bytes: Uint8List.fromList(bytes),
        filename: '${m.title.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')}.pdf',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    final m = ref.watch(meetingProvider(widget.id)).value;
    if (m == null) return Scaffold(backgroundColor: c.bg);
    // The "paper" stays white in dark mode, like the PDF it previews.
    const paper = Color(0xFFFFFFFF), pInk = Color(0xFF1F1D1B), pGrey = Color(0xFF6A645D), pLight = Color(0xFF9A948C);
    const pRed = Color(0xFFC93E1B), pTint = Color(0xFFFBF1EC), pRule = Color(0xFFDDD6CD);
    final labels = ReportLabels.of(m.language);
    TextStyle t(double s, {double w = 400, Color? col}) => archivo(s, weight: w, color: col ?? pInk, height: 1.45);
    // Section title: Rembo's red, small, bold, hairline under it (same as the PDF).
    Widget h(String x) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 18, bottom: 8),
        padding: const EdgeInsets.only(bottom: 4),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: pRule, width: .6))),
        child: Text(x.toUpperCase(), style: archivo(10.5, weight: 700, color: pRed, letterSpacing: labels.rtl ? 0 : 1.1)));

    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(children: [
        SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(24, 6, 24, 150), children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              RoundButton(icon: Icons.arrow_back_rounded, label: 'Back', onTap: () => context.pop()),
              Text('Report', style: archivo(17, weight: 650)),
              const SizedBox(width: 44),
            ]),
            const SizedBox(height: 16),
            Directionality(
              textDirection: labels.rtl ? TextDirection.rtl : TextDirection.ltr,
              child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: paper,
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [BoxShadow(color: Color(0x2E281E14), blurRadius: 30, offset: Offset(0, 10))],
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Header: Rembo next to the title, facts and people under it, then a red rule.
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Image.asset('assets/img/rembo-pdf.png', width: 46),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(m.title, style: archivo(19, weight: 700, color: pInk, height: 1.2)),
                      const SizedBox(height: 4),
                      Wrap(spacing: 7, runSpacing: 2, children: [
                        for (final (i, f) in reportFacts(m, labels, longDate(m.date, language: m.language)).indexed) ...[
                          if (i > 0) Text('·', style: t(11.5, col: pLight)),
                          Text(f, style: t(11.5, col: pGrey)),
                        ],
                      ]),
                      if (m.participants.isNotEmpty)
                        Text('${labels.participants}: ${m.participants.join(', ')}', style: t(11.5, col: pGrey)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 12),
                Container(height: 1.6, color: pRed),
                if (m.durationSec >= 120 && [for (final d in m.decisions) d.start, for (final k in m.tasks) k.start].any((x) => x != null)) ...[
                  const SizedBox(height: 14),
                  _Timeline(m, labels, pRed: pRed, pGrey: pGrey, pLight: pLight),
                ],
                if (m.summary.trim().isNotEmpty) ...[h(labels.summary), Text(m.summary, style: t(13))],
                if (m.decisions.isNotEmpty) ...[
                  h(labels.decisions),
                  for (final (i, d) in m.decisions.indexed)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                      decoration: BoxDecoration(color: pTint, borderRadius: BorderRadius.circular(4)),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        SizedBox(width: 22, child: Text('${i + 1}', style: t(13, w: 700, col: pRed))),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(d.text, style: t(13)),
                            if (d.quote != null && d.quote!.trim().isNotEmpty && d.quote!.trim().toLowerCase() != d.text.trim().toLowerCase())
                              Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text('“${d.quote!.trim()}”', style: t(11, col: pGrey).copyWith(fontStyle: FontStyle.italic)),
                              ),
                          ]),
                        ),
                        if (d.start != null) Text(clock(d.start!), style: t(11, col: pRed)),
                      ]),
                    ),
                ],
                if (m.tasks.isNotEmpty) ...[
                  h(labels.tasks),
                  for (final (i, k) in m.tasks.indexed)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: i == 0 ? pGrey : pRule, width: i == 0 ? .8 : .5))),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                        Expanded(flex: 6, child: Text(k.text, style: t(13))),
                        Expanded(
                          flex: 3,
                          child: Text(k.owner ?? labels.unassigned,
                              style: k.owner == null ? t(12, col: pLight).copyWith(fontStyle: FontStyle.italic) : t(12.5)),
                        ),
                        Expanded(flex: 3, child: Text(k.due ?? '-', style: t(12.5, col: k.due == null ? pLight : pInk))),
                        Icon(k.done ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                            size: 18, color: k.done ? pRed : pGrey),
                      ]),
                    ),
                ],
                if (_transcript && m.transcript.isNotEmpty) ...[
                  h('${labels.annex}: ${labels.transcript}'),
                  for (final s in m.transcript)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text.rich(TextSpan(children: [
                        if (m.durationSec > 0) TextSpan(text: '${clock(s.start)}  ', style: t(10.5, col: pLight)),
                        TextSpan(text: s.text, style: t(11.5, col: pGrey)),
                      ])),
                    ),
                ],
              ]),
            ),
            ),
            const SizedBox(height: 14),
            Semantics(
              toggled: _transcript,
              child: GestureDetector(
                onTap: () => setState(() => _transcript = !_transcript),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.line),
                  ),
                  child: Row(children: [
                    Expanded(child: Text('Include the transcript', style: archivo(16, weight: 550))),
                    IgnorePointer(
                      child: Switch(
                        value: _transcript,
                        onChanged: (_) {},
                        activeThumbColor: c.onAccent,
                        activeTrackColor: c.accent,
                      ),
                    ),
                  ]),
                ),
              ),
            ),
            if (m.minutes != null && m.minutes!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: m.minutes!));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Minutes copied')));
                },
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.line),
                  ),
                  child: Row(children: [
                    Expanded(child: Text('Copy the minutes (text)', style: archivo(16, weight: 550))),
                    Icon(Icons.copy_rounded, size: 20, color: c.ink2),
                  ]),
                ),
              ),
            ],
          ]),
        ),
        const Positioned(left: 0, right: 0, bottom: 0, child: BottomFade()),
        Positioned(
          left: 20,
          right: 20,
          bottom: 24,
          child: PrimaryButton(
            label: _busy ? 'Preparing…' : 'Share PDF',
            icon: Icons.ios_share_rounded,
            onTap: _busy ? null : () => _share(m),
          ),
        ),
      ]),
    );
  }
}

/// The meeting as one line, 00:00 to the end: a red diamond where a decision
/// was taken, an empty circle where a task was given, with a legend.
class _Timeline extends StatelessWidget {
  const _Timeline(this.m, this.labels, {required this.pRed, required this.pGrey, required this.pLight});
  final Meeting m;
  final ReportLabels labels;
  final Color pRed, pGrey, pLight;

  @override
  Widget build(BuildContext context) {
    TextStyle small() => archivo(10, color: pGrey);
    Widget mark(bool diamond) => SizedBox(
        width: 10,
        height: 10,
        child: CustomPaint(painter: _MarkPainter(pRed, diamond: diamond)));
    return Column(children: [
      SizedBox(
        height: 26,
        width: double.infinity,
        child: CustomPaint(painter: _TimelinePainter(m, pRed, pGrey, pLight, rtl: labels.rtl)),
      ),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('00:00', style: small()),
        Row(children: [
          mark(true),
          const SizedBox(width: 4),
          Text(labels.decisions, style: small()),
          const SizedBox(width: 14),
          mark(false),
          const SizedBox(width: 4),
          Text(labels.tasks, style: small()),
        ]),
        Text(clock(m.durationSec), style: small()),
      ]),
    ]);
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.color, {required this.diamond});
  final Color color;
  final bool diamond;
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    if (diamond) {
      canvas.drawPath(
          Path()
            ..moveTo(c.dx, 0.5)
            ..lineTo(size.width - .5, c.dy)
            ..lineTo(c.dx, size.height - .5)
            ..lineTo(.5, c.dy)
            ..close(),
          Paint()..color = color);
    } else {
      canvas.drawCircle(c, 3.6, Paint()..color = const Color(0xFFFFFFFF));
      canvas.drawCircle(c, 3.6, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.2);
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) => false;
}

class _TimelinePainter extends CustomPainter {
  _TimelinePainter(this.m, this.red, this.grey, this.light, {required this.rtl});
  final Meeting m;
  final Color red, grey, light;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final len = m.durationSec.toDouble();
    double at(double t) => rtl ? size.width - 1 - t / len * (size.width - 2) : 1 + t / len * (size.width - 2);
    final y = size.height * .62;
    canvas.drawLine(Offset(1, y), Offset(size.width - 1, y), Paint()..color = grey..strokeWidth = .9);
    final step = len > 1500 ? 600 : 300;
    for (var t = 0.0; t <= len; t += step) {
      canvas.drawLine(Offset(at(t), y), Offset(at(t), y - 5), Paint()..color = light..strokeWidth = .6);
    }
    for (final d in m.decisions) {
      if (d.start == null) continue;
      final x = at(d.start!);
      canvas.drawPath(
          Path()
            ..moveTo(x, y - 6)
            ..lineTo(x + 4.5, y)
            ..lineTo(x, y + 6)
            ..lineTo(x - 4.5, y)
            ..close(),
          Paint()..color = red);
    }
    for (final k in m.tasks) {
      if (k.start == null) continue;
      final p = Offset(at(k.start!), y);
      canvas.drawCircle(p, 3.6, Paint()..color = const Color(0xFFFFFFFF));
      canvas.drawCircle(p, 3.6, Paint()..color = red..style = PaintingStyle.stroke..strokeWidth = 1.2);
    }
  }

  @override
  bool shouldRepaint(_TimelinePainter old) => old.m != m || old.rtl != rtl;
}
