import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/parent_gate/parent_gate_screen.dart';
import 'package:smart_kids_doodle/features/parent_zone/parent_zone_screen.dart';
import 'package:smart_kids_doodle/features/profile_select/profile_select_screen.dart';
import 'package:smart_kids_doodle/features/splash/splash_screen.dart';
import 'package:smart_kids_doodle/features/trace/trace_screen.dart';

const _openRoutes = {'/', '/profiles', '/gate'};

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirects whenever the active child changes.
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(activeProfileProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);

  return GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) {
      final path = state.uri.path;
      // Parent Zone needs a fresh gate pass, but not a child profile
      // (first-run setup creates the first profile).
      if (path.startsWith('/parent')) {
        final fresh = ref.read(parentGateServiceProvider).isFresh;
        return fresh ? null : '/gate?next=${Uri.encodeComponent(path)}';
      }
      final hasProfile = ref.read(activeProfileProvider).value != null;
      if (!hasProfile && !_openRoutes.contains(path)) {
        return '/profiles';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(
        path: '/gate',
        builder: (context, state) =>
            ParentGateScreen(next: state.uri.queryParameters['next']),
      ),
      GoRoute(
        path: '/parent',
        builder: (context, state) => const ParentZoneScreen(),
      ),
      GoRoute(
        path: '/profiles',
        builder: (context, state) => const ProfileSelectScreen(),
      ),
      GoRoute(
        path: '/card/:cardId/trace',
        builder: (context, state) => TraceScreen(
          cardId: state.pathParameters['cardId']!,
          mode:
              TraceMode.values.asNameMap()[state.uri.queryParameters['mode']] ??
              TraceMode.dotGuide,
        ),
      ),
    ],
  );
});
