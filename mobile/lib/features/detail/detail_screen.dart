import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../../widgets/cassette.dart';
import '../../widgets/common.dart';
import '../../widgets/drawing.dart';
import '../../widgets/task_tile.dart';
import '../../widgets/timeline.dart';

/// A finished meeting. The cassette flips between side A (summary, decisions,
/// tasks) and side B (transcript). A floating player plays the recording.
class DetailScreen extends ConsumerStatefulWidget {
  const DetailScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends ConsumerState<DetailScreen> {
  bool _sideB = false;

  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    final m = ref.watch(meetingProvider(widget.id)).value;
    if (m == null) return Scaffold(backgroundColor: c.bg);
    if (!m.isDone) {
      // Opened a meeting that is still processing: show that screen instead.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.pushReplacement('/processing/${m.id}');
      });
      return Scaffold(backgroundColor: c.bg);
    }
    final hasPlayer = m.durationSec > 0;
    final play = ref.watch(playbackProvider);
    if (hasPlayer && play.meetingId != m.id) {
      final start = m.decisions.isNotEmpty ? (m.decisions.first.start ?? 0) : 0.0;
      Future.microtask(() =>
          ref.read(playbackProvider.notifier).load(m.id, m.durationSec.toDouble(), m.audioPath, start: start));
    }

    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(children: [
        SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(24, 6, 24, hasPlayer ? 150 : 40),
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                RoundButton(icon: Icons.arrow_back_rounded, label: 'Back to meetings', // A meeting opened by a link has nothing behind it: go to the shelf.
                    onTap: () => context.canPop() ? context.pop() : context.go('/')),
                RoundButton(
                    icon: Icons.ios_share_rounded, label: 'Create report', onTap: () => context.push('/report/${m.id}')),
              ]),
              const SizedBox(height: 10),
              CassetteScene(
                height: 230,
                measure: true,
                cassette: _Flip(meeting: m, sideB: _sideB),
              ),
              const SizedBox(height: 18),
              Text(m.title, style: archivo(27, weight: 680, letterSpacing: -.6, height: 1.15)),
              const SizedBox(height: 4),
              Text('${shortDate(m.date)} · ${minutes(m.durationSec)}', style: archivo(14.5, color: c.ink2)),
              const SizedBox(height: 16),
              _Sides(sideB: _sideB, onChanged: (v) => setState(() => _sideB = v)),
              const SizedBox(height: 4),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: KeyedSubtree(
                  key: ValueKey(_sideB),
                  child: _sideB ? _SideB(m, hasPlayer) : _SideA(m, hasPlayer),
                ),
              ),
            ],
          ),
        ),
        if (hasPlayer) ...[
          const Positioned(left: 0, right: 0, bottom: 0, child: BottomFade()),
          Positioned(left: 24, right: 24, bottom: 24, child: _PlayerBar(m)),
        ],
      ]),
    );
  }
}

class _Flip extends StatelessWidget {
  const _Flip({required this.meeting, required this.sideB});
  final Meeting meeting;
  final bool sideB;
  @override
  Widget build(BuildContext context) {
    final m = meeting;
    return SizedBox(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: sideB ? math.pi : 0),
        duration: const Duration(milliseconds: 600),
        curve: const Cubic(.3, .8, .3, 1),
        builder: (context, angle, _) {
          final back = angle > math.pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0011) // perspective
              ..rotateY(angle),
            child: back
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: CassetteView(m.cassette, title: m.title.split(':').first, subtitle: longDate(m.date), side: 'B'),
                  )
                : CassetteView(m.cassette, title: m.title.split(':').first, subtitle: longDate(m.date), side: 'A'),
          );
        },
      ),
    );
  }
}

class _Sides extends StatelessWidget {
  const _Sides({required this.sideB, required this.onChanged});
  final bool sideB;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    Widget tab(String label, bool selected, VoidCallback onTap) => Semantics(
          selected: selected,
          button: true,
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 44,
              margin: const EdgeInsets.only(right: 26),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: selected ? c.accent : const Color(0x00000000), width: 2)),
              ),
              child: Text(label, style: archivo(16, weight: 600, color: selected ? c.ink : c.ink2)),
            ),
          ),
        );
    return Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.hair))),
      child: Row(children: [
        tab('Summary', !sideB, () => onChanged(false)),
        tab('Transcript', sideB, () => onChanged(true)),
      ]),
    );
  }
}

