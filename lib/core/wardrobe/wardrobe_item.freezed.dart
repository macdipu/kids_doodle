// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wardrobe_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WardrobeItem {

 String get id; WardrobeSlot get slot; WardrobeStyle get style;/// `#RRGGBB`.
 String get rgb;/// Stars it costs, 1–6, shown as star pips.
 int get price;/// Spoken name (TTS); never shown.
 String get name;
/// Create a copy of WardrobeItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WardrobeItemCopyWith<WardrobeItem> get copyWith => _$WardrobeItemCopyWithImpl<WardrobeItem>(this as WardrobeItem, _$identity);

  /// Serializes this WardrobeItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WardrobeItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WardrobeItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slot, _this.slot) || other.slot == _this.slot)&&(identical(other.style, _this.style) || other.style == _this.style)&&(identical(other.rgb, _this.rgb) || other.rgb == _this.rgb)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WardrobeItem;
  return Object.hash(runtimeType,_this.id,_this.slot,_this.style,_this.rgb,_this.price,_this.name);
}

@override
String toString() {
  final _this = this as WardrobeItem;
  return 'WardrobeItem(id: ${_this.id}, slot: ${_this.slot}, style: ${_this.style}, rgb: ${_this.rgb}, price: ${_this.price}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $WardrobeItemCopyWith<$Res>  {
  factory $WardrobeItemCopyWith(WardrobeItem value, $Res Function(WardrobeItem) _then) = _$WardrobeItemCopyWithImpl;
@useResult
$Res call({
 String id, WardrobeSlot slot, WardrobeStyle style, String rgb, int price, String name
});




}
/// @nodoc
class _$WardrobeItemCopyWithImpl<$Res>
    implements $WardrobeItemCopyWith<$Res> {
  _$WardrobeItemCopyWithImpl(this._self, this._then);

  final WardrobeItem _self;
  final $Res Function(WardrobeItem) _then;

/// Create a copy of WardrobeItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slot = null,Object? style = null,Object? rgb = null,Object? price = null,Object? name = null,}) {
  return _then(WardrobeItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as WardrobeSlot,style: null == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as WardrobeStyle,rgb: null == rgb ? _self.rgb : rgb // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WardrobeItem].
extension WardrobeItemPatterns on WardrobeItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WardrobeItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WardrobeItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WardrobeItem value)  $default,){
final _that = this;
switch (_that) {
case _WardrobeItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WardrobeItem value)?  $default,){
final _that = this;
switch (_that) {
case _WardrobeItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  WardrobeSlot slot,  WardrobeStyle style,  String rgb,  int price,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WardrobeItem() when $default != null:
return $default(_that.id,_that.slot,_that.style,_that.rgb,_that.price,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  WardrobeSlot slot,  WardrobeStyle style,  String rgb,  int price,  String name)  $default,) {final _that = this;
switch (_that) {
case _WardrobeItem():
return $default(_that.id,_that.slot,_that.style,_that.rgb,_that.price,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  WardrobeSlot slot,  WardrobeStyle style,  String rgb,  int price,  String name)?  $default,) {final _that = this;
switch (_that) {
case _WardrobeItem() when $default != null:
return $default(_that.id,_that.slot,_that.style,_that.rgb,_that.price,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WardrobeItem implements WardrobeItem {
  const _WardrobeItem({required this.id, required this.slot, required this.style, required this.rgb, required this.price, required this.name});
  factory _WardrobeItem.fromJson(Map<String, dynamic> json) => _$WardrobeItemFromJson(json);

@override final  String id;
@override final  WardrobeSlot slot;
@override final  WardrobeStyle style;
/// `#RRGGBB`.
@override final  String rgb;
/// Stars it costs, 1–6, shown as star pips.
@override final  int price;
/// Spoken name (TTS); never shown.
@override final  String name;

/// Create a copy of WardrobeItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WardrobeItemCopyWith<_WardrobeItem> get copyWith => __$WardrobeItemCopyWithImpl<_WardrobeItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WardrobeItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WardrobeItem&&(identical(other.id, id) || other.id == id)&&(identical(other.slot, slot) || other.slot == slot)&&(identical(other.style, style) || other.style == style)&&(identical(other.rgb, rgb) || other.rgb == rgb)&&(identical(other.price, price) || other.price == price)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,slot,style,rgb,price,name);
}

@override
String toString() {
    return 'WardrobeItem(id: $id, slot: $slot, style: $style, rgb: $rgb, price: $price, name: $name)';
}


}

/// @nodoc
abstract mixin class _$WardrobeItemCopyWith<$Res> implements $WardrobeItemCopyWith<$Res> {
  factory _$WardrobeItemCopyWith(_WardrobeItem value, $Res Function(_WardrobeItem) _then) = __$WardrobeItemCopyWithImpl;
@override @useResult
$Res call({
 String id, WardrobeSlot slot, WardrobeStyle style, String rgb, int price, String name
});




}
/// @nodoc
class __$WardrobeItemCopyWithImpl<$Res>
    implements _$WardrobeItemCopyWith<$Res> {
  __$WardrobeItemCopyWithImpl(this._self, this._then);

  final _WardrobeItem _self;
  final $Res Function(_WardrobeItem) _then;

/// Create a copy of WardrobeItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slot = null,Object? style = null,Object? rgb = null,Object? price = null,Object? name = null,}) {
  return _then(_WardrobeItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as WardrobeSlot,style: null == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as WardrobeStyle,rgb: null == rgb ? _self.rgb : rgb // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
