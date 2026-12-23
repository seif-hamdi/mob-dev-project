import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../features/import/import_sheet.dart';
import 'common.dart';

/// Wraps the two main tabs and floats the navigation bar over them:
/// a pill with Meetings / Tasks, and a round "+" that opens the import sheet.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    final path = GoRouterState.of(context).uri.path;
    final onTasks = path.startsWith('/tasks');
    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          Positioned.fill(child: child),
          const Positioned(left: 0, right: 0, bottom: 0, child: BottomFade()),
          Positioned(
            left: 24,
            right: 24,
            bottom: 24 + MediaQuery.paddingOf(context).bottom * .5,
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: c.bg,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: c.ink),
                    ),
                    child: Row(children: [
                      _Tab(Icons.album_outlined, 'Meetings', !onTasks, () => context.go('/')),
                      _Tab(Icons.check_circle_outline_rounded, 'Tasks', onTasks, () => context.go('/tasks')),
                    ]),
                  ),
                ),
                const SizedBox(width: 12),
                TapScale(
                  semanticLabel: 'Import a meeting',
                  onTap: () => showImportSheet(context),
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                    child: Icon(Icons.add_rounded, size: 30, color: c.onAccent),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab(this.icon, this.label, this.selected, this.onTap);
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            height: 60,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: selected ? c.accent : c.ink2),
                const SizedBox(height: 2),
                Text(label, style: archivo(12, weight: 600, color: selected ? c.accent : c.ink2)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
