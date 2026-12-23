import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'router.dart';

class RemboApp extends StatelessWidget {
  const RemboApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Rembo',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: ThemeMode.system, // follows the phone's light/dark setting
        routerConfig: router,
        // In a desktop browser, show the app at phone size in the middle.
        builder: (context, child) {
          final size = MediaQuery.sizeOf(context);
          if (!kIsWeb || size.width < 600) return child!;
          final h = size.height.clamp(0, 844).toDouble();
          return ColoredBox(
            color: const Color(0xFF141210),
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(36),
                child: SizedBox(
                  width: 390,
                  height: h,
                  child: MediaQuery(data: MediaQuery.of(context).copyWith(size: Size(390, h)), child: child!),
                ),
              ),
            ),
          );
        },
      );
}
