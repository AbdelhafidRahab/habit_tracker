// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'habit_list_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HabitListState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitListState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HabitListState()';
}


}

/// @nodoc
class $HabitListStateCopyWith<$Res>  {
$HabitListStateCopyWith(HabitListState _, $Res Function(HabitListState) __);
}


/// Adds pattern-matching-related methods to [HabitListState].
extension HabitListStatePatterns on HabitListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( HabitListLoading value)?  loading,TResult Function( HabitListLoaded value)?  loaded,TResult Function( HabitListFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case HabitListLoading() when loading != null:
return loading(_that);case HabitListLoaded() when loaded != null:
return loaded(_that);case HabitListFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( HabitListLoading value)  loading,required TResult Function( HabitListLoaded value)  loaded,required TResult Function( HabitListFailure value)  failure,}){
final _that = this;
switch (_that) {
case HabitListLoading():
return loading(_that);case HabitListLoaded():
return loaded(_that);case HabitListFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( HabitListLoading value)?  loading,TResult? Function( HabitListLoaded value)?  loaded,TResult? Function( HabitListFailure value)?  failure,}){
final _that = this;
switch (_that) {
case HabitListLoading() when loading != null:
return loading(_that);case HabitListLoaded() when loaded != null:
return loaded(_that);case HabitListFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<Habit> habits,  Map<int, int> streaksByHabitId)?  loaded,TResult Function( String message)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case HabitListLoading() when loading != null:
return loading();case HabitListLoaded() when loaded != null:
return loaded(_that.habits,_that.streaksByHabitId);case HabitListFailure() when failure != null:
return failure(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<Habit> habits,  Map<int, int> streaksByHabitId)  loaded,required TResult Function( String message)  failure,}) {final _that = this;
switch (_that) {
case HabitListLoading():
return loading();case HabitListLoaded():
return loaded(_that.habits,_that.streaksByHabitId);case HabitListFailure():
return failure(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<Habit> habits,  Map<int, int> streaksByHabitId)?  loaded,TResult? Function( String message)?  failure,}) {final _that = this;
switch (_that) {
case HabitListLoading() when loading != null:
return loading();case HabitListLoaded() when loaded != null:
return loaded(_that.habits,_that.streaksByHabitId);case HabitListFailure() when failure != null:
return failure(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class HabitListLoading implements HabitListState {
  const HabitListLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitListLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HabitListState.loading()';
}


}




/// @nodoc


class HabitListLoaded implements HabitListState {
  const HabitListLoaded( List<Habit> habits, { Map<int, int> streaksByHabitId = const <int, int>{}}): _habits = habits,_streaksByHabitId = streaksByHabitId;
  

 final  List<Habit> _habits;
 List<Habit> get habits {
  if (_habits is EqualUnmodifiableListView) return _habits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_habits);
}

 final  Map<int, int> _streaksByHabitId;
@JsonKey() Map<int, int> get streaksByHabitId {
  if (_streaksByHabitId is EqualUnmodifiableMapView) return _streaksByHabitId;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_streaksByHabitId);
}


/// Create a copy of HabitListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HabitListLoadedCopyWith<HabitListLoaded> get copyWith => _$HabitListLoadedCopyWithImpl<HabitListLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitListLoaded&&const DeepCollectionEquality().equals(other._habits, _habits)&&const DeepCollectionEquality().equals(other._streaksByHabitId, _streaksByHabitId));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_habits),const DeepCollectionEquality().hash(_streaksByHabitId));

@override
String toString() {
  return 'HabitListState.loaded(habits: $habits, streaksByHabitId: $streaksByHabitId)';
}


}

/// @nodoc
abstract mixin class $HabitListLoadedCopyWith<$Res> implements $HabitListStateCopyWith<$Res> {
  factory $HabitListLoadedCopyWith(HabitListLoaded value, $Res Function(HabitListLoaded) _then) = _$HabitListLoadedCopyWithImpl;
@useResult
$Res call({
 List<Habit> habits, Map<int, int> streaksByHabitId
});




}
/// @nodoc
class _$HabitListLoadedCopyWithImpl<$Res>
    implements $HabitListLoadedCopyWith<$Res> {
  _$HabitListLoadedCopyWithImpl(this._self, this._then);

  final HabitListLoaded _self;
  final $Res Function(HabitListLoaded) _then;

/// Create a copy of HabitListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? habits = null,Object? streaksByHabitId = null,}) {
  return _then(HabitListLoaded(
null == habits ? _self._habits : habits // ignore: cast_nullable_to_non_nullable
as List<Habit>,streaksByHabitId: null == streaksByHabitId ? _self._streaksByHabitId : streaksByHabitId // ignore: cast_nullable_to_non_nullable
as Map<int, int>,
  ));
}


}

/// @nodoc


class HabitListFailure implements HabitListState {
  const HabitListFailure(this.message);
  

 final  String message;

/// Create a copy of HabitListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HabitListFailureCopyWith<HabitListFailure> get copyWith => _$HabitListFailureCopyWithImpl<HabitListFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitListFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'HabitListState.failure(message: $message)';
}


}

/// @nodoc
abstract mixin class $HabitListFailureCopyWith<$Res> implements $HabitListStateCopyWith<$Res> {
  factory $HabitListFailureCopyWith(HabitListFailure value, $Res Function(HabitListFailure) _then) = _$HabitListFailureCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$HabitListFailureCopyWithImpl<$Res>
    implements $HabitListFailureCopyWith<$Res> {
  _$HabitListFailureCopyWithImpl(this._self, this._then);

  final HabitListFailure _self;
  final $Res Function(HabitListFailure) _then;

/// Create a copy of HabitListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(HabitListFailure(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
