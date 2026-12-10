import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/profile_select/profile_select_screen.dart';
import 'package:smart_kids_doodle/features/splash/splash_screen.dart';
import 'package:smart_kids_doodle/features/trace/trace_screen.dart';

const _openRoutes = {'/', '/profiles'};

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirects whenever the active child changes.
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(activeProfileProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);

  return GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) {
      final hasProfile = ref.read(activeProfileProvider).value != null;
      if (!hasProfile && !_openRoutes.contains(state.uri.path)) {
        return '/profiles';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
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
