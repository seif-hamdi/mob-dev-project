import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../data/models.dart';
import '../providers.dart';

/// One task: checkbox, text, "who · due", avatar. Tapping the checkbox saves
/// immediately (through [MeetingActions.toggleTask]).
class TaskTile extends ConsumerWidget {
  const TaskTile({
    super.key,
    required this.meeting,
    required this.index,
    this.showMeeting = false,
    this.last = false,
  });
  final Meeting meeting;
  final int index;
  final bool showMeeting;
  final bool last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = RemboColors.of(context);
    final t = meeting.tasks[index];
    // The owner's name is written out (there are no avatars in this design).
    final sub = [
      t.owner ?? 'No owner named',
      if (!t.done && t.due != null) 'due ${t.due!.toLowerCase() == 'tomorrow' ? 'tomorrow' : t.due}',
    ].join(', ');
    return Container(
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: c.line))),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Semantics(
          checked: t.done,
          label: t.text,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.selectionClick();
              ref.read(meetingActionsProvider).toggleTask(meeting.id, index);
            },
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: t.done ? c.ink : const Color(0x00000000),
                    border: Border.all(color: c.ink),
                  ),
                  child: t.done ? Icon(Icons.check_rounded, size: 16, color: c.bg) : null,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                t.text,
                style: archivo(16, weight: 500, height: 1.3, color: t.done ? c.ink2 : c.ink)
                    .copyWith(decoration: t.done ? TextDecoration.lineThrough : null),
              ),
              Text(sub, style: archivo(14, color: c.ink2)),
              if (showMeeting) Text(meeting.title, style: archivo(14, color: c.ink2)),
            ]),
          ),
        ),
      ]),
    );
  }
}
