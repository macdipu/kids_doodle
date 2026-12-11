// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'coloring_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ColoringViewState {

 bool get ready; int get selectedColor;/// Colour by number: the chosen index into the page palette.
 int get selectedNumber;/// The right number to glow after a wrong tap; cleared by the next pick
/// or correct fill.
 int? get hintNumber;/// The region that was tapped with the wrong colour; [wrongCount] ticks
/// so the screen replays the wiggle each time.
 String? get wrongRegion; int get wrongCount;/// Ticks on every fill so the screen plays the ripple (FR-COL-01).
 int get rippleCount;/// Ticks when magic reveal finishes so the screen fades the cover.
 int get revealCount;/// The mixing pot is open: the next two plain colours go into it.
 bool get mixing;/// Colours in the open pot so far (0 or 1).
 List<Color> get pot;/// The last mix; selectable as `ColoringController.mixedIndex`.
 Color? get mixed;/// The pattern swatch's pattern (FR-COL-06); tapping it again when
/// chosen moves to the next one.
 PatternKind get pattern;/// The sticker the sticker tool places: an index into `stickerShapes`.
 int get selectedSticker; ColoringTool get tool; bool get canUndo; bool get complete;/// Something is painted and the step is not saved yet: the done button
/// shows, so a brushed page can finish without every region filled.
 bool get canFinish;
/// Create a copy of ColoringViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ColoringViewStateCopyWith<ColoringViewState> get copyWith => _$ColoringViewStateCopyWithImpl<ColoringViewState>(this as ColoringViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ColoringViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ColoringViewState&&(identical(other.ready, _this.ready) || other.ready == _this.ready)&&(identical(other.selectedColor, _this.selectedColor) || other.selectedColor == _this.selectedColor)&&(identical(other.selectedNumber, _this.selectedNumber) || other.selectedNumber == _this.selectedNumber)&&(identical(other.hintNumber, _this.hintNumber) || other.hintNumber == _this.hintNumber)&&(identical(other.wrongRegion, _this.wrongRegion) || other.wrongRegion == _this.wrongRegion)&&(identical(other.wrongCount, _this.wrongCount) || other.wrongCount == _this.wrongCount)&&(identical(other.rippleCount, _this.rippleCount) || other.rippleCount == _this.rippleCount)&&(identical(other.revealCount, _this.revealCount) || other.revealCount == _this.revealCount)&&(identical(other.mixing, _this.mixing) || other.mixing == _this.mixing)&&const DeepCollectionEquality().equals(other.pot, _this.pot)&&(identical(other.mixed, _this.mixed) || other.mixed == _this.mixed)&&(identical(other.pattern, _this.pattern) || other.pattern == _this.pattern)&&(identical(other.selectedSticker, _this.selectedSticker) || other.selectedSticker == _this.selectedSticker)&&(identical(other.tool, _this.tool) || other.tool == _this.tool)&&(identical(other.canUndo, _this.canUndo) || other.canUndo == _this.canUndo)&&(identical(other.complete, _this.complete) || other.complete == _this.complete)&&(identical(other.canFinish, _this.canFinish) || other.canFinish == _this.canFinish));
}


@override
int get hashCode {
  final _this = this as ColoringViewState;
  return Object.hash(runtimeType,_this.ready,_this.selectedColor,_this.selectedNumber,_this.hintNumber,_this.wrongRegion,_this.wrongCount,_this.rippleCount,_this.revealCount,_this.mixing,const DeepCollectionEquality().hash(_this.pot),_this.mixed,_this.pattern,_this.selectedSticker,_this.tool,_this.canUndo,_this.complete,_this.canFinish);
}

@override
String toString() {
  final _this = this as ColoringViewState;
  return 'ColoringViewState(ready: ${_this.ready}, selectedColor: ${_this.selectedColor}, selectedNumber: ${_this.selectedNumber}, hintNumber: ${_this.hintNumber}, wrongRegion: ${_this.wrongRegion}, wrongCount: ${_this.wrongCount}, rippleCount: ${_this.rippleCount}, revealCount: ${_this.revealCount}, mixing: ${_this.mixing}, pot: ${_this.pot}, mixed: ${_this.mixed}, pattern: ${_this.pattern}, selectedSticker: ${_this.selectedSticker}, tool: ${_this.tool}, canUndo: ${_this.canUndo}, complete: ${_this.complete}, canFinish: ${_this.canFinish})';
}


}

