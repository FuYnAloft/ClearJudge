// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'runner_defs.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RunnerProfile {

 String get id; String get base; String get name; RunnerType get type; Map<String, dynamic> get staticConfig;
/// Create a copy of RunnerProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RunnerProfileCopyWith<RunnerProfile> get copyWith => _$RunnerProfileCopyWithImpl<RunnerProfile>(this as RunnerProfile, _$identity);

  /// Serializes this RunnerProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RunnerProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.base, base) || other.base == base)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other.staticConfig, staticConfig));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,base,name,type,const DeepCollectionEquality().hash(staticConfig));

@override
String toString() {
  return 'RunnerProfile(id: $id, base: $base, name: $name, type: $type, staticConfig: $staticConfig)';
}


}

/// @nodoc
abstract mixin class $RunnerProfileCopyWith<$Res>  {
  factory $RunnerProfileCopyWith(RunnerProfile value, $Res Function(RunnerProfile) _then) = _$RunnerProfileCopyWithImpl;
@useResult
$Res call({
 String id, String base, String name, RunnerType type, Map<String, dynamic> staticConfig
});




}
/// @nodoc
class _$RunnerProfileCopyWithImpl<$Res>
    implements $RunnerProfileCopyWith<$Res> {
  _$RunnerProfileCopyWithImpl(this._self, this._then);

  final RunnerProfile _self;
  final $Res Function(RunnerProfile) _then;

/// Create a copy of RunnerProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? base = null,Object? name = null,Object? type = null,Object? staticConfig = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,base: null == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as RunnerType,staticConfig: null == staticConfig ? _self.staticConfig : staticConfig // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [RunnerProfile].
extension RunnerProfilePatterns on RunnerProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RunnerProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RunnerProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RunnerProfile value)  $default,){
final _that = this;
switch (_that) {
case _RunnerProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RunnerProfile value)?  $default,){
final _that = this;
switch (_that) {
case _RunnerProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String base,  String name,  RunnerType type,  Map<String, dynamic> staticConfig)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RunnerProfile() when $default != null:
return $default(_that.id,_that.base,_that.name,_that.type,_that.staticConfig);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String base,  String name,  RunnerType type,  Map<String, dynamic> staticConfig)  $default,) {final _that = this;
switch (_that) {
case _RunnerProfile():
return $default(_that.id,_that.base,_that.name,_that.type,_that.staticConfig);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String base,  String name,  RunnerType type,  Map<String, dynamic> staticConfig)?  $default,) {final _that = this;
switch (_that) {
case _RunnerProfile() when $default != null:
return $default(_that.id,_that.base,_that.name,_that.type,_that.staticConfig);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RunnerProfile implements RunnerProfile {
  const _RunnerProfile({required this.id, required this.base, required this.name, required this.type, final  Map<String, dynamic> staticConfig = const {}}): _staticConfig = staticConfig;
  factory _RunnerProfile.fromJson(Map<String, dynamic> json) => _$RunnerProfileFromJson(json);

@override final  String id;
@override final  String base;
@override final  String name;
@override final  RunnerType type;
 final  Map<String, dynamic> _staticConfig;
@override@JsonKey() Map<String, dynamic> get staticConfig {
  if (_staticConfig is EqualUnmodifiableMapView) return _staticConfig;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_staticConfig);
}


/// Create a copy of RunnerProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RunnerProfileCopyWith<_RunnerProfile> get copyWith => __$RunnerProfileCopyWithImpl<_RunnerProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RunnerProfileToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RunnerProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.base, base) || other.base == base)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other._staticConfig, _staticConfig));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,base,name,type,const DeepCollectionEquality().hash(_staticConfig));

@override
String toString() {
  return 'RunnerProfile(id: $id, base: $base, name: $name, type: $type, staticConfig: $staticConfig)';
}


}

/// @nodoc
abstract mixin class _$RunnerProfileCopyWith<$Res> implements $RunnerProfileCopyWith<$Res> {
  factory _$RunnerProfileCopyWith(_RunnerProfile value, $Res Function(_RunnerProfile) _then) = __$RunnerProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String base, String name, RunnerType type, Map<String, dynamic> staticConfig
});




}
/// @nodoc
class __$RunnerProfileCopyWithImpl<$Res>
    implements _$RunnerProfileCopyWith<$Res> {
  __$RunnerProfileCopyWithImpl(this._self, this._then);

  final _RunnerProfile _self;
  final $Res Function(_RunnerProfile) _then;

/// Create a copy of RunnerProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? base = null,Object? name = null,Object? type = null,Object? staticConfig = null,}) {
  return _then(_RunnerProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,base: null == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as RunnerType,staticConfig: null == staticConfig ? _self._staticConfig : staticConfig // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}

// dart format on
