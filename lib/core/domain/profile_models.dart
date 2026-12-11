import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';

part 'profile_models.freezed.dart';
part 'profile_models.g.dart';

@freezed
abstract class ProfileSettings with _$ProfileSettings {
  const factory ProfileSettings({
    // Voice language and alphabet are separate from v1.0 (ADR-007).
    @Default('en') String voiceLocale,
    @Default([ScriptId.latin]) List<ScriptId> alphabetPacks,
    @Default(false) bool nativeDigits,
    @Default(true) bool voiceOn,
    @Default(0.6) double musicVolume,
    @Default(1.0) double sfxVolume,
    @Default(false) bool leftHanded,
    @Default(true) bool upperFirst,
    @Default(false) bool unlockAll,
    AgeBand? difficultyOverride,
    @Default(0) int dailyLimitMin,
    // Trace ink (FR-TRC-09). Missing in older settings JSON: crayon. An ink
    // this version does not know (a backup from a newer one) is crayon too.
    @JsonKey(unknownEnumValue: BrushType.crayon)
    @Default(BrushType.crayon)
    BrushType traceBrush,
    @Default(false) bool reduceMotion,
  }) = _ProfileSettings;

  factory ProfileSettings.fromJson(Map<String, dynamic> json) =>
      _$ProfileSettingsFromJson(json);
}

@freezed
abstract class ChildProfile with _$ChildProfile {
  const factory ChildProfile({
    required String id,
    required String nickname,
    required String avatar,
    required AgeBand ageBand,
    required DateTime createdAt,
    @Default(ProfileSettings()) ProfileSettings settings,
  }) = _ChildProfile;
}

@freezed
abstract class ActivityResult with _$ActivityResult {
  const factory ActivityResult({
    required String id,
    required String profileId,
    required ActivityType activity,
    required int stars,
    required int durationSec,
    required DateTime playedAt,
    String? cardId,
    StepType? step,
    String? gameId,
    double? accuracy,
  }) = _ActivityResult;
}

@freezed
abstract class RewardState with _$RewardState {
  const factory RewardState({
    required String profileId,
    required int totalStars,
    required int spendableStars,
    @Default({}) Set<String> stickers,
    @Default({}) Set<String> wardrobe,
    String? equippedHat,
    DateTime? lastDailyGift,
  }) = _RewardState;
}

/// A saved piece of artwork (a coloring page or a drawing). [dataJson] is the
/// vector document; [thumbPng] is a small preview image.
@freezed
abstract class Artwork with _$Artwork {
  const factory Artwork({
    required String id,
    required String profileId,
    required String kind,
    required String dataJson,
    required Uint8List thumbPng,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? pageId,
  }) = _Artwork;
}