/// @nodoc
abstract mixin class $ColoringViewStateCopyWith<$Res>  {
  factory $ColoringViewStateCopyWith(ColoringViewState value, $Res Function(ColoringViewState) _then) = _$ColoringViewStateCopyWithImpl;
@useResult
$Res call({
 bool ready, int selectedColor, int selectedNumber, int? hintNumber, String? wrongRegion, int wrongCount, int rippleCount, int revealCount, bool mixing, List<Color> pot, Color? mixed, PatternKind pattern, int selectedSticker, ColoringTool tool, bool canUndo, bool complete, bool canFinish
});




}
/// @nodoc
class _$ColoringViewStateCopyWithImpl<$Res>
    implements $ColoringViewStateCopyWith<$Res> {
  _$ColoringViewStateCopyWithImpl(this._self, this._then);

  final ColoringViewState _self;
  final $Res Function(ColoringViewState) _then;

/// Create a copy of ColoringViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ready = null,Object? selectedColor = null,Object? selectedNumber = null,Object? hintNumber = freezed,Object? wrongRegion = freezed,Object? wrongCount = null,Object? rippleCount = null,Object? revealCount = null,Object? mixing = null,Object? pot = null,Object? mixed = freezed,Object? pattern = null,Object? selectedSticker = null,Object? tool = null,Object? canUndo = null,Object? complete = null,Object? canFinish = null,}) {
  return _then(ColoringViewState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,selectedColor: null == selectedColor ? _self.selectedColor : selectedColor // ignore: cast_nullable_to_non_nullable
as int,selectedNumber: null == selectedNumber ? _self.selectedNumber : selectedNumber // ignore: cast_nullable_to_non_nullable
as int,hintNumber: freezed == hintNumber ? _self.hintNumber : hintNumber // ignore: cast_nullable_to_non_nullable
as int?,wrongRegion: freezed == wrongRegion ? _self.wrongRegion : wrongRegion // ignore: cast_nullable_to_non_nullable
as String?,wrongCount: null == wrongCount ? _self.wrongCount : wrongCount // ignore: cast_nullable_to_non_nullable
as int,rippleCount: null == rippleCount ? _self.rippleCount : rippleCount // ignore: cast_nullable_to_non_nullable
as int,revealCount: null == revealCount ? _self.revealCount : revealCount // ignore: cast_nullable_to_non_nullable
as int,mixing: null == mixing ? _self.mixing : mixing // ignore: cast_nullable_to_non_nullable
as bool,pot: null == pot ? _self.pot : pot // ignore: cast_nullable_to_non_nullable
as List<Color>,mixed: freezed == mixed ? _self.mixed : mixed // ignore: cast_nullable_to_non_nullable
as Color?,pattern: null == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as PatternKind,selectedSticker: null == selectedSticker ? _self.selectedSticker : selectedSticker // ignore: cast_nullable_to_non_nullable
as int,tool: null == tool ? _self.tool : tool // ignore: cast_nullable_to_non_nullable
as ColoringTool,canUndo: null == canUndo ? _self.canUndo : canUndo // ignore: cast_nullable_to_non_nullable
as bool,complete: null == complete ? _self.complete : complete // ignore: cast_nullable_to_non_nullable
as bool,canFinish: null == canFinish ? _self.canFinish : canFinish // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ColoringViewState].
extension ColoringViewStatePatterns on ColoringViewState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ColoringViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ColoringViewState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ColoringViewState value)  $default,){
final _that = this;
switch (_that) {
case _ColoringViewState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ColoringViewState value)?  $default,){
final _that = this;
switch (_that) {
case _ColoringViewState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool ready,  int selectedColor,  int selectedNumber,  int? hintNumber,  String? wrongRegion,  int wrongCount,  int rippleCount,  int revealCount,  bool mixing,  List<Color> pot,  Color? mixed,  PatternKind pattern,  int selectedSticker,  ColoringTool tool,  bool canUndo,  bool complete,  bool canFinish)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ColoringViewState() when $default != null:
return $default(_that.ready,_that.selectedColor,_that.selectedNumber,_that.hintNumber,_that.wrongRegion,_that.wrongCount,_that.rippleCount,_that.revealCount,_that.mixing,_that.pot,_that.mixed,_that.pattern,_that.selectedSticker,_that.tool,_that.canUndo,_that.complete,_that.canFinish);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool ready,  int selectedColor,  int selectedNumber,  int? hintNumber,  String? wrongRegion,  int wrongCount,  int rippleCount,  int revealCount,  bool mixing,  List<Color> pot,  Color? mixed,  PatternKind pattern,  int selectedSticker,  ColoringTool tool,  bool canUndo,  bool complete,  bool canFinish)  $default,) {final _that = this;
switch (_that) {
case _ColoringViewState():
return $default(_that.ready,_that.selectedColor,_that.selectedNumber,_that.hintNumber,_that.wrongRegion,_that.wrongCount,_that.rippleCount,_that.revealCount,_that.mixing,_that.pot,_that.mixed,_that.pattern,_that.selectedSticker,_that.tool,_that.canUndo,_that.complete,_that.canFinish);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool ready,  int selectedColor,  int selectedNumber,  int? hintNumber,  String? wrongRegion,  int wrongCount,  int rippleCount,  int revealCount,  bool mixing,  List<Color> pot,  Color? mixed,  PatternKind pattern,  int selectedSticker,  ColoringTool tool,  bool canUndo,  bool complete,  bool canFinish)?  $default,) {final _that = this;
switch (_that) {
case _ColoringViewState() when $default != null:
return $default(_that.ready,_that.selectedColor,_that.selectedNumber,_that.hintNumber,_that.wrongRegion,_that.wrongCount,_that.rippleCount,_that.revealCount,_that.mixing,_that.pot,_that.mixed,_that.pattern,_that.selectedSticker,_that.tool,_that.canUndo,_that.complete,_that.canFinish);case _:
  return null;

}
}

}

