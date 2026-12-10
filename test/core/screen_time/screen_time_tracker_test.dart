import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/screen_time_dao.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/screen_time/screen_time_tracker.dart';

ChildProfile kid({int limit = 0}) => ChildProfile(
  id: 'p1',
  nickname: 'Mia',
  avatar: 'fox',
  ageBand: AgeBand.preK,
  createdAt: DateTime.utc(2026),
  settings: ProfileSettings(dailyLimitMin: limit),
);

void main() {
  test('isTimeUp: 0 means no limit', () {
    expect(isTimeUp(usedSeconds: 99999, limitMin: 0), isFalse);
    expect(isTimeUp(usedSeconds: 599, limitMin: 10), isFalse);
    expect(isTimeUp(usedSeconds: 600, limitMin: 10), isTrue);
  });

  test('dayKey is the local yyyy-MM-dd', () {
    expect(dayKey(DateTime(2026, 3, 4, 23, 59)), '2026-03-04');
  });

  group('ScreenTimeTracker', () {
    late AppDatabase db;
    late ScreenTimeDao dao;
    var now = DateTime(2026, 12, 10, 10);
    final events = <bool>[];

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      dao = ScreenTimeDao(db);
      now = DateTime(2026, 12, 10, 10);
      events.clear();
      await db
          .into(db.profiles)
          .insert(
            ProfilesCompanion.insert(
              id: 'p1',
              nickname: 'Mia',
              avatar: 'fox',
              ageBand: 'preK',
              createdAt: 0,
            ),
          );
    });
    tearDown(() => db.close());

    ScreenTimeTracker make() => ScreenTimeTracker(
      () => dao,
      now: () => now,
      onChange: ({required timeUp}) => events.add(timeUp),
    );

    test('no limit: nothing is tracked or stored', () async {
      final t = make();
      await t.setProfile(kid());
      await t.tick(60);
      expect(t.isTracking, isFalse);
      expect(await dao.seconds('p1', '2026-12-10'), 0);
    });

    test('counts until the limit, then reports time up once', () async {
      final t = make();
      await t.setProfile(kid(limit: 1)); // 60 s
      await t.tick(30);
      expect(t.timeUp, isFalse);
      await t.tick(30);
      expect(t.timeUp, isTrue);
      expect(events, [true]);
      await t.tick(30); // ignored once time is up
      expect(await dao.seconds('p1', '2026-12-10'), 60);
    });

    test('resumes the day total after a restart', () async {
      await dao.add('p1', '2026-12-10', 50);
      final t = make();
      await t.setProfile(kid(limit: 1));
      expect(t.usedSeconds, 50);
      await t.tick(10);
      expect(t.timeUp, isTrue);
    });

    test('a parent raising the limit ends time-up at once', () async {
      await dao.add('p1', '2026-12-10', 60);
      final t = make();
      await t.setProfile(kid(limit: 1));
      expect(t.timeUp, isTrue);
      await t.setProfile(kid(limit: 30));
      expect(t.timeUp, isFalse);
      expect(events, [true, false]);
    });

    test('a new day starts from zero', () async {
      final t = make();
      await t.setProfile(kid(limit: 1));
      await t.tick(60);
      expect(t.timeUp, isTrue);
      // Next day: reload for the new key.
      now = DateTime(2026, 12, 11, 8);
      await t.setProfile(kid(limit: 1));
      expect(t.timeUp, isFalse);
      expect(t.usedSeconds, 0);
    });

    test('paused (app in background) counts nothing', () async {
      final t = make();
      await t.setProfile(kid(limit: 1));
      t.paused = true;
      await t.tick(60);
      expect(t.timeUp, isFalse);
      expect(t.usedSeconds, 0);
    });

    test('no child: ticks do nothing', () async {
      final t = make();
      await t.setProfile(null);
      await t.tick(60);
      expect(events, isEmpty);
    });
  });
}
