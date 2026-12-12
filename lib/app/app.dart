import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/kid_page_transitions.dart';
import 'package:smart_kids_doodle/app/router.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/sfx.dart';
import 'package:smart_kids_doodle/core/progress/age_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/screen_time/screen_time_providers.dart';
import 'package:smart_kids_doodle/core/widgets/age_look.dart';
import 'package:smart_kids_doodle/core/widgets/button_sound.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';

/// Bright, rounded theme. Child screens draw their own game look; this
/// styles Parent Zone, the gate and dialogs to match.
final ThemeData appTheme = () {
  final scheme = ColorScheme.fromSeed(
    seedColor: GameColors.orange,
    dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
  );
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20),
  );
  return ThemeData(
    // Bundled in assets/fonts (ADR-065): the web build would otherwise
    // download Roboto from fonts.gstatic.com.
    fontFamily: 'Roboto',
    colorScheme: scheme,
    // One short fade-and-grow page transition everywhere (NFR-03, ADR-072).
    pageTransitionsTheme: kidPageTransitionsTheme,
    scaffoldBackgroundColor: const Color(0xFFFFF8EC),
    appBarTheme: const AppBarTheme(
      backgroundColor: GameColors.orange,
      foregroundColor: Colors.white,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w900,
        color: Colors.white,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFFFFE0B2), width: 2),
      ),
    ),
    listTileTheme: ListTileThemeData(shape: rounded),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: GameColors.orange,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 56),
        shape: rounded,
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 56),
        shape: rounded,
      ),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}();

/// Tells the music director where the child is, on every navigation.
final musicRouteProvider = Provider<void>((ref) {
  final director = ref.watch(musicDirectorProvider);
  final delegate = ref.watch(routerProvider).routerDelegate;
  void sync() => director.setLocation(delegate.currentConfiguration.uri.path);
  delegate.addListener(sync);
  ref.onDispose(() => delegate.removeListener(sync));
  sync();
});

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Starts counting screen time for the active child (FR-PAR-04).
    ref.watch(screenTimeTrackerProvider);
    // Background music follows the route (FR-AUD-02).
    ref.watch(musicRouteProvider);
    final reduceMotion =
        ref.watch(activeProfileProvider).value?.settings.reduceMotion ?? false;
    final age = ref.watch(ageRulesProvider);
    return MaterialApp.router(
      title: 'Smart Kids Doodle',
      debugShowCheckedModeBanner: false,
      // Bright, saturated colours so tool bars on activity screens match the
      // game look of the menus.
      theme: appTheme,
      routerConfig: ref.watch(routerProvider),
      // The child's "reduce motion" setting stills looping animations
      // everywhere, the same way the platform setting does.
      // Child screens grow and move by the child's age (ADR-029).
      builder: (context, child) => AgeLook(
        scale: age.uiScale,
        motion: age.motion,
        // Every game button clicks softly (ADR-049).
        child: ButtonSound(
          onPress: () => ref.read(sfxProvider).play(Sfx.click),
          child: reduceMotion
              ? MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(disableAnimations: true),
                  child: child!,
                )
              : child!,
        ),
      ),
    );
  }
}