/// @nodoc


class _ColoringViewState implements ColoringViewState {
  const _ColoringViewState({this.ready = false, this.selectedColor = 0, this.selectedNumber = 0, this.hintNumber, this.wrongRegion, this.wrongCount = 0, this.rippleCount = 0, this.revealCount = 0, this.mixing = false,  List<Color> pot = const <Color>[], this.mixed, this.pattern = PatternKind.stripes, this.selectedSticker = 0, this.tool = ColoringTool.fill, this.canUndo = false, this.complete = false, this.canFinish = false}): _pot = pot;
  

@override@JsonKey() final  bool ready;
@override@JsonKey() final  int selectedColor;
/// Colour by number: the chosen index into the page palette.
@override@JsonKey() final  int selectedNumber;
/// The right number to glow after a wrong tap; cleared by the next pick
/// or correct fill.
@override final  int? hintNumber;
/// The region that was tapped with the wrong colour; [wrongCount] ticks
/// so the screen replays the wiggle each time.
@override final  String? wrongRegion;
@override@JsonKey() final  int wrongCount;
/// Ticks on every fill so the screen plays the ripple (FR-COL-01).
@override@JsonKey() final  int rippleCount;
/// Ticks when magic reveal finishes so the screen fades the cover.
@override@JsonKey() final  int revealCount;
/// The mixing pot is open: the next two plain colours go into it.
@override@JsonKey() final  bool mixing;
/// Colours in the open pot so far (0 or 1).
 final  List<Color> _pot;
/// Colours in the open pot so far (0 or 1).
@override@JsonKey() List<Color> get pot {
  if (_pot is EqualUnmodifiableListView) return _pot;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pot);
}

/// The last mix; selectable as `ColoringController.mixedIndex`.
@override final  Color? mixed;
/// The pattern swatch's pattern (FR-COL-06); tapping it again when
/// chosen moves to the next one.
@override@JsonKey() final  PatternKind pattern;
/// The sticker the sticker tool places: an index into `stickerShapes`.
@override@JsonKey() final  int selectedSticker;
@override@JsonKey() final  ColoringTool tool;
@override@JsonKey() final  bool canUndo;
@override@JsonKey() final  bool complete;
/// Something is painted and the step is not saved yet: the done button
/// shows, so a brushed page can finish without every region filled.
@override@JsonKey() final  bool canFinish;

/// Create a copy of ColoringViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ColoringViewStateCopyWith<_ColoringViewState> get copyWith => __$ColoringViewStateCopyWithImpl<_ColoringViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ColoringViewState&&(identical(other.ready, ready) || other.ready == ready)&&(identical(other.selectedColor, selectedColor) || other.selectedColor == selectedColor)&&(identical(other.selectedNumber, selectedNumber) || other.selectedNumber == selectedNumber)&&(identical(other.hintNumber, hintNumber) || other.hintNumber == hintNumber)&&(identical(other.wrongRegion, wrongRegion) || other.wrongRegion == wrongRegion)&&(identical(other.wrongCount, wrongCount) || other.wrongCount == wrongCount)&&(identical(other.rippleCount, rippleCount) || other.rippleCount == rippleCount)&&(identical(other.revealCount, revealCount) || other.revealCount == revealCount)&&(identical(other.mixing, mixing) || other.mixing == mixing)&&const DeepCollectionEquality().equals(other.pot, _pot)&&(identical(other.mixed, mixed) || other.mixed == mixed)&&(identical(other.pattern, pattern) || other.pattern == pattern)&&(identical(other.selectedSticker, selectedSticker) || other.selectedSticker == selectedSticker)&&(identical(other.tool, tool) || other.tool == tool)&&(identical(other.canUndo, canUndo) || other.canUndo == canUndo)&&(identical(other.complete, complete) || other.complete == complete)&&(identical(other.canFinish, canFinish) || other.canFinish == canFinish));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ready,selectedColor,selectedNumber,hintNumber,wrongRegion,wrongCount,rippleCount,revealCount,mixing,const DeepCollectionEquality().hash(_pot),mixed,pattern,selectedSticker,tool,canUndo,complete,canFinish);
}

