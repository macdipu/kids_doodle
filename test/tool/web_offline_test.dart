import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';

import '../../tool/web_offline.dart';

/// The web build works offline (hard rule 1, NFR-06/07, ADR-065): the
/// database files ship in `web/`, fonts are bundled, and nothing points the
/// engine at Google's CDN. When `build/web` exists (after
/// `dart run tool/build_web.dart`) the built site is scanned too.
void main() {
  test('web/ has the pinned sqlite3.wasm and a drift worker', () {
    expect(checkDatabaseFiles('web'), isEmpty);
  });

  test('the web database is opened from files next to the page', () {
    final options = AppDatabase.webOptions;
    expect(options.sqlite3Wasm.toString(), 'sqlite3.wasm');
    expect(options.driftWorker.toString(), 'drift_worker.js');
    expect(File('web/${options.sqlite3Wasm}').existsSync(), isTrue);
    expect(File('web/${options.driftWorker}').existsSync(), isTrue);
  });

  test('fallback fonts are never fetched from fonts.gstatic.com', () {
    final boot = File('web/flutter_bootstrap.js').readAsStringSync();
    expect(boot, contains('{{flutter_build_config}}'));
    expect(
      RegExp(r'''fontFallbackBaseUrl:\s*["'](?!https?:)''').hasMatch(boot),
      isTrue,
    );
  });

  test('Roboto is bundled with its licence', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- family: Roboto'));
    for (final m in RegExp(
      r'asset: (assets/fonts/roboto/\S+)',
    ).allMatches(pubspec)) {
      expect(File(m.group(1)!).existsSync(), isTrue, reason: m.group(1));
    }
    expect(File('assets/fonts/roboto/LICENSE.txt').existsSync(), isTrue);
    expect(pubspec, contains('- assets/fonts/roboto/LICENSE.txt'));
  });

  test(
    'built site fetches nothing from Google',
    () {
      expect(checkBuiltSite('build/web'), isEmpty);
      expect(checkDatabaseFiles('build/web'), isEmpty);
    },
    skip: File('build/web/flutter_bootstrap.js').existsSync()
        ? false
        : 'no build/web; run dart run tool/build_web.dart',
  );
}
