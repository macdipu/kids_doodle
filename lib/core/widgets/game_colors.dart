import 'package:material_ui/material_ui.dart';

/// Bright, saturated colours shared by every child screen, so menus look
/// like one game rather than a set of app pages.
abstract final class GameColors {
  static const green = Color(0xFF58CC02);
  static const blue = Color(0xFF1CB0F6);
  static const purple = Color(0xFFA560E8);
  static const pink = Color(0xFFFF6FAE);
  static const orange = Color(0xFFFF9600);
  static const red = Color(0xFFFF4B4B);
  static const yellow = Color(0xFFFFC800);
  static const teal = Color(0xFF00C2A8);
  static const grey = Color(0xFFB8C1CC);
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF3C3C3C);
  static const gold = Color(0xFFFFB300);

  /// Colours that tiles and buttons cycle through.
  static const List<Color> cycle = [
    green,
    blue,
    purple,
    pink,
    orange,
    teal,
    red,
    yellow,
  ];

  /// [c] made darker by [amount] (0–1), for button edges and shadows.
  static Color darken(Color c, [double amount = 0.25]) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }

  /// [c] made lighter by [amount] (0–1), for highlights.
  static Color lighten(Color c, [double amount = 0.15]) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
        .toColor();
  }
}
