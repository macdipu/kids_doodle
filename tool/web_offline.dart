// Checks that the web build works offline (hard rule 1, NFR-06/07, ADR-065):
// its database files are in `web/` and the built site fetches nothing from
// Google's CDN. Used by `tool/build_web.dart` and `test/tool/web_offline_test.dart`.
import 'dart:io';

import 'package:crypto/crypto.dart';

/// The `sqlite3` package version `web/sqlite3.wasm` was taken from. Must
/// match `pubspec.lock`: the Dart bindings and the WebAssembly module are
/// built together.
const sqlite3Version = '3.9.3';

/// Where `web/sqlite3.wasm` came from: the official release of the sqlite3
/// package (simolus3/sqlite3.dart) for [sqlite3Version].
const sqlite3WasmUrl =
    'https://github.com/simolus3/sqlite3.dart/releases/download/'
    'sqlite3-$sqlite3Version/sqlite3.wasm';

/// sha256 of that file. The same hash is pinned by the package itself
/// (`lib/src/hook/asset_hashes.dart` in sqlite3 3.9.3).
const sqlite3WasmSha256 =
    'e7451780e78c56ff864fe9317a0fbcd6aeb2e8de3beba7f5efd963202f7ec3d9';

/// The only Google CDN URLs allowed to appear in the build: defaults inside
/// Flutter's own loader and engine that the build switches off
/// (`useLocalCanvasKit` from `--no-web-resources-cdn`, and
/// `fontFallbackBaseUrl` set in `web/flutter_bootstrap.js`). Keyed by file.
const allowedDeadDefaults = <String, List<String>>{
  'flutter.js': ['https://www.gstatic.com/flutter-canvaskit'],
  'flutter_bootstrap.js': ['https://www.gstatic.com/flutter-canvaskit'],
  'main.dart.js': ['https://fonts.gstatic.com/s/'],
  'main.dart.mjs': ['https://fonts.gstatic.com/s/'],
};

final _cdnUrl = RegExp(
  r'''https?://[A-Za-z0-9.-]*(gstatic\.com|googleapis\.com)[^\s"'`)\\]*''',
);

/// Reads the locked version of [package] from `pubspec.lock`.
String? lockedVersion(String package, {String lockPath = 'pubspec.lock'}) {
  final lines = File(lockPath).readAsLinesSync();
  final start = lines.indexOf('  $package:');
  if (start < 0) return null;
  for (var i = start + 1; i < lines.length; i++) {
    final line = lines[i];
    if (line.startsWith('  ') && !line.startsWith('    ')) break;
    final m = RegExp(r'^\s+version: "(.+)"$').firstMatch(line);
    if (m != null) return m.group(1);
  }
  return null;
}

/// Problems with the database files in [webDir] (`web/` or `build/web`).
List<String> checkDatabaseFiles(String webDir) {
  final problems = <String>[];
  final locked = lockedVersion('sqlite3');
  if (locked != sqlite3Version) {
    problems.add(
      'pubspec.lock has sqlite3 $locked but web/sqlite3.wasm is from '
      '$sqlite3Version: take sqlite3.wasm from the sqlite3-$locked release '
      'of simolus3/sqlite3.dart and update tool/web_offline.dart and ADR-065',
    );
  }
  final wasm = File('$webDir/sqlite3.wasm');
  if (!wasm.existsSync()) {
    problems.add('$webDir/sqlite3.wasm is missing (source: $sqlite3WasmUrl)');
  } else {
    final hash = sha256.convert(wasm.readAsBytesSync()).toString();
    if (hash != sqlite3WasmSha256) {
      problems.add(
        '$webDir/sqlite3.wasm has sha256 $hash, expected $sqlite3WasmSha256',
      );
    }
  }
  final worker = File('$webDir/drift_worker.js');
  if (!worker.existsSync() || worker.lengthSync() == 0) {
    problems.add(
      '$webDir/drift_worker.js is missing: run dart run tool/build_web.dart',
    );
  }
  return problems;
}

/// Problems that would make the built site in [buildDir] fetch from Google:
/// CanvasKit from the CDN, Roboto or fallback fonts from fonts.gstatic.com,
/// or any other gstatic/googleapis URL not in [allowedDeadDefaults].
List<String> checkBuiltSite(String buildDir) {
  final problems = <String>[];
  final bootstrap = File('$buildDir/flutter_bootstrap.js');
  if (!bootstrap.existsSync()) {
    return ['$buildDir/flutter_bootstrap.js is missing: build the web app'];
  }
  final boot = bootstrap.readAsStringSync();
  if (!boot.contains('"useLocalCanvasKit":true')) {
    problems.add(
      'CanvasKit loads from www.gstatic.com: build with --no-web-resources-cdn',
    );
  }
  if (!RegExp(r'''fontFallbackBaseUrl:\s*["'](?!https?:)''').hasMatch(boot)) {
    problems.add(
      'fontFallbackBaseUrl is not set to a local path in flutter_bootstrap.js',
    );
  }
  final manifest = File('$buildDir/assets/FontManifest.json');
  if (!manifest.existsSync() ||
      !manifest.readAsStringSync().contains('"family":"Roboto"')) {
    problems.add(
      'no bundled Roboto: the web engine would download it from '
      'fonts.gstatic.com',
    );
  }
  for (final entity in Directory(buildDir).listSync(recursive: true)) {
    if (entity is! File) continue;
    final path = entity.path.replaceAll(r'\', '/');
    if (!RegExp(r'\.(js|mjs|html|json|css)$').hasMatch(path)) continue;
    final name = path.substring(buildDir.length + 1);
    final allowed = allowedDeadDefaults[name] ?? const <String>[];
    for (final m in _cdnUrl.allMatches(entity.readAsStringSync())) {
      if (!allowed.contains(m.group(0))) {
        problems.add('$name references ${m.group(0)}');
      }
    }
  }
  return problems;
}
