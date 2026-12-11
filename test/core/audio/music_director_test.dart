import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/audio/music_director.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';

class FakeMusic implements MusicPlayer {
  String? track;
  double volume = 0;
  int plays = 0;

  @override
  Future<void> play(String track, double volume) async {
    this.track = track;
    this.volume = volume;
    plays++;
  }

  @override
  Future<void> setVolume(double volume) async => this.volume = volume;

  @override
  Future<void> stop() async => track = null;
}

class FakePreloadingMusic extends FakeMusic implements MusicPreloader {
  final preloaded = <String>[];

  @override
  Future<void> preload(String track) async => preloaded.add(track);
}

void main() {
  late FakeMusic music;
  late MusicDirector director;

  setUp(() {
    music = FakeMusic();
    director = MusicDirector(
      music,
      worldOfCard: (id) => id.startsWith('latin_') ? WorldId.abcForest : null,
    );
  });

  test('each place has its tune; grown-up screens are silent', () {
    final cases = {
      '/': null,
      '/profiles': null,
      '/gate': null,
      '/timesup': null,
      '/parent/child/p1': null,
      '/home': 'home',
      '/activities/play': 'home',
      '/reward': 'home',
      '/world/beach123/items': 'beach123',
      '/card/latin_B/trace': 'abcForest',
      '/card/unknown/meet': 'home',
      '/coloring/page_latin_A': 'artStudio',
      '/draw/new': 'artStudio',
    };
    for (final MapEntry(key: path, value: id) in cases.entries) {
      expect(
        director.trackFor(path),
        id == null ? isNull : 'assets/music/$id.wav',
        reason: path,
      );
    }
  });

  test('moving within a world keeps the tune playing; leaving changes it', () {
    director
      ..setLocation('/card/latin_A/meet')
      ..setLocation('/card/latin_A/trace')
      ..setLocation('/world/abcForest/items');
    expect(music.plays, 1);
    expect(music.track, 'assets/music/abcForest.wav');
    director.setLocation('/home');
    expect(music.track, 'assets/music/home.wav');
    director.setLocation('/parent');
    expect(music.track, isNull);
  });

  test('music drops to 20% while the voice speaks (FR-AUD-02)', () {
    director.setLocation('/home');
    final full = music.volume;
    expect(full, closeTo(0.6 * MusicDirector.baseVolume, 1e-9));
    director.setSpeaking(speaking: true);
    expect(music.volume, closeTo(full * 0.2, 1e-9));
    director.setSpeaking(speaking: false);
    expect(music.volume, closeTo(full, 1e-9));
  });

  test('level 0 (the parent turned music off) is silence; back on resumes', () {
    director
      ..setLocation('/home')
      ..setLevel(0);
    expect(music.track, isNull);
    director.setLevel(0.6);
    expect(music.track, 'assets/music/home.wav');
  });

  test('the first tap preloads the home tune without playing it', () async {
    final player = FakePreloadingMusic();
    await MusicDirector(player).prime();
    expect(player.preloaded, ['assets/music/home.wav']);
    expect(player.plays, 0);
  });

  test('nothing is preloaded when music is off or cannot preload', () async {
    final player = FakePreloadingMusic();
    await (MusicDirector(player)..setLevel(0)).prime();
    expect(player.preloaded, isEmpty);
    await expectLater(director.prime(), completes);
  });
}
