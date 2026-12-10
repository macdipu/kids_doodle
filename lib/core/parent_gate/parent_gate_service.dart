import 'dart:async';
import 'dart:math';

/// "Type twenty-four": a challenge a child who cannot read cannot pass.
class GateChallenge {
  const GateChallenge(this.answer);

  final int answer;

  String get prompt => 'Type ${numberToWords(answer)}';
}

enum GateStatus { passed, wrong, lockedOut }

class GateResult {
  const GateResult(this.status, {this.attemptsLeft = 0});

  final GateStatus status;
  final int attemptsLeft;
}

const _ones = [
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
  'eleven',
  'twelve',
  'thirteen',
  'fourteen',
  'fifteen',
  'sixteen',
  'seventeen',
  'eighteen',
  'nineteen',
];
const _tens = [
  '',
  '',
  'twenty',
  'thirty',
  'forty',
  'fifty',
  'sixty',
  'seventy',
  'eighty',
  'ninety',
];

/// English words for 0..99 (hyphenated, e.g. `twenty-four`).
String numberToWords(int n) {
  assert(n >= 0 && n < 100, 'only 0..99 supported');
  if (n < 20) return _ones[n];
  final t = _tens[n ~/ 10];
  return n % 10 == 0 ? t : '$t-${_ones[n % 10]}';
}

/// Where the lockout is kept so restarting the app does not clear it.
abstract class GateLockoutStore {
  Future<DateTime?> load();

  Future<void> save(DateTime? lockedUntil);
}

/// FR-PAR-01: gate for every grown-up area. Three wrong answers lock it for
/// 60 s. A pass stays fresh for 5 min so `/parent/*` can be browsed.
class ParentGateService {
  ParentGateService({Random? random, DateTime Function()? clock, this._store})
    : _random = random ?? Random.secure(),
      _clock = clock ?? DateTime.now {
    newChallenge();
  }

  static const maxFails = 3;
  static const lockout = Duration(seconds: 60);
  static const freshFor = Duration(minutes: 5);

  final Random _random;
  final DateTime Function() _clock;
  final GateLockoutStore? _store;

  late GateChallenge _challenge;
  int _fails = 0;
  DateTime? _lockedUntil;
  DateTime? _passedAt;

  GateChallenge get challenge => _challenge;

  /// Loads a saved lockout (call before showing the gate). A lockout that
  /// has already run out is forgotten.
  Future<void> restore() async {
    try {
      final saved = await _store?.load();
      if (saved != null && saved.isAfter(_clock())) _lockedUntil = saved;
    } on Object {
      // Not being able to read it only means no lockout carries over.
    }
  }

  void _persist(DateTime? until) {
    final store = _store;
    if (store == null) return;
    try {
      unawaited(store.save(until).catchError((Object _) {}));
    } on Object {
      // A lockout that cannot be saved still applies until the app closes.
    }
  }

  /// New challenge between 10 and 99.
  GateChallenge newChallenge() =>
      _challenge = GateChallenge(10 + _random.nextInt(90));

  bool get isLockedOut {
    final until = _lockedUntil;
    return until != null && _clock().isBefore(until);
  }

  Duration get lockoutRemaining {
    final until = _lockedUntil;
    if (until == null) return Duration.zero;
    final left = until.difference(_clock());
    return left.isNegative ? Duration.zero : left;
  }

  /// True within [freshFor] of the last successful pass.
  bool get isFresh {
    final at = _passedAt;
    return at != null && _clock().difference(at) < freshFor;
  }

  GateResult verify(String input) {
    if (isLockedOut) return const GateResult(GateStatus.lockedOut);
    if (int.tryParse(input) == _challenge.answer) {
      _fails = 0;
      if (_lockedUntil != null) _persist(null);
      _lockedUntil = null;
      _passedAt = _clock();
      newChallenge();
      return const GateResult(GateStatus.passed);
    }
    _fails++;
    newChallenge();
    if (_fails >= maxFails) {
      _fails = 0;
      _lockedUntil = _clock().add(lockout);
      _persist(_lockedUntil);
      return const GateResult(GateStatus.lockedOut);
    }
    return GateResult(GateStatus.wrong, attemptsLeft: maxFails - _fails);
  }

  /// Ends the fresh window (e.g. leaving the Parent Zone).
  void revoke() => _passedAt = null;
}
