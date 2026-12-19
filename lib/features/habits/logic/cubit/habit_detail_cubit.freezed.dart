// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'habit_detail_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HabitDetailState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitDetailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HabitDetailState()';
}


}

/// @nodoc
class $HabitDetailStateCopyWith<$Res>  {
$HabitDetailStateCopyWith(HabitDetailState _, $Res Function(HabitDetailState) __);
}


/// Adds pattern-matching-related methods to [HabitDetailState].
extension HabitDetailStatePatterns on HabitDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( HabitDetailLoading value)?  loading,TResult Function( HabitDetailLoaded value)?  loaded,TResult Function( HabitDetailNotFound value)?  notFound,TResult Function( HabitDetailFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case HabitDetailLoading() when loading != null:
return loading(_that);case HabitDetailLoaded() when loaded != null:
return loaded(_that);case HabitDetailNotFound() when notFound != null:
return notFound(_that);case HabitDetailFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( HabitDetailLoading value)  loading,required TResult Function( HabitDetailLoaded value)  loaded,required TResult Function( HabitDetailNotFound value)  notFound,required TResult Function( HabitDetailFailure value)  failure,}){
final _that = this;
switch (_that) {
case HabitDetailLoading():
return loading(_that);case HabitDetailLoaded():
return loaded(_that);case HabitDetailNotFound():
return notFound(_that);case HabitDetailFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( HabitDetailLoading value)?  loading,TResult? Function( HabitDetailLoaded value)?  loaded,TResult? Function( HabitDetailNotFound value)?  notFound,TResult? Function( HabitDetailFailure value)?  failure,}){
final _that = this;
switch (_that) {
case HabitDetailLoading() when loading != null:
return loading(_that);case HabitDetailLoaded() when loaded != null:
return loaded(_that);case HabitDetailNotFound() when notFound != null:
return notFound(_that);case HabitDetailFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( Habit habit,  HabitStats stats,  Set<DateTime> completedDays)?  loaded,TResult Function()?  notFound,TResult Function( String message)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case HabitDetailLoading() when loading != null:
return loading();case HabitDetailLoaded() when loaded != null:
return loaded(_that.habit,_that.stats,_that.completedDays);case HabitDetailNotFound() when notFound != null:
return notFound();case HabitDetailFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( Habit habit,  HabitStats stats,  Set<DateTime> completedDays)  loaded,required TResult Function()  notFound,required TResult Function( String message)  failure,}) {final _that = this;
switch (_that) {
case HabitDetailLoading():
return loading();case HabitDetailLoaded():
return loaded(_that.habit,_that.stats,_that.completedDays);case HabitDetailNotFound():
return notFound();case HabitDetailFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( Habit habit,  HabitStats stats,  Set<DateTime> completedDays)?  loaded,TResult? Function()?  notFound,TResult? Function( String message)?  failure,}) {final _that = this;
switch (_that) {
case HabitDetailLoading() when loading != null:
return loading();case HabitDetailLoaded() when loaded != null:
return loaded(_that.habit,_that.stats,_that.completedDays);case HabitDetailNotFound() when notFound != null:
return notFound();case HabitDetailFailure() when failure != null:
return failure(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class HabitDetailLoading implements HabitDetailState {
  const HabitDetailLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HabitDetailState.loading()';
}


}




/// @nodoc


class HabitDetailLoaded implements HabitDetailState {
  const HabitDetailLoaded({required this.habit, required this.stats,  Set<DateTime> completedDays = const <DateTime>{}}): _completedDays = completedDays;
  

 final  Habit habit;
 final  HabitStats stats;
 final  Set<DateTime> _completedDays;
@JsonKey() Set<DateTime> get completedDays {
  if (_completedDays is EqualUnmodifiableSetView) return _completedDays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_completedDays);
}


/// Create a copy of HabitDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HabitDetailLoadedCopyWith<HabitDetailLoaded> get copyWith => _$HabitDetailLoadedCopyWithImpl<HabitDetailLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitDetailLoaded&&const DeepCollectionEquality().equals(other.habit, habit)&&(identical(other.stats, stats) || other.stats == stats)&&const DeepCollectionEquality().equals(other._completedDays, _completedDays));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(habit),stats,const DeepCollectionEquality().hash(_completedDays));

@override
String toString() {
  return 'HabitDetailState.loaded(habit: $habit, stats: $stats, completedDays: $completedDays)';
}


}

/// @nodoc
abstract mixin class $HabitDetailLoadedCopyWith<$Res> implements $HabitDetailStateCopyWith<$Res> {
  factory $HabitDetailLoadedCopyWith(HabitDetailLoaded value, $Res Function(HabitDetailLoaded) _then) = _$HabitDetailLoadedCopyWithImpl;
@useResult
$Res call({
 Habit habit, HabitStats stats, Set<DateTime> completedDays
});




}
/// @nodoc
class _$HabitDetailLoadedCopyWithImpl<$Res>
    implements $HabitDetailLoadedCopyWith<$Res> {
  _$HabitDetailLoadedCopyWithImpl(this._self, this._then);

  final HabitDetailLoaded _self;
  final $Res Function(HabitDetailLoaded) _then;

/// Create a copy of HabitDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? habit = freezed,Object? stats = null,Object? completedDays = null,}) {
  return _then(HabitDetailLoaded(
habit: freezed == habit ? _self.habit : habit // ignore: cast_nullable_to_non_nullable
as Habit,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as HabitStats,completedDays: null == completedDays ? _self._completedDays : completedDays // ignore: cast_nullable_to_non_nullable
as Set<DateTime>,
  ));
}


}

/// @nodoc


class HabitDetailNotFound implements HabitDetailState {
  const HabitDetailNotFound();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitDetailNotFound);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HabitDetailState.notFound()';
}


}




/// @nodoc


class HabitDetailFailure implements HabitDetailState {
  const HabitDetailFailure(this.message);
  

 final  String message;

/// Create a copy of HabitDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HabitDetailFailureCopyWith<HabitDetailFailure> get copyWith => _$HabitDetailFailureCopyWithImpl<HabitDetailFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitDetailFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'HabitDetailState.failure(message: $message)';
}


}

/// @nodoc
abstract mixin class $HabitDetailFailureCopyWith<$Res> implements $HabitDetailStateCopyWith<$Res> {
  factory $HabitDetailFailureCopyWith(HabitDetailFailure value, $Res Function(HabitDetailFailure) _then) = _$HabitDetailFailureCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$HabitDetailFailureCopyWithImpl<$Res>
    implements $HabitDetailFailureCopyWith<$Res> {
  _$HabitDetailFailureCopyWithImpl(this._self, this._then);

  final HabitDetailFailure _self;
  final $Res Function(HabitDetailFailure) _then;

/// Create a copy of HabitDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(HabitDetailFailure(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
