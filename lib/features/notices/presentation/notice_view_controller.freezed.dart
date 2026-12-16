// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_view_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticeViewState {

 NoticeFilter get filter; String? get expandedId;
/// Create a copy of NoticeViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeViewStateCopyWith<NoticeViewState> get copyWith => _$NoticeViewStateCopyWithImpl<NoticeViewState>(this as NoticeViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticeViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeViewState&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&(identical(other.expandedId, _this.expandedId) || other.expandedId == _this.expandedId));
}


@override
int get hashCode {
  final _this = this as NoticeViewState;
  return Object.hash(runtimeType,_this.filter,_this.expandedId);
}

@override
String toString() {
  final _this = this as NoticeViewState;
  return 'NoticeViewState(filter: ${_this.filter}, expandedId: ${_this.expandedId})';
}


}

/// @nodoc
abstract mixin class $NoticeViewStateCopyWith<$Res>  {
  factory $NoticeViewStateCopyWith(NoticeViewState value, $Res Function(NoticeViewState) _then) = _$NoticeViewStateCopyWithImpl;
@useResult
$Res call({
 NoticeFilter filter, String? expandedId
});




}
/// @nodoc
class _$NoticeViewStateCopyWithImpl<$Res>
    implements $NoticeViewStateCopyWith<$Res> {
  _$NoticeViewStateCopyWithImpl(this._self, this._then);

  final NoticeViewState _self;
  final $Res Function(NoticeViewState) _then;

/// Create a copy of NoticeViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filter = null,Object? expandedId = freezed,}) {
  return _then(NoticeViewState(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,expandedId: freezed == expandedId ? _self.expandedId : expandedId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeViewState].
extension NoticeViewStatePatterns on NoticeViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeViewState value)  $default,){
final _that = this;
switch (_that) {
case _NoticeViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeViewState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NoticeFilter filter,  String? expandedId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeViewState() when $default != null:
return $default(_that.filter,_that.expandedId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NoticeFilter filter,  String? expandedId)  $default,) {final _that = this;
switch (_that) {
case _NoticeViewState():
return $default(_that.filter,_that.expandedId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NoticeFilter filter,  String? expandedId)?  $default,) {final _that = this;
switch (_that) {
case _NoticeViewState() when $default != null:
return $default(_that.filter,_that.expandedId);case _:
  return null;

}
}

}

/// @nodoc


class _NoticeViewState implements NoticeViewState {
  const _NoticeViewState({this.filter = NoticeFilter.all, this.expandedId});
  

@override@JsonKey() final  NoticeFilter filter;
@override final  String? expandedId;

/// Create a copy of NoticeViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeViewStateCopyWith<_NoticeViewState> get copyWith => __$NoticeViewStateCopyWithImpl<_NoticeViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeViewState&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.expandedId, expandedId) || other.expandedId == expandedId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter,expandedId);
}

@override
String toString() {
    return 'NoticeViewState(filter: $filter, expandedId: $expandedId)';
}


}

/// @nodoc
abstract mixin class _$NoticeViewStateCopyWith<$Res> implements $NoticeViewStateCopyWith<$Res> {
  factory _$NoticeViewStateCopyWith(_NoticeViewState value, $Res Function(_NoticeViewState) _then) = __$NoticeViewStateCopyWithImpl;
@override @useResult
$Res call({
 NoticeFilter filter, String? expandedId
});




}
/// @nodoc
class __$NoticeViewStateCopyWithImpl<$Res>
    implements _$NoticeViewStateCopyWith<$Res> {
  __$NoticeViewStateCopyWithImpl(this._self, this._then);

  final _NoticeViewState _self;
  final $Res Function(_NoticeViewState) _then;

/// Create a copy of NoticeViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? expandedId = freezed,}) {
  return _then(_NoticeViewState(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,expandedId: freezed == expandedId ? _self.expandedId : expandedId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
