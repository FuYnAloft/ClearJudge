// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bank_defs.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BankConfig {

 String get id; String get name; String get url;
/// Create a copy of BankConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BankConfigCopyWith<BankConfig> get copyWith => _$BankConfigCopyWithImpl<BankConfig>(this as BankConfig, _$identity);

  /// Serializes this BankConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BankConfig&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.url, url) || other.url == url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,url);

@override
String toString() {
  return 'BankConfig(id: $id, name: $name, url: $url)';
}


}

/// @nodoc
abstract mixin class $BankConfigCopyWith<$Res>  {
  factory $BankConfigCopyWith(BankConfig value, $Res Function(BankConfig) _then) = _$BankConfigCopyWithImpl;
@useResult
$Res call({
 String id, String name, String url
});




}
/// @nodoc
class _$BankConfigCopyWithImpl<$Res>
    implements $BankConfigCopyWith<$Res> {
  _$BankConfigCopyWithImpl(this._self, this._then);

  final BankConfig _self;
  final $Res Function(BankConfig) _then;

/// Create a copy of BankConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? url = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BankConfig].
extension BankConfigPatterns on BankConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BankConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BankConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BankConfig value)  $default,){
final _that = this;
switch (_that) {
case _BankConfig():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BankConfig value)?  $default,){
final _that = this;
switch (_that) {
case _BankConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String url)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BankConfig() when $default != null:
return $default(_that.id,_that.name,_that.url);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String url)  $default,) {final _that = this;
switch (_that) {
case _BankConfig():
return $default(_that.id,_that.name,_that.url);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String url)?  $default,) {final _that = this;
switch (_that) {
case _BankConfig() when $default != null:
return $default(_that.id,_that.name,_that.url);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BankConfig implements BankConfig {
  const _BankConfig({required this.id, required this.name, required this.url});
  factory _BankConfig.fromJson(Map<String, dynamic> json) => _$BankConfigFromJson(json);

@override final  String id;
@override final  String name;
@override final  String url;

/// Create a copy of BankConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BankConfigCopyWith<_BankConfig> get copyWith => __$BankConfigCopyWithImpl<_BankConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BankConfigToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BankConfig&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.url, url) || other.url == url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,url);

@override
String toString() {
  return 'BankConfig(id: $id, name: $name, url: $url)';
}


}

/// @nodoc
abstract mixin class _$BankConfigCopyWith<$Res> implements $BankConfigCopyWith<$Res> {
  factory _$BankConfigCopyWith(_BankConfig value, $Res Function(_BankConfig) _then) = __$BankConfigCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String url
});




}
/// @nodoc
class __$BankConfigCopyWithImpl<$Res>
    implements _$BankConfigCopyWith<$Res> {
  __$BankConfigCopyWithImpl(this._self, this._then);

  final _BankConfig _self;
  final $Res Function(_BankConfig) _then;

/// Create a copy of BankConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? url = null,}) {
  return _then(_BankConfig(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
