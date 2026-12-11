import 'dart:convert';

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
import 'package:smart_kids_doodle/features/trace/trace_controller.dart';
import 'package:smart_kids_doodle/features/trace/trace_screen.dart';
import 'package:smart_kids_doodle/features/trace/widgets/ink_picker.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;

/// Keeps settings as JSON text, as the profiles table does.
class _FakeProfiles extends Fake implements ProfileRepository {
  final _settings = <String, String>{};
  int saves = 0;

  final _base = ChildProfile(
    id: 'p1',
    nickname: 'Ana',
    avatar: 'fox',
    ageBand: AgeBand.preK,
    createdAt: DateTime.utc(2026),
  );

  @override
  Future<ChildProfile?> byId(String id) async => _base.copyWith(
    settings: _settings[id] == null
        ? const ProfileSettings()
        : ProfileSettings.fromJson(
            jsonDecode(_settings[id]!) as Map<String, dynamic>,
          ),
  );

  @override
  Future<void> updateSettings(String id, ProfileSettings s) async {
    saves++;
    _settings[id] = jsonEncode(s.toJson());
  }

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
  final profiles = _FakeProfiles();
  final audio = _FakeAudio();

  /// Starts a fresh app session: the child is loaded from [profiles] and a
  /// trace screen for [card] is shown.
  Future<ProviderContainer> open(WidgetTester tester, String card) async {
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
          home: TraceScreen(cardId: card, mode: TraceMode.dotGuide),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  setUpAll(() async {
    content = await ContentRepository.load(DiskPackAssets());
  });

  testWidgets('picking an ink saves it; the next trace starts with it', (
    tester,
  ) async {
    var container = await open(tester, 'latin_A');
    var ctrl = container.read(
      traceControllerProvider('latin_A', TraceMode.dotGuide).notifier,
    );
    expect(ctrl.inkRenderer.style, BrushType.crayon);
    expect(
      tester.getSize(find.byKey(inkButtonKey)).shortestSide,
      greaterThanOrEqualTo(64),
    );

    await tester.tap(find.byKey(inkButtonKey));
    await tester.pumpAndSettle();
    expect(find.byType(InkPicker), findsOneWidget);
    expect(find.byType(Text), findsNothing);
    for (final ink in [
      BrushType.crayon,
      BrushType.marker,
      BrushType.rainbow,
      BrushType.glitter,
      BrushType.neon,
    ]) {
      expect(
        tester.getSize(find.byKey(Key('ink_${ink.name}'))).shortestSide,
        greaterThanOrEqualTo(72),
      );
    }

    await tester.tap(find.byKey(const Key('ink_glitter')));
    await tester.pumpAndSettle();
    expect(find.byType(InkPicker), findsNothing);
    expect(ctrl.inkRenderer.style, BrushType.glitter);
    expect(audio.spoken, contains('glitter'));
    expect(profiles.saves, 1);
    expect(
      container.read(activeProfileProvider).value!.settings.traceBrush,
      BrushType.glitter,
    );

    // Closing the picker without a pick changes nothing.
    await tester.tap(find.byKey(inkButtonKey));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(4, 300));
    await tester.pumpAndSettle();
    expect(find.byType(InkPicker), findsNothing);
    expect(ctrl.inkRenderer.style, BrushType.glitter);
    expect(profiles.saves, 1);

    // Next time (a new app session, the child read back from storage).
    await tester.pumpWidget(const SizedBox());
    container = await open(tester, 'latin_B');
    ctrl = container.read(
      traceControllerProvider('latin_B', TraceMode.dotGuide).notifier,
    );
    expect(ctrl.inkRenderer.style, BrushType.glitter);
    expect(
      container
          .read(traceControllerProvider('latin_B', TraceMode.dotGuide))
          .ink,
      BrushType.glitter,
    );
  });
}
