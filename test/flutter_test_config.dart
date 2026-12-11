import 'dart:async';

import 'package:smart_kids_doodle/core/widgets/game_motion.dart';

/// Runs before every test file: looping background motion never settles, so
/// it is turned off for `pumpAndSettle`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  ambientMotionEnabled = false;
  await testMain();
}
