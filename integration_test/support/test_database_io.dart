import 'package:drift/native.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';

/// A fresh in-memory database, so a run never touches (or depends on) the
/// data of an app already installed on the device.
AppDatabase openTestDatabase() => AppDatabase(NativeDatabase.memory());
