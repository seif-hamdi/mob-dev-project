import 'package:go_router/go_router.dart';

import 'features/detail/detail_screen.dart';
import 'features/meetings/meetings_screen.dart';
import 'features/processing/processing_screen.dart';
import 'features/report/report_screen.dart';
import 'features/tasks/tasks_screen.dart';
import 'widgets/app_shell.dart';

/// All the screens and their addresses. `go_router` works like a website:
/// every screen has a path, and `context.go('/meeting/42')` opens it.
final router = GoRouter(
  initialLocation: '/',
  routes: [
    // The two tabs share the floating bar, so they live in a ShellRoute.
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (c, s) => const NoTransitionPage(child: MeetingsScreen()),
        ),
        GoRoute(
          path: '/tasks',
          pageBuilder: (c, s) => const NoTransitionPage(child: TasksScreen()),
        ),
      ],
    ),
    GoRoute(
      path: '/meeting/:id',
      builder: (c, s) => DetailScreen(id: s.pathParameters['id']!),
    ),
    GoRoute(
      path: '/processing/:id',
      builder: (c, s) => ProcessingScreen(id: s.pathParameters['id']!),
    ),
    GoRoute(
      path: '/report/:id',
      builder: (c, s) => ReportScreen(id: s.pathParameters['id']!),
    ),
  ],
);
