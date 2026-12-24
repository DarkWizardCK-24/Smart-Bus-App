import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/app_theme.dart';
import 'package:smartbus/ui/routes/app_router.dart';

class SmartBusApp extends ConsumerWidget {
  const SmartBusApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'SmartBus',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // One light theme only: no darkTheme, no ThemeMode.system.
      themeMode: ThemeMode.light,
      routerConfig: router,
      builder: (context, child) {
        // Respect user text scaling but keep layouts intact.
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: mq.textScaler.clamp(minScaleFactor: 1, maxScaleFactor: 1.3),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
