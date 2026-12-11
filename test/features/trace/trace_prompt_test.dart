// The trace screen says what to do on entry and again with the idle hand,
// so a child who cannot read knows the task (UX audit 2026-12, FR-TRC-01,
// FR-TRC-04).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/audio_service.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/profile_repository.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/tracing/trace_session.dart';
import 'package:smart_kids_doodle/features/trace/trace_controller.dart';
import 'package:smart_kids_doodle/features/trace/trace_screen.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;

class _FakeProfiles extends Fake implements ProfileRepository {
  @override
  Future<ChildProfile?> byId(String id) async => ChildProfile(
    id: id,
    nickname: 'Ana',
    avatar: 'fox',
    ageBand: AgeBand.preK,
    createdAt: DateTime.utc(2026),
  );

  @override
  Future<void> markUsed(String id, {DateTime? now}) async {}
}

class _FakeAudio implements AudioService {
  final spoken = <String>[];

  @override
  Future<void> speak(String text, {String? language}) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

void main() {
  late ContentRepository content;

  setUpAll(() async {
    content = await ContentRepository.load(DiskPackAssets());
  });

  Future<_FakeAudio> open(WidgetTester tester, TraceMode mode) async {
    final audio = _FakeAudio();
    final profiles = _FakeProfiles();
    final container = ProviderContainer(
      overrides: [
        contentRepositoryProvider.overrideWith((ref) => content),
        profileRepositoryProvider.overrideWithValue(profiles),
        audioServiceProvider.overrideWithValue(audio),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    await container.read(activeProfileProvider.future);
    await container
        .read(activeProfileProvider.notifier)
        .select((await profiles.byId('p1'))!);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: TraceScreen(cardId: 'latin_A', mode: mode),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return audio;
  }

  testWidgets('dot trace says what to do once on entry', (tester) async {
    final audio = await open(tester, TraceMode.dotGuide);
    expect(audio.spoken, [
      'Trace A with your finger! Start at the orange dot.',
    ]);
    // A rebuild (the board laid out again) does not repeat it.
    await tester.pump(const Duration(seconds: 1));
    expect(audio.spoken, hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the idle hand is said too', (tester) async {
    final audio = await open(tester, TraceMode.dotGuide);
    await tester.pump(const Duration(seconds: 6));
    expect(audio.spoken.last, 'Watch, then follow me!');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('free trace asks the child to write it', (tester) async {
    final audio = await open(tester, TraceMode.free);
    expect(audio.spoken.first, 'Now write A with your finger!');
    await tester.pumpWidget(const SizedBox());
  });
}
