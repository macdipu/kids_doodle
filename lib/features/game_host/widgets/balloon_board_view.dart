import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/games/balloon_pop.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';

const balloonBoardKey = Key('balloon_board');

/// Balloon pop: the called letter or number at the top (a tap says it
/// again) and balloons rising below. A touch pops the balloon under it if it
/// carries the called card; another balloon wobbles. After a second miss a
/// right balloon glows.
class BalloonBoardView extends ConsumerStatefulWidget {
  const BalloonBoardView({required this.controller, super.key});

  final GameHostController controller;

  @override
  ConsumerState<BalloonBoardView> createState() => BalloonBoardViewState();
}

class BalloonBoardViewState extends ConsumerState<BalloonBoardView>
    with SingleTickerProviderStateMixin {
  /// Seconds since the round started: where the balloons are now.
  double get time => _time.value;

  late final Ticker _ticker;
  final _time = ValueNotifier<double>(0);
  BalloonPopRound? _round;
  Duration _start = Duration.zero;
  Duration _now = Duration.zero;

  /// When each balloon popped or was tapped by mistake (seconds).
  final _popped = <int, double>{};
  final _wobble = <int, double>{};

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      _now = elapsed;
      _time.value = (elapsed - _start).inMicroseconds / 1e6;
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent e) {
    final round = widget.controller.balloons;
    if (round == null) return;
    final t = _time.value;
    final i = round.hit(e.localPosition, t);
    if (i < 0) return;
    switch (widget.controller.tapBalloon(i)) {
      case BalloonTap.correct:
        _popped[i] = t;
      case BalloonTap.wrong:
        _wobble[i] = t;
      case BalloonTap.ignored:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: widget.controller.repaint,
    builder: (context, _, _) {
      final round = widget.controller.balloons;
      if (round == null) return const SizedBox.shrink(key: balloonBoardKey);
      if (!identical(round, _round)) {
        // A new round: balloons start again from the bottom.
        _round = round;
        _start = _now;
        _time.value = 0;
        _popped.clear();
        _wobble.clear();
      }
      final repo = ref.watch(contentRepositoryProvider).value;
      final hint = widget.controller.session?.hintPieceId;
      return Stack(
        key: balloonBoardKey,
        children: [
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: _down,
              child: CustomPaint(
                painter: _BalloonPainter(
                  round: round,
                  time: _time,
                  popped: _popped,
                  wobble: _wobble,
                  hint: hint,
                  label: (id) => repo?.card(id)?.display ?? '',
                ),
              ),
            ),
          ),
          Positioned.fromRect(
            rect: round.targetRect.deflate(8),
            child: GestureDetector(
              key: const Key('balloon_target'),
              behavior: HitTestBehavior.opaque,
              onTap: widget.controller.sayWord,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: GameColors.orange,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.white, width: 5),
                    boxShadow: [
                      BoxShadow(
                        color: GameColors.darken(GameColors.orange),
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 8,
                    ),
                    child: switch (repo?.card(round.target)) {
                      final card? => FittedBox(
                        child: CardFace(card, plain: true, size: 64),
                      ),
                      null => const Icon(
                        Icons.volume_up_rounded,
                        size: 56,
                        color: Colors.white,
                      ),
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _BalloonPainter extends CustomPainter {
  _BalloonPainter({
    required this.round,
    required this.time,
    required this.popped,
    required this.wobble,
    required this.hint,
    required this.label,
  }) : super(repaint: time);

  final BalloonPopRound round;
  final ValueNotifier<double> time;
  final Map<int, double> popped;
  final Map<int, double> wobble;
  final String? hint;
  final String Function(String cardId) label;

  static const List<Color> _colors = [
    GameColors.red,
    GameColors.blue,
    GameColors.green,
    GameColors.purple,
    GameColors.orange,
    GameColors.pink,
  ];

  /// How long a pop burst shows (seconds).
  static const burst = 0.35;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    canvas.clipRect(Offset.zero & size);
    for (var i = 0; i < round.balloons.length; i++) {
      final b = round.balloons[i];
      final c = round.centerAt(i, t);
      final color = _colors[b.color % _colors.length];
      final poppedAt = popped[i];
      if (round.popped.contains(i)) {
        // A short burst of bits where it popped, then nothing.
        final age = t - (poppedAt ?? -1);
        if (poppedAt == null || age > burst) continue;
        final p = Paint()..color = color.withValues(alpha: 1 - age / burst);
        for (var k = 0; k < 8; k++) {
          final a = k * pi / 4;
          final d = round.size * (0.3 + age * 2.2);
          canvas.drawCircle(
            c + Offset(cos(a) * d, sin(a) * d),
            round.size * 0.07,
            p,
          );
        }
        continue;
      }
      // A wrong tap shakes it for a moment.
      final w = wobble[i];
      final shake = w != null && t - w < 0.4
          ? sin((t - w) * 50) * round.size * 0.08
          : 0.0;
      final center = c.translate(shake, 0);
      final rect = Rect.fromCenter(
        center: center,
        width: round.size,
        height: round.size * 1.25,
      );
      // String, knot, body, shine.
      final string = Paint()
        ..color = const Color(0x99000000)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas
        ..drawPath(
          Path()
            ..moveTo(center.dx, rect.bottom)
            ..quadraticBezierTo(
              center.dx + round.size * 0.15,
              rect.bottom + round.size * 0.3,
              center.dx,
              rect.bottom + round.size * 0.55,
            ),
          string,
        )
        ..drawPath(
          Path()
            ..moveTo(center.dx, rect.bottom - 4)
            ..lineTo(center.dx - 8, rect.bottom + 8)
            ..lineTo(center.dx + 8, rect.bottom + 8)
            ..close(),
          Paint()..color = GameColors.darken(color),
        );
      if (b.id == hint) {
        canvas.drawOval(
          rect.inflate(10),
          Paint()
            ..color = const Color(0xAAFFB300)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
        );
      }
      canvas
        ..drawOval(rect, Paint()..color = color)
        ..drawOval(
          Rect.fromCenter(
            center: rect.topLeft + Offset(rect.width * 0.3, rect.height * 0.25),
            width: rect.width * 0.18,
            height: rect.height * 0.22,
          ),
          Paint()..color = const Color(0x66FFFFFF),
        );
      final text = TextPainter(
        text: TextSpan(
          text: label(b.cardId),
          style: TextStyle(
            color: Colors.white,
            fontSize: round.size * 0.5,
            fontWeight: FontWeight.w900,
            shadows: [Shadow(color: GameColors.darken(color), blurRadius: 2)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: rect.width);
      text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
    }
  }

  @override
  bool shouldRepaint(_BalloonPainter old) =>
      old.round != round || old.hint != hint;
}
