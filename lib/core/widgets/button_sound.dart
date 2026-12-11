import 'package:flutter/widgets.dart';

/// Gives game buttons below it a sound to play on each press (the click
/// of ADR-049). The app puts one above every screen; widgets built without
/// it (tests, previews) stay silent.
class ButtonSound extends InheritedWidget {
  const ButtonSound({required this.onPress, required super.child, super.key});

  final VoidCallback onPress;

  /// The press sound in scope, or null.
  static VoidCallback? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ButtonSound>()?.onPress;

  @override
  bool updateShouldNotify(ButtonSound oldWidget) => false;
}
