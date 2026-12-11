import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';

void main() {
  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    // Roboto is bundled so the web build never fetches it (ADR-065); its
    // Apache 2.0 licence ships beside it and is listed with the others.
    LicenseRegistry.addLicense(() async* {
      final text = await rootBundle.loadString(
        'assets/fonts/roboto/LICENSE.txt',
      );
      yield LicenseEntryWithLineBreaks(const ['Roboto'], text);
    });
    FlutterError.onError = (details) {
      // Never show errors to a child; log locally (see docs/TESTING.md).
      debugPrint('FlutterError: ${details.exceptionAsString()}');
    };
    runApp(const ProviderScope(child: App()));
  }, (error, stack) => debugPrint('Uncaught: $error'));
}
