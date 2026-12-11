import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';

void main() {
  group('ProfileSettings.traceBrush (FR-TRC-09)', () {
    test('defaults to crayon', () {
      expect(const ProfileSettings().traceBrush, BrushType.crayon);
    });

    test('survives a JSON round trip', () {
      const settings = ProfileSettings(
        traceBrush: BrushType.glitter,
        voiceOn: false,
      );
      final back = ProfileSettings.fromJson(
        jsonDecode(jsonEncode(settings.toJson())) as Map<String, dynamic>,
      );
      expect(back, settings);
      expect(back.traceBrush, BrushType.glitter);
    });

    test('older settings JSON without it reads as crayon', () {
      final old = ProfileSettings.fromJson(
        jsonDecode('{"voiceLocale":"en","voiceOn":false,"dailyLimitMin":20}')
            as Map<String, dynamic>,
      );
      expect(old.traceBrush, BrushType.crayon);
      expect(old.voiceOn, isFalse);
      expect(old.dailyLimitMin, 20);
    });

    test('an ink this version does not know reads as crayon', () {
      final s = ProfileSettings.fromJson(const {'traceBrush': 'sparkles'});
      expect(s.traceBrush, BrushType.crayon);
    });
  });
}
