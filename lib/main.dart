import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';

void main() {
  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = (details) {
      // Never show errors to a child; log locally (see docs/TESTING.md).
      debugPrint('FlutterError: ${details.exceptionAsString()}');
    };
    runApp(const ProviderScope(child: App()));
  }, (error, stack) => debugPrint('Uncaught: $error'));
}
