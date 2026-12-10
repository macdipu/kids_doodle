import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/db/profile_dao.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_service.dart';

part 'parent_gate_providers.g.dart';

const _lockoutKey = 'gate_locked_until';

/// Keeps the lockout in `app_meta`. The database is only opened when the
/// gate is actually used.
class DbGateLockoutStore implements GateLockoutStore {
  DbGateLockoutStore(this._dao);

  final ProfileDao Function() _dao;

  @override
  Future<DateTime?> load() async {
    final ms = int.tryParse(await _dao().meta(_lockoutKey) ?? '');
    return ms == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  }

  @override
  Future<void> save(DateTime? lockedUntil) => _dao().setMeta(
    _lockoutKey,
    lockedUntil == null
        ? ''
        : lockedUntil.toUtc().millisecondsSinceEpoch.toString(),
  );
}

/// One service for the whole app so the lockout and fresh window survive
/// navigation; the lockout also survives a restart (ADR-014).
@Riverpod(keepAlive: true)
ParentGateService parentGateService(Ref ref) => ParentGateService(
  store: DbGateLockoutStore(() => ProfileDao(ref.read(appDatabaseProvider))),
);
