import 'package:freezed_annotation/freezed_annotation.dart';

part 'pack_info.freezed.dart';
part 'pack_info.g.dart';

@freezed
abstract class PackInfo with _$PackInfo {
  const factory PackInfo({
    required String id,
    required String type,
    required int version,
    @Default('1.0.0') String minAppVersion,
    @Default([]) List<String> fonts,
    @Default([]) List<String> worlds,
  }) = _PackInfo;

  factory PackInfo.fromJson(Map<String, dynamic> json) =>
      _$PackInfoFromJson(json);
}
