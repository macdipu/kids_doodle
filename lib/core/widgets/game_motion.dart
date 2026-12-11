import 'package:material_ui/material_ui.dart';

/// Whether looping background motion (drifting clouds, bobbing islands,
/// pulsing buttons) may run. Tests turn it off in `flutter_test_config.dart`
/// so `pumpAndSettle` can settle; one-off entrance animations are not
/// affected.
bool ambientMotionEnabled = true;

/// True when looping motion should play here: it is enabled and neither the
/// platform nor the child's "reduce motion" setting has turned animations off
/// (the app maps that setting onto [MediaQueryData.disableAnimations]).
bool useAmbientMotion(BuildContext context) =>
    ambientMotionEnabled && !MediaQuery.disableAnimationsOf(context);
