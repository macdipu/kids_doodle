import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/router.dart';
import 'package:smart_kids_doodle/core/screen_time/screen_time_providers.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Starts counting screen time for the active child (FR-PAR-04).
    ref.watch(screenTimeTrackerProvider);
    return MaterialApp.router(
      title: 'Smart Kids Doodle',
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
