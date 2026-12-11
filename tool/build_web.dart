// Builds the offline web app (hard rule 1, NFR-06/07, ADR-065).
//
//   dart run tool/build_web.dart            # JS build
//   dart run tool/build_web.dart --wasm     # WebAssembly build
//   dart run tool/build_web.dart --db-only  # only refresh web/drift_worker.js
//   dart run tool/build_web.dart --check    # only check web/ and build/web
//
// Steps: check web/sqlite3.wasm against the pinned sha256, compile
// tool/drift_worker.dart to web/drift_worker.js, run
// `flutter build web --release --no-web-resources-cdn`, then scan build/web
// for anything that would be fetched from Google's CDN. Makes no network
// requests itself; a missing or wrong sqlite3.wasm is reported with its
// source URL to fetch by hand.
import 'dart:io';

import 'web_offline.dart';

Future<void> main(List<String> args) async {
  final checkOnly = args.contains('--check');
  final dbOnly = args.contains('--db-only');
  final extra = args.where((a) => a != '--check' && a != '--db-only').toList();

  final dbProblems = checkDatabaseFiles('web');
  if (!checkOnly) {
    dbProblems.removeWhere((p) => p.contains('drift_worker.js'));
  }
  _failOn(dbProblems);

  if (!checkOnly) {
    await _compileWorker();
    if (dbOnly) return;
    await _run('flutter', [
      'build',
      'web',
      '--release',
      '--no-web-resources-cdn',
      ...extra,
    ]);
  }

  _failOn([...checkDatabaseFiles('build/web'), ...checkBuiltSite('build/web')]);
  stdout.writeln('build/web: database files present, no Google CDN fetches.');
}

Future<void> _compileWorker() async {
  final tmp = Directory.systemTemp.createTempSync('drift_worker');
  try {
    final out = '${tmp.path}/drift_worker.js';
    await _run('dart', [
      'compile',
      'js',
      '-O4',
      '--no-source-maps',
      'tool/drift_worker.dart',
      '-o',
      out,
    ]);
    File(out).copySync('web/drift_worker.js');
    stdout.writeln('Wrote web/drift_worker.js');
  } finally {
    tmp.deleteSync(recursive: true);
  }
}

Future<void> _run(String exe, List<String> args) async {
  stdout.writeln('> $exe ${args.join(' ')}');
  final p = await Process.start(
    exe,
    args,
    mode: ProcessStartMode.inheritStdio,
    runInShell: Platform.isWindows,
  );
  final code = await p.exitCode;
  if (code != 0) {
    stderr.writeln('$exe exited with $code');
    exit(code);
  }
}

void _failOn(List<String> problems) {
  if (problems.isEmpty) return;
  for (final p in problems) {
    stderr.writeln('ERROR: $p');
  }
  exit(1);
}
