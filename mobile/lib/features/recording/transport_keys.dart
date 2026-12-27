import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

/// Each key keeps its physical position, even when unavailable.
class TransportKeys extends StatelessWidget {
  const TransportKeys({
    super.key,
    required this.active,
    required this.running,
    required this.busy,
    required this.start,
    required this.pause,
    required this.resume,
    required this.stop,
  });

  final bool active, running, busy;
  final VoidCallback start, pause, resume, stop;

  @override
  Widget build(BuildContext context) {
    final paused = active && !running;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xff282623),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: RemboColors.of(context).tech),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(children: [
        Expanded(child: _Key(
          label: 'Record', icon: Icons.circle, red: true, down: active,
          onTap: active || busy ? null : start,
        )),
        const SizedBox(width: 4),
        Expanded(child: _Key(
          label: paused ? 'Resume' : 'Pause',
          icon: paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
          down: paused,
          onTap: !active || busy ? null : paused ? resume : pause,
        )),
        const SizedBox(width: 4),
        Expanded(child: _Key(
          label: 'Stop', icon: Icons.stop_rounded,
          onTap: !active || busy ? null : stop,
        )),
      ]),
    );
  }
}

class _Key extends StatefulWidget {
  const _Key({required this.label, required this.icon, required this.onTap,
    this.red = false, this.down = false});

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool red, down;

  @override
  State<_Key> createState() => _KeyState();
}

class _KeyState extends State<_Key> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final red = widget.red;
    final down = widget.down || _pressed;
    final enabled = widget.onTap != null;
    final ink = red ? const Color(0xfffff4dc) :
        enabled || down ? const Color(0xff282623) : const Color(0xff827e74);
    final face = red ? const Color(0xffcd4223) : const Color(0xfff2ebdb);
    final base = red ? const Color(0xff802b1a) : const Color(0xffaaa08e);
    const radius = BorderRadius.all(Radius.circular(7));
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.down,
      child: Material(
        color: base,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onHighlightChanged: (value) => setState(() => _pressed = value),
          onTap: !enabled ? null : () {
            HapticFeedback.selectionClick();
            widget.onTap!();
          },
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 80),
            padding: EdgeInsets.only(top: down ? 6 : 0, bottom: down ? 1 : 7),
            child: Container(
              height: 72,
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: const Color(0x66ffffff)),
                gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Color.lerp(face, base, down ? .45 : .08)!, face, Color.lerp(face, base, .22)!],
                ),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                SizedBox(height: 30, child: Icon(widget.icon, color: ink, size: red ? 19 : 29)),
                const SizedBox(height: 3),
                FittedBox(child: Text(widget.label, style: archivo(15, weight: 680, color: ink))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
