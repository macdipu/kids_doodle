import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/profile_dao.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';

/// FR-ONB-02: at most four child profiles.
class ProfileLimitReached implements Exception {
  const ProfileLimitReached();
}

class ProfileRepository {
  ProfileRepository(this._dao);

  static const maxProfiles = 4;
  static const _lastProfileKey = 'last_profile_id';

  final ProfileDao _dao;

  Future<List<ChildProfile>> all() async => [
    for (final r in await _dao.all()) _fromRow(r),
  ];

  Stream<List<ChildProfile>> watchAll() =>
      _dao.watchAll().map((rows) => [for (final r in rows) _fromRow(r)]);

  Future<ChildProfile?> byId(String id) async {
    final row = await _dao.byId(id);
    return row == null ? null : _fromRow(row);
  }

  /// Creates a profile; throws [ProfileLimitReached] for a fifth one.
  Future<ChildProfile> create({
    required String nickname,
    required String avatar,
    required AgeBand ageBand,
    DateTime? now,
  }) async {
    final count = await _dao.count();
    if (count >= maxProfiles) throw const ProfileLimitReached();
    final at = (now ?? DateTime.now()).toUtc();
    final id = 'p${at.microsecondsSinceEpoch}';
    await _dao.insertProfile(
      ProfilesCompanion.insert(
        id: id,
        nickname: nickname,
        avatar: avatar,
        ageBand: ageBand.name,
        createdAt: at.millisecondsSinceEpoch,
        sortOrder: Value(count),
      ),
    );
    return (await byId(id))!;
  }

  /// Until the parent gate exists (FR-PAR-01), the first launch gets one
  /// default profile so the app is playable.
  Future<ChildProfile> ensureDefault() async {
    final existing = await all();
    if (existing.isNotEmpty) return existing.first;
    return await create(
      nickname: 'Buddy',
      avatar: 'fox',
      ageBand: AgeBand.preK,
    );
  }

  Future<void> delete(String id) => _dao.deleteById(id);

  Future<void> updateSettings(String id, ProfileSettings s) =>
      _dao.setSettings(id, jsonEncode(s.toJson()));

  Future<void> markUsed(String id, {DateTime? now}) async {
    final at = (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch;
    await _dao.touch(id, at);
    await _dao.setMeta(_lastProfileKey, id);
  }

  Future<ChildProfile?> lastUsed() async {
    final id = await _dao.meta(_lastProfileKey);
    return id == null ? null : await byId(id);
  }

  ChildProfile _fromRow(Profile r) => ChildProfile(
    id: r.id,
    nickname: r.nickname,
    avatar: r.avatar,
    ageBand: AgeBand.values.asNameMap()[r.ageBand] ?? AgeBand.preK,
    createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAt, isUtc: true),
    settings: ProfileSettings.fromJson(
      jsonDecode(r.settingsJson) as Map<String, dynamic>,
    ),
  );
}
