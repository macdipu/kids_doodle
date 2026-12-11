import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/button_sound.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';

/// A chunky "candy" button: a glossy face on a darker base that sinks when
/// pressed, like a button in a game. Icon only (no text for children).
///
/// [width] and [height] are the whole touch area, base included, so a
/// 72 × 72 button keeps a 72 dp target (rule 4). A null [onPressed] greys
/// it out.
class GameButton extends StatefulWidget {
  const GameButton({
    required this.onPressed,
    this.icon,
    this.child,
    this.color = GameColors.orange,
    this.width = 72,
    this.height = 72,
    this.circle = false,
    this.iconSize,
    this.semanticLabel,
    super.key,
  }) : assert(icon != null || child != null, 'give an icon or a child');

  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? child;
  final Color color;
  final double width;
  final double height;
  final bool circle;
  final double? iconSize;
  final String? semanticLabel;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _down = false;

  bool get _enabled => widget.onPressed != null;

  void _setDown(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final color = _enabled ? widget.color : GameColors.grey;
    final edge = GameColors.darken(color, 0.18);
    final depth = (widget.height * 0.1).clamp(4.0, 10.0);
    final faceHeight = widget.height - depth;
    final radius = widget.circle
        ? BorderRadius.circular(widget.width)
        : BorderRadius.circular((faceHeight * 0.32).clamp(12.0, 32.0));
    final sunk = _down ? depth * 0.75 : 0.0;
    final iconSize = widget.iconSize ?? faceHeight * 0.55;

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setDown(true) : null,
        onTapUp: _enabled ? (_) => _setDown(false) : null,
        // A disabled button joins no gesture, so a parent can still take
        // the tap (the hub answers a locked step).
        onTapCancel: _enabled ? () => _setDown(false) : null,
        onTap: _enabled
            ? () {
                HapticFeedback.selectionClick().ignore();
                ButtonSound.maybeOf(context)?.call();
                widget.onPressed!();
              }
            : null,
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: Stack(
            children: [
              // Base: the darker underside that shows below the face.
              Positioned(
                left: 0,
                right: 0,
                top: depth,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: edge,
                    borderRadius: radius,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 70),
                left: 0,
                right: 0,
                top: sunk,
                height: faceHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [GameColors.lighten(color, 0.08), color],
                    ),
                    border: Border.all(
                      color: GameColors.lighten(color, 0.22),
                      width: 2.5,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Gloss across the top of the face.
                      Positioned(
                        top: faceHeight * 0.08,
                        left: widget.width * 0.16,
                        right: widget.width * 0.16,
                        height: faceHeight * 0.22,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0x55FFFFFF),
                            borderRadius: BorderRadius.circular(faceHeight),
                          ),
                        ),
                      ),
                      widget.child ??
                          Icon(
                            widget.icon,
                            size: iconSize,
                            color: Colors.white,
                            shadows: [
                              Shadow(color: edge, offset: const Offset(0, 2.5)),
                            ],
                          ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
