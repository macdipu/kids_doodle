import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/screen_time/screen_time_providers.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_items_screen.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_menu_screen.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_screen.dart';
import 'package:smart_kids_doodle/features/drawing/drawing_screen.dart';
import 'package:smart_kids_doodle/features/gallery/gallery_screen.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_screen.dart';
import 'package:smart_kids_doodle/features/home_map/home_map_screen.dart';
import 'package:smart_kids_doodle/features/item_hub/item_hub_screen.dart';
import 'package:smart_kids_doodle/features/item_picker/item_picker_screen.dart';
import 'package:smart_kids_doodle/features/meet/meet_screen.dart';
import 'package:smart_kids_doodle/features/parent_gate/parent_gate_screen.dart';
import 'package:smart_kids_doodle/features/parent_zone/backup_screen.dart';
import 'package:smart_kids_doodle/features/parent_zone/child_artwork_screen.dart';
import 'package:smart_kids_doodle/features/parent_zone/child_settings_screen.dart';
import 'package:smart_kids_doodle/features/parent_zone/parent_zone_screen.dart';
import 'package:smart_kids_doodle/features/parent_zone/print_sheets_screen.dart';
import 'package:smart_kids_doodle/features/parent_zone/privacy_policy_screen.dart';
import 'package:smart_kids_doodle/features/parent_zone/progress_report_screen.dart';
import 'package:smart_kids_doodle/features/profile_select/profile_select_screen.dart';
import 'package:smart_kids_doodle/features/reward/reward_screen.dart';
import 'package:smart_kids_doodle/features/splash/splash_screen.dart';
import 'package:smart_kids_doodle/features/sticker_book/sticker_book_screen.dart';
import 'package:smart_kids_doodle/features/times_up/times_up_screen.dart';
import 'package:smart_kids_doodle/features/trace/trace_screen.dart';
import 'package:smart_kids_doodle/features/wardrobe/wardrobe_screen.dart';
import 'package:smart_kids_doodle/features/watch/watch_screen.dart';

const _openRoutes = {'/', '/profiles', '/gate'};

/// Where a child can still go once today's time is up.
const _timesUpRoutes = {'/', '/profiles', '/gate', '/timesup'};

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirects whenever the active child changes.
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(activeProfileProvider, (_, _) => refresh.value++)
    ..listen(timesUpProvider, (_, _) => refresh.value++)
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
      // Daily limit reached: only the rest screen, profile select and the
      // gate stay reachable (FR-PAR-04).
      if (hasProfile &&
          ref.read(timesUpProvider) &&
          !_timesUpRoutes.contains(path)) {
        return '/timesup';
      }
      // Leaving the rest screen once time is no longer up (parent raised the
      // limit, or a new day) goes back to the map.
      if (path == '/timesup' && !ref.read(timesUpProvider)) return '/home';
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
        path: '/parent/backup',
        builder: (context, state) => const BackupScreen(),
      ),
      GoRoute(
        path: '/parent/print',
        builder: (context, state) => const PrintSheetsScreen(),
      ),
      GoRoute(
        path: '/parent/privacy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: '/parent/child/:id/art',
        builder: (context, state) =>
            ChildArtworkScreen(profileId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/parent/child/:id/report',
        builder: (context, state) =>
            ProgressReportScreen(profileId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/parent/child/:id',
        builder: (context, state) =>
            ChildSettingsScreen(profileId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/profiles',
        builder: (context, state) => const ProfileSelectScreen(),
      ),
      GoRoute(
        path: '/timesup',
        builder: (context, state) => const TimesUpScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeMapScreen(),
      ),
      GoRoute(
        path: '/coloring/:pageId',
        builder: (context, state) => ColoringScreen(
          pageId: state.pathParameters['pageId']!,
          cardId: state.uri.queryParameters['card'],
        ),
      ),
      GoRoute(
        path: '/draw/:id',
        builder: (context, state) =>
            DrawingScreen(artworkId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/gallery',
        builder: (context, state) => const GalleryScreen(),
      ),
      GoRoute(
        path: '/reward',
        builder: (context, state) => const RewardScreen(),
      ),
      GoRoute(
        path: '/stickers',
        builder: (context, state) => const StickerBookScreen(),
      ),
      GoRoute(
        path: '/wardrobe',
        builder: (context, state) => const WardrobeScreen(),
      ),
      GoRoute(
        path: '/world/:worldId/items',
        builder: (context, state) => ItemPickerScreen(
          world:
              WorldId.values.asNameMap()[state.pathParameters['worldId']] ??
              WorldId.abcForest,
        ),
      ),
      GoRoute(
        path: '/activities',
        builder: (context, state) => const ActivityMenuScreen(),
      ),
      GoRoute(
        path: '/activities/:step',
        builder: (context, state) => ActivityItemsScreen(
          step:
              StepType.values.asNameMap()[state.pathParameters['step']] ??
              StepType.dotTrace,
          group: state.uri.queryParameters['group'],
        ),
      ),
      GoRoute(
        path: '/card/:cardId',
        builder: (context, state) =>
            ItemHubScreen(cardId: state.pathParameters['cardId']!),
      ),
      GoRoute(
        path: '/card/:cardId/meet',
        builder: (context, state) =>
            MeetScreen(cardId: state.pathParameters['cardId']!),
      ),
      GoRoute(
        path: '/card/:cardId/watch',
        builder: (context, state) =>
            WatchScreen(cardId: state.pathParameters['cardId']!),
      ),
      GoRoute(
        path: '/card/:cardId/play',
        builder: (context, state) =>
            GameHostScreen(cardId: state.pathParameters['cardId']!),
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
