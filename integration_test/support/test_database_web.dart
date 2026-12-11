import 'package:smart_kids_doodle/core/db/app_database.dart';

/// The browser has no in-memory SQLite without the WASM module, so web runs
/// use the app's own database.
AppDatabase openTestDatabase() => AppDatabase.open();