class _SideA extends ConsumerWidget {
  const _SideA(this.m, this.hasPlayer);
  final Meeting m;
  final bool hasPlayer;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = RemboColors.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Text(m.summary, style: archivo(17, height: 1.52)),
      ),
      if (m.decisions.isNotEmpty) ...[
        const SectionTitle('Decisions', mark: TitleMark.decision),
        RuleList(children: [
          for (final (i, d) in m.decisions.indexed)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: d.start == null || !hasPlayer
                  ? null
                  : () => ref.read(playbackProvider.notifier).seek(d.start!, play: true),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                    border: i == m.decisions.length - 1 ? null : Border(bottom: BorderSide(color: c.hair))),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 26, child: Text('${i + 1}', style: archivo(15, weight: 650, color: c.ink2))),
                  Expanded(child: Text(d.text, style: archivo(16, weight: 500, height: 1.35))),
                  if (d.start != null && hasPlayer) ...[const SizedBox(width: 12), _TimeChip(d.start!)],
                ]),
              ),
            ),
        ]),
      ],
      if (m.tasks.isNotEmpty) ...[
        const SectionTitle('Tasks', mark: TitleMark.task),
        RuleList(children: [
          for (final i in List.generate(m.tasks.length, (i) => i))
            TaskTile(meeting: m, index: i, last: i == m.tasks.length - 1),
        ]),
      ],
    ]);
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip(this.seconds);
  final double seconds;
  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    return Text(clock(seconds),
        style: archivo(14, weight: 600, color: c.ink2).copyWith(fontFeatures: const [FontFeature.tabularFigures()]));
  }
}

class _SideB extends ConsumerWidget {
  const _SideB(this.m, this.hasPlayer);
  final Meeting m;
  final bool hasPlayer;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = RemboColors.of(context);
    final pos = hasPlayer ? ref.watch(playbackProvider.select((s) => s.position)) : -1.0;
    var on = -1;
    for (final (i, s) in m.transcript.indexed) {
      if (s.start <= pos) on = i;
    }
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(children: [
        for (final (i, s) in m.transcript.indexed)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: hasPlayer ? () => ref.read(playbackProvider.notifier).seek(s.start, play: true) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              margin: const EdgeInsets.only(bottom: 2),
              decoration: BoxDecoration(
                color: i == on ? c.tint : null,
                borderRadius: BorderRadius.circular(8),
                border: Border(left: BorderSide(color: i == on ? c.accent : const Color(0x00000000), width: 2)),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (hasPlayer)
                  SizedBox(
                    width: 56,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2.5),
                      child: Text(clock(s.start),
                          style: archivo(13.5, weight: 600, color: i == on ? c.ink : c.ink2)
                              .copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                    ),
                  ),
                Expanded(child: Text(s.text, style: archivo(16, height: 1.5))),
              ]),
            ),
          ),
      ]),
    );
  }
}

/// The player is the timeline: marks for decisions and tasks, the playhead,
/// then play / what is being said / speed.
class _PlayerBar extends ConsumerWidget {
  const _PlayerBar(this.meeting);
  final Meeting meeting;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = RemboColors.of(context);
    final s = ref.watch(playbackProvider);
    final ctl = ref.read(playbackProvider.notifier);
    final dur = s.duration <= 0 ? 1.0 : s.duration;
    final events = eventsOf(meeting);
    TimelineEvent? now;
    for (final e in events) {
      if (e.seconds <= s.position) now = e;
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.ink),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        TimelineView(length: dur, position: s.position, events: events, onSeek: (t) => ctl.seek(t)),
        Row(children: [
          TapScale(
            semanticLabel: s.playing ? 'Pause' : 'Play',
            onTap: ctl.toggle,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
              child: Icon(s.playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: c.onAccent, size: 28),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(now?.title ?? 'Start of the meeting',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: archivo(15, weight: 600)),
              Text('${clock(s.position)} of ${clock(s.duration)}',
                  style: archivo(13.5, color: c.ink2).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
          ),
          TapScale(
            semanticLabel: 'Playback speed',
            onTap: ctl.cycleSpeed,
            child: SizedBox(
              width: 48,
              height: 44,
              child: Center(
                child: Text('${s.speed == s.speed.roundToDouble() ? s.speed.toInt() : s.speed}×',
                    style: archivo(14, weight: 650)),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}
