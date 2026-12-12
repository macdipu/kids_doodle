import 'package:material_ui/material_ui.dart';

/// How long a new screen takes to arrive (NFR-03 < 300 ms, ADR-072).
const Duration kKidTransitionDuration = Duration(milliseconds: 220);

/// How long a screen takes to leave on back.
const Duration kKidReverseTransitionDuration = Duration(milliseconds: 180);

/// The one page transition for every platform (ADR-072): the new screen
/// fades in while growing from 96 % to full size. Short and gentle, with no
/// sideways slide a child could read as a swipe, and the same on Android,
/// iOS and the web.
class KidPageTransitionsBuilder extends PageTransitionsBuilder {
  const KidPageTransitionsBuilder();

  static final Animatable<double> _fade = CurveTween(curve: Curves.easeOut);
  static final Animatable<double> _scale = Tween<double>(
    begin: 0.96,
    end: 1,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  @override
  Duration get transitionDuration => kKidTransitionDuration;

  @override
  Duration get reverseTransitionDuration => kKidReverseTransitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: animation.drive(_fade),
      child: ScaleTransition(scale: animation.drive(_scale), child: child),
    );
  }
}

/// [KidPageTransitionsBuilder] on every platform.
const PageTransitionsTheme kidPageTransitionsTheme = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: KidPageTransitionsBuilder(),
    TargetPlatform.iOS: KidPageTransitionsBuilder(),
    TargetPlatform.macOS: KidPageTransitionsBuilder(),
    TargetPlatform.windows: KidPageTransitionsBuilder(),
    TargetPlatform.linux: KidPageTransitionsBuilder(),
    TargetPlatform.fuchsia: KidPageTransitionsBuilder(),
  },
);
