import 'dart:async';

/// Starts a one-shot timer. Injected so tests can drive time themselves.
typedef StartTimer = Timer Function(Duration after, void Function() callback);

/// Calls [onIdle] when a game round has gone untouched for a while, backing
/// off so it never nags (ADR-070): after [delays] in turn (5 s, as the
/// trace idle hint, FR-TRC-04; then 8 s; then 15 s), then nothing more
/// until the next touch. A touch starts the wait from the first delay
/// again. Paused while the app is in the background or a dialog is up.
/// Pure Dart.
class IdlePrompter {
  IdlePrompter({
    required this.onIdle,
    this.delays = defaultDelays,
    StartTimer? startTimer,
  }) : _startTimer = startTimer ?? Timer.new;

  static const defaultDelays = [
    Duration(seconds: 5),
    Duration(seconds: 8),
    Duration(seconds: 15),
  ];

  /// Called with how many prompts this quiet spell has had (1, 2, 3...).
  final void Function(int count) onIdle;
  final List<Duration> delays;
  final StartTimer _startTimer;

  Timer? _timer;
  bool _running = false;
  bool _paused = false;
  int _fired = 0;

  /// Prompts given since the last touch (or round start).
  int get fired => _fired;

  /// A prompt is waiting to fire.
  bool get waiting => _timer?.isActive ?? false;

  /// The wait before the next prompt, or null when none will come.
  Duration? get nextDelay =>
      _running && !_paused && _fired < delays.length ? delays[_fired] : null;

  /// A round started: wait for the first delay.
  void start() {
    _running = true;
    _fired = 0;
    _arm();
  }

  /// The round is over (or the screen closed): no more prompts.
  void stop() {
    _running = false;
    _cancel();
  }

  /// Any touch: the quiet spell is over, the wait starts again.
  void touch() {
    _fired = 0;
    _arm();
  }

  /// The app went to the background or a dialog is up.
  void pause() {
    _paused = true;
    _cancel();
  }

  /// Back in view: the current wait starts again from the beginning.
  void resume() {
    if (!_paused) return;
    _paused = false;
    _arm();
  }

  void dispose() => stop();

  void _arm() {
    _cancel();
    final delay = nextDelay;
    if (delay == null) return;
    _timer = _startTimer(delay, () {
      _timer = null;
      _fired++;
      onIdle(_fired);
      _arm();
    });
  }

  void _cancel() {
    _timer?.cancel();
    _timer = null;
  }
}
