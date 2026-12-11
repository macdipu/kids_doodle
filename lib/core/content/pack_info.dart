import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';

part 'pack_info.freezed.dart';
part 'pack_info.g.dart';

/// A pack's `pack.json`. `type` is `script` (an alphabet's letter cards),
/// `voice` (a spoken language: its strings and TTS language) or `pictures`.
@freezed
abstract class PackInfo with _$PackInfo {
  const factory PackInfo({
    required String id,
    required String type,
    required int version,
    @Default('1.0.0') String minAppVersion,
    @Default([]) List<String> fonts,
    @Default([]) List<String> worlds,

    /// Shown in the Parent Zone pickers (`English`, `Latin (A-Z)`).
    String? name,

    /// Voice packs: the locale whose strings they speak (`en`, `bn`).
    String? locale,

    /// Voice packs: the language flutter_tts is set to (`en-US`).
    String? ttsLanguage,

    /// Script packs: the alphabet whose letter cards they hold. A script
    /// this version does not know reads as null (the pack is then ignored).
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    ScriptId? script,
  }) = _PackInfo;

  const PackInfo._();

  factory PackInfo.fromJson(Map<String, dynamic> json) =>
      _$PackInfoFromJson(json);

  /// A spoken language the parent can pick (FR-LOC-01).
  bool get isVoice => type == 'voice' && locale != null;

  /// An alphabet the parent can pick (FR-LOC-01).
  bool get isScript => type == 'script' && script != null;
}
