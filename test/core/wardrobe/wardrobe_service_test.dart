import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/progress_dao.dart';
import 'package:smart_kids_doodle/core/wardrobe/wardrobe_item.dart';
import 'package:smart_kids_doodle/core/wardrobe/wardrobe_service.dart';

import '../content/content_repository_test.dart' show DiskPackAssets;

const crown = WardrobeItem(
  id: 'wardrobe_crown',
  slot: WardrobeSlot.head,
  style: WardrobeStyle.crown,
  rgb: '#FFC800',
  price: 5,
  name: 'crown',
);
const cap = WardrobeItem(
  id: 'wardrobe_cap',
  slot: WardrobeSlot.head,
  style: WardrobeStyle.cap,
  rgb: '#1CB0F6',
  price: 3,
  name: 'cap',
);
const scarf = WardrobeItem(
  id: 'wardrobe_scarf',
  slot: WardrobeSlot.neck,
  style: WardrobeStyle.scarf,
  rgb: '#58CC02',
  price: 2,
  name: 'scarf',
);

void main() {
  late AppDatabase db;
  late ProgressDao dao;
  late WardrobeService service;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dao = ProgressDao(db);
    service = WardrobeService(dao, clock: () => DateTime.utc(2026, 12, 11));
    await db
        .into(db.profiles)
        .insert(
          ProfilesCompanion.insert(
            id: 'p1',
            nickname: 'Kid',
            avatar: 'fox',
            ageBand: 'preK',
            createdAt: 0,
          ),
        );
  });
  tearDown(() => db.close());

  Future<void> giveStars(int n) => db
      .into(db.rewards)
      .insertOnConflictUpdate(
        RewardsCompanion.insert(
          profileId: 'p1',
          totalStars: Value(n),
          spendableStars: Value(n),
        ),
      );

  test('buying takes the stars, owns the item and wears it', () async {
    await giveStars(7);
    expect(await service.buy('p1', crown), BuyResult.bought);

    final s = await service.state('p1');
    expect(s.stars, 2);
    expect(s.owned, {'wardrobe_crown'});
    expect(s.worn, {WardrobeSlot.head: 'wardrobe_crown'});
    // The total earned is untouched; only spendable stars go down.
    expect((await dao.rewardsFor('p1'))!.totalStars, 7);
    final row = (await dao.ownedItemsOfKind('p1', WardrobeService.kind)).single;
    expect(row.acquiredAt, DateTime.utc(2026, 12, 11).millisecondsSinceEpoch);
  });

  test('not enough stars changes nothing', () async {
    await giveStars(4);
    expect(await service.buy('p1', crown), BuyResult.notEnoughStars);
    final s = await service.state('p1');
    expect(s.stars, 4);
    expect(s.owned, isEmpty);
    expect(s.worn, isEmpty);
  });

  test('a child with no stars at all cannot buy', () async {
    expect(await service.buy('p1', scarf), BuyResult.notEnoughStars);
    expect((await service.state('p1')).owned, isEmpty);
  });

  test('buying an owned item again costs nothing', () async {
    await giveStars(10);
    await service.buy('p1', crown);
    expect(await service.buy('p1', crown), BuyResult.alreadyOwned);
    expect((await service.state('p1')).stars, 5);
  });

  test('owned items toggle on and off for free, one per slot', () async {
    await giveStars(10);
    await service.buy('p1', crown);
    await service.buy('p1', cap); // replaces the crown on the head
    await service.buy('p1', scarf);
    var s = await service.state('p1');
    expect(s.stars, 0);
    expect(s.worn, {
      WardrobeSlot.head: 'wardrobe_cap',
      WardrobeSlot.neck: 'wardrobe_scarf',
    });

    expect(await service.toggle('p1', crown), isTrue);
    s = await service.state('p1');
    expect(s.worn[WardrobeSlot.head], 'wardrobe_crown');

    expect(await service.toggle('p1', crown), isFalse);
    s = await service.state('p1');
    expect(s.worn, {WardrobeSlot.neck: 'wardrobe_scarf'});
    expect(s.stars, 0);
  });

  test('an item not owned cannot be worn', () async {
    await giveStars(10);
    expect(await service.toggle('p1', crown), isFalse);
    expect((await service.state('p1')).worn, isEmpty);
  });

  test('a damaged outfit value reads as nothing worn', () {
    expect(WardrobeService.decodeWorn('not json'), isEmpty);
    expect(WardrobeService.decodeWorn('[1]'), isEmpty);
    expect(WardrobeService.decodeWorn('{"tail": "x", "head": 3}'), isEmpty);
    expect(
      WardrobeService.decodeWorn(
        WardrobeService.encodeWorn({WardrobeSlot.eyes: 'wardrobe_sunglasses'}),
      ),
      {WardrobeSlot.eyes: 'wardrobe_sunglasses'},
    );
  });

  test('the bundled wardrobe loads', () async {
    final items = await loadWardrobe(DiskPackAssets());
    expect(items.length, inInclusiveRange(6, 10));
    expect(items.map((i) => i.id).toSet(), hasLength(items.length));
    for (final slot in WardrobeSlot.values) {
      expect(items.any((i) => i.slot == slot), isTrue, reason: '$slot');
    }
  });
}
