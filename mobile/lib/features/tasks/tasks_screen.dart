import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../../widgets/task_tile.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = RemboColors.of(context);
    final meetings = (ref.watch(meetingsProvider).value ?? []).where((m) => m.isDone).toList();
    final who = ref.watch(taskFilterProvider);

    // Flatten every task of every meeting, remembering where it came from.
    final all = <(Meeting, int)>[
      for (final m in meetings)
        for (var i = 0; i < m.tasks.length; i++) (m, i),
    ];
    final people = {for (final t in all) if (t.$1.tasks[t.$2].owner != null) t.$1.tasks[t.$2].owner!}.toList()..sort();
    final shown = all.where((t) => who == null || t.$1.tasks[t.$2].owner == who).toList();
    final open = shown.where((t) => !t.$1.tasks[t.$2].done).toList();
    final done = shown.where((t) => t.$1.tasks[t.$2].done).toList();

    // Open tasks grouped by meeting, newest meeting first.
    final byMeeting = <Meeting, List<(Meeting, int)>>{};
    for (final t in open) {
      (byMeeting[t.$1] ??= []).add(t);
    }

    Widget box(List<(Meeting, int)> items, {bool showMeeting = false}) => RuleList(children: [
          for (final (i, t) in items.indexed)
            TaskTile(meeting: t.$1, index: t.$2, showMeeting: showMeeting, last: i == items.length - 1),
        ]);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 150),
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('Tasks', style: archivo(48, weight: 700, letterSpacing: -1.7, height: 1)),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text.rich(TextSpan(children: [
                TextSpan(text: '${open.length}', style: archivo(30, weight: 600, letterSpacing: -.6).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                TextSpan(text: ' open', style: archivo(14, color: c.ink2)),
              ])),
            ),
          ]),
          const SizedBox(height: 14),
          SizedBox(
            height: 44,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              _Chip(label: 'Everyone', selected: who == null, onTap: () => ref.read(taskFilterProvider.notifier).pick(null)),
              for (final p in people)
                _Chip(label: p, selected: who == p, onTap: () => ref.read(taskFilterProvider.notifier).pick(p)),
            ]),
          ),
          if (open.isEmpty && done.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 60),
              child: Center(child: Text('No tasks yet', style: archivo(16, color: c.ink2))),
            ),
          for (final e in byMeeting.entries) ...[
            SectionTitle(e.key.title, mark: TitleMark.task),
            box(e.value),
          ],
          if (done.isNotEmpty) ...[
            const SectionTitle('Done'),
            box(done, showMeeting: true),
          ],
        ],
      ),
    );
  }
}

/// A text tab with a 2 px red underline when selected.
class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 44,
          margin: const EdgeInsets.only(right: 22),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: selected ? c.accent : const Color(0x00000000), width: 2)),
          ),
          child: Text(label, style: archivo(15.5, weight: 600, color: selected ? c.ink : c.ink2)),
        ),
      ),
    );
  }
}