@override
String toString() {
    return 'ColoringViewState(ready: $ready, selectedColor: $selectedColor, selectedNumber: $selectedNumber, hintNumber: $hintNumber, wrongRegion: $wrongRegion, wrongCount: $wrongCount, rippleCount: $rippleCount, revealCount: $revealCount, mixing: $mixing, pot: $pot, mixed: $mixed, pattern: $pattern, selectedSticker: $selectedSticker, tool: $tool, canUndo: $canUndo, complete: $complete, canFinish: $canFinish)';
}


}

/// @nodoc
abstract mixin class _$ColoringViewStateCopyWith<$Res> implements $ColoringViewStateCopyWith<$Res> {
  factory _$ColoringViewStateCopyWith(_ColoringViewState value, $Res Function(_ColoringViewState) _then) = __$ColoringViewStateCopyWithImpl;
@override @useResult
$Res call({
 bool ready, int selectedColor, int selectedNumber, int? hintNumber, String? wrongRegion, int wrongCount, int rippleCount, int revealCount, bool mixing, List<Color> pot, Color? mixed, PatternKind pattern, int selectedSticker, ColoringTool tool, bool canUndo, bool complete, bool canFinish
});




}
/// @nodoc
class __$ColoringViewStateCopyWithImpl<$Res>
    implements _$ColoringViewStateCopyWith<$Res> {
  __$ColoringViewStateCopyWithImpl(this._self, this._then);

  final _ColoringViewState _self;
  final $Res Function(_ColoringViewState) _then;

/// Create a copy of ColoringViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ready = null,Object? selectedColor = null,Object? selectedNumber = null,Object? hintNumber = freezed,Object? wrongRegion = freezed,Object? wrongCount = null,Object? rippleCount = null,Object? revealCount = null,Object? mixing = null,Object? pot = null,Object? mixed = freezed,Object? pattern = null,Object? selectedSticker = null,Object? tool = null,Object? canUndo = null,Object? complete = null,Object? canFinish = null,}) {
  return _then(_ColoringViewState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,selectedColor: null == selectedColor ? _self.selectedColor : selectedColor // ignore: cast_nullable_to_non_nullable
as int,selectedNumber: null == selectedNumber ? _self.selectedNumber : selectedNumber // ignore: cast_nullable_to_non_nullable
as int,hintNumber: freezed == hintNumber ? _self.hintNumber : hintNumber // ignore: cast_nullable_to_non_nullable
as int?,wrongRegion: freezed == wrongRegion ? _self.wrongRegion : wrongRegion // ignore: cast_nullable_to_non_nullable
as String?,wrongCount: null == wrongCount ? _self.wrongCount : wrongCount // ignore: cast_nullable_to_non_nullable
as int,rippleCount: null == rippleCount ? _self.rippleCount : rippleCount // ignore: cast_nullable_to_non_nullable
as int,revealCount: null == revealCount ? _self.revealCount : revealCount // ignore: cast_nullable_to_non_nullable
as int,mixing: null == mixing ? _self.mixing : mixing // ignore: cast_nullable_to_non_nullable
as bool,pot: null == pot ? _self._pot : pot // ignore: cast_nullable_to_non_nullable
as List<Color>,mixed: freezed == mixed ? _self.mixed : mixed // ignore: cast_nullable_to_non_nullable
as Color?,pattern: null == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as PatternKind,selectedSticker: null == selectedSticker ? _self.selectedSticker : selectedSticker // ignore: cast_nullable_to_non_nullable
as int,tool: null == tool ? _self.tool : tool // ignore: cast_nullable_to_non_nullable
as ColoringTool,canUndo: null == canUndo ? _self.canUndo : canUndo // ignore: cast_nullable_to_non_nullable
as bool,complete: null == complete ? _self.complete : complete // ignore: cast_nullable_to_non_nullable
as bool,canFinish: null == canFinish ? _self.canFinish : canFinish // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
