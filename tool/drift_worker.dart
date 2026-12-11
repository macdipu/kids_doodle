// Entry point of the drift web worker (ADR-065).
//
// The web build opens its SQLite database inside this worker. Compile it
// with `dart run tool/build_web_db.dart`, which writes `web/drift_worker.js`;
// the compiled file is committed so `flutter build web` works without it.
import 'package:drift/wasm.dart';

void main() => WasmDatabase.workerMainForOpen();
