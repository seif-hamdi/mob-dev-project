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
import '../../widgets/rembo.dart';
import '../import/import_sheet.dart';

class MeetingsScreen extends ConsumerStatefulWidget {
  const MeetingsScreen({super.key});
  @override
  ConsumerState<MeetingsScreen> createState() => _MeetingsScreenState();
}

class _MeetingsScreenState extends ConsumerState<MeetingsScreen> {
  bool _searching = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    final async = ref.watch(meetingsProvider);
    return SafeArea(
      bottom: false,
      child: async.when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Center(child: Text('Could not load meetings\n$e')),
        data: (all) {
          final q = _query.trim().toLowerCase();
          final list = q.isEmpty ? all : all.where((m) => m.title.toLowerCase().contains(q)).toList();
          final processing = list.where((m) => m.status == MeetingStatus.processing).toList();
          final done = list.where((m) => m.status != MeetingStatus.processing).toList();
          final featured = q.isEmpty && done.isNotEmpty ? done.first : null;
          final rest = featured == null ? done : done.skip(1).toList();
          final groups = <String, List<Meeting>>{};
          final now = DateTime.now();
          for (final m in rest) {
            (groups[weekGroup(m.date, now)] ??= []).add(m);
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 150),
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const RemboLogo(),
                RoundButton(
                  icon: _searching ? Icons.close_rounded : Icons.search_rounded,
                  label: _searching ? 'Close search' : 'Search meetings',
                  onTap: () => setState(() {
                    _searching = !_searching;
                    if (!_searching) _query = '';
                  }),
                ),
              ]),
              const SizedBox(height: 14),
              Text('Meetings', style: archivo(48, weight: 700, letterSpacing: -1.7, height: 1)),
              if (_searching)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: TextField(
                    autofocus: true,
                    onChanged: (v) => setState(() => _query = v),
                    style: archivo(16),
                    decoration: InputDecoration(
                      hintText: 'Search by title',
                      filled: true,
                      fillColor: c.surface,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.ink)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.accent, width: 2)),
                    ),
                  ),
                ),
              if (all.isEmpty) _Empty(),
              if (all.isNotEmpty && list.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Center(child: Text('No meeting matches “$_query”', style: archivo(16, color: c.ink2))),
                ),
              if (featured != null) _Featured(featured),
              for (final m in processing) _ProcessingCard(m),
              for (final g in groups.entries) ...[
                SectionTitle(g.key),
                for (final m in g.value) _Row(m, last: m == g.value.last),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Empty extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = RemboColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(children: [
        const RemboView(greet: true),
        const SizedBox(height: 14),
        Text('No meetings yet', style: archivo(23, weight: 680, letterSpacing: -.5)),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 270),
          child: Text('Import a recording and Rembo writes the summary, decisions and tasks.',
              textAlign: TextAlign.center, style: archivo(16, color: c.ink2)),
        ),
        const SizedBox(height: 24),
        SizedBox(width: 220, child: PrimaryButton(label: 'Import a meeting', onTap: () => showImportSheet(context))),
        const SizedBox(height: 4),
        TapScale(
          onTap: () => ref.read(meetingActionsProvider).loadSamples(),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text('Or try with sample meetings', style: archivo(15, weight: 600, color: c.accent)),
          ),
        ),
      ]),
    );
  }
}

class _Featured extends StatelessWidget {
  const _Featured(this.m);
  final Meeting m;
  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    Widget stat(String value, String label) => Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 9),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value,
                  style: archivo(30, weight: 600, letterSpacing: -.9, height: 1)
                      .copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
              const SizedBox(height: 4),
              Text(label, style: archivo(13.5, color: c.ink2)),
            ]),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: TapScale(
        semanticLabel: 'Open ${m.title}',
        onTap: () => context.push('/meeting/${m.id}'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CassetteScene(
            height: 210,
            cassette: CassetteView(m.cassette, title: m.title.split(':').first, subtitle: longDate(m.date)),
          ),
          const SizedBox(height: 14),
          Text(m.title, style: archivo(23, weight: 680, letterSpacing: -.5, height: 1.15)),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: c.ink))),
            child: Row(children: [
              stat(lengthParts(m.durationSec).$1, lengthParts(m.durationSec).$2),
              stat('${m.decisions.length}', 'decisions'),
              stat('${m.openTasks}', 'open tasks'),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// A meeting that is still being processed: a reel, the title, the step, and
/// the percentage.
class _ProcessingCard extends StatelessWidget {
  const _ProcessingCard(this.m);
  final Meeting m;
  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: TapScale(
        onTap: () => context.push('/processing/${m.id}'),
        semanticLabel: 'Processing ${m.title}',
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: c.hair))),
          child: Row(children: [
            SizedBox(
              width: 44,
              height: 44,
              child: CircularProgressIndicator(
                value: m.progress,
                strokeWidth: 3,
                backgroundColor: c.hair,
                color: c.accent,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(m.title, style: archivo(16, weight: 600), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(m.step.isEmpty ? 'Starting' : m.step, style: archivo(14, color: c.ink2)),
              ]),
            ),
            Text('${(m.progress * 100).round()}%',
                style: archivo(17, weight: 600).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
          ]),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.m, {required this.last});
  final Meeting m;
  final bool last;
  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    final open = m.openTasks;
    return TapScale(
      onTap: () => context.push(m.status == MeetingStatus.done ? '/meeting/${m.id}' : '/processing/${m.id}'),
      semanticLabel: m.title,
      child: Container(
        constraints: const BoxConstraints(minHeight: 70),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: c.hair))),
        child: Row(children: [
          SizedBox(width: 76, child: CassetteView(m.cassette)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m.title, style: archivo(16.5, weight: 600, height: 1.25)),
              Text('${shortDate(m.date)} · ${minutes(m.durationSec)}', style: archivo(14.5, color: c.ink2), maxLines: 1),
            ]),
          ),
          if (m.status == MeetingStatus.failed)
            Text('Failed', style: archivo(14, weight: 600, color: c.accent))
          else if (open > 0)
            Text('$open open', style: archivo(14, color: c.ink2)),
        ]),
      ),
    );
  }
}
