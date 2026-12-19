// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'today_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TodayHabit {

 Habit get habit; bool get isCompleted; int get currentStreak; List<HabitHeatmapCell> get recentDays;
/// Create a copy of TodayHabit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodayHabitCopyWith<TodayHabit> get copyWith => _$TodayHabitCopyWithImpl<TodayHabit>(this as TodayHabit, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodayHabit&&const DeepCollectionEquality().equals(other.habit, habit)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.currentStreak, currentStreak) || other.currentStreak == currentStreak)&&const DeepCollectionEquality().equals(other.recentDays, recentDays));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(habit),isCompleted,currentStreak,const DeepCollectionEquality().hash(recentDays));

@override
String toString() {
  return 'TodayHabit(habit: $habit, isCompleted: $isCompleted, currentStreak: $currentStreak, recentDays: $recentDays)';
}


}

/// @nodoc
abstract mixin class $TodayHabitCopyWith<$Res>  {
  factory $TodayHabitCopyWith(TodayHabit value, $Res Function(TodayHabit) _then) = _$TodayHabitCopyWithImpl;
@useResult
$Res call({
 Habit habit, bool isCompleted, int currentStreak, List<HabitHeatmapCell> recentDays
});




}
/// @nodoc
class _$TodayHabitCopyWithImpl<$Res>
    implements $TodayHabitCopyWith<$Res> {
  _$TodayHabitCopyWithImpl(this._self, this._then);

  final TodayHabit _self;
  final $Res Function(TodayHabit) _then;

/// Create a copy of TodayHabit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? habit = freezed,Object? isCompleted = null,Object? currentStreak = null,Object? recentDays = null,}) {
  return _then(TodayHabit(
habit: freezed == habit ? _self.habit : habit // ignore: cast_nullable_to_non_nullable
as Habit,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,currentStreak: null == currentStreak ? _self.currentStreak : currentStreak // ignore: cast_nullable_to_non_nullable
as int,recentDays: null == recentDays ? _self.recentDays : recentDays // ignore: cast_nullable_to_non_nullable
as List<HabitHeatmapCell>,
  ));
}

}


/// Adds pattern-matching-related methods to [TodayHabit].
extension TodayHabitPatterns on TodayHabit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TodayHabit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TodayHabit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TodayHabit value)  $default,){
final _that = this;
switch (_that) {
case _TodayHabit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TodayHabit value)?  $default,){
final _that = this;
switch (_that) {
case _TodayHabit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Habit habit,  bool isCompleted,  int currentStreak,  List<HabitHeatmapCell> recentDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TodayHabit() when $default != null:
return $default(_that.habit,_that.isCompleted,_that.currentStreak,_that.recentDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Habit habit,  bool isCompleted,  int currentStreak,  List<HabitHeatmapCell> recentDays)  $default,) {final _that = this;
switch (_that) {
case _TodayHabit():
return $default(_that.habit,_that.isCompleted,_that.currentStreak,_that.recentDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Habit habit,  bool isCompleted,  int currentStreak,  List<HabitHeatmapCell> recentDays)?  $default,) {final _that = this;
switch (_that) {
case _TodayHabit() when $default != null:
return $default(_that.habit,_that.isCompleted,_that.currentStreak,_that.recentDays);case _:
  return null;

}
}

}

/// @nodoc


class _TodayHabit implements TodayHabit {
  const _TodayHabit({required this.habit, required this.isCompleted, this.currentStreak = 0,  List<HabitHeatmapCell> recentDays = const <HabitHeatmapCell>[]}): _recentDays = recentDays;
  

@override final  Habit habit;
@override final  bool isCompleted;
@override@JsonKey() final  int currentStreak;
 final  List<HabitHeatmapCell> _recentDays;
@override@JsonKey() List<HabitHeatmapCell> get recentDays {
  if (_recentDays is EqualUnmodifiableListView) return _recentDays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recentDays);
}


/// Create a copy of TodayHabit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TodayHabitCopyWith<_TodayHabit> get copyWith => __$TodayHabitCopyWithImpl<_TodayHabit>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TodayHabit&&const DeepCollectionEquality().equals(other.habit, habit)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.currentStreak, currentStreak) || other.currentStreak == currentStreak)&&const DeepCollectionEquality().equals(other._recentDays, _recentDays));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(habit),isCompleted,currentStreak,const DeepCollectionEquality().hash(_recentDays));

@override
String toString() {
  return 'TodayHabit(habit: $habit, isCompleted: $isCompleted, currentStreak: $currentStreak, recentDays: $recentDays)';
}


}

/// @nodoc
abstract mixin class _$TodayHabitCopyWith<$Res> implements $TodayHabitCopyWith<$Res> {
  factory _$TodayHabitCopyWith(_TodayHabit value, $Res Function(_TodayHabit) _then) = __$TodayHabitCopyWithImpl;
@override @useResult
$Res call({
 Habit habit, bool isCompleted, int currentStreak, List<HabitHeatmapCell> recentDays
});




}
/// @nodoc
class __$TodayHabitCopyWithImpl<$Res>
    implements _$TodayHabitCopyWith<$Res> {
  __$TodayHabitCopyWithImpl(this._self, this._then);

  final _TodayHabit _self;
  final $Res Function(_TodayHabit) _then;

/// Create a copy of TodayHabit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? habit = freezed,Object? isCompleted = null,Object? currentStreak = null,Object? recentDays = null,}) {
  return _then(_TodayHabit(
habit: freezed == habit ? _self.habit : habit // ignore: cast_nullable_to_non_nullable
as Habit,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,currentStreak: null == currentStreak ? _self.currentStreak : currentStreak // ignore: cast_nullable_to_non_nullable
as int,recentDays: null == recentDays ? _self._recentDays : recentDays // ignore: cast_nullable_to_non_nullable
as List<HabitHeatmapCell>,
  ));
}


}

/// @nodoc
mixin _$TodayState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodayState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TodayState()';
}


}

/// @nodoc
class $TodayStateCopyWith<$Res>  {
$TodayStateCopyWith(TodayState _, $Res Function(TodayState) __);
}


/// Adds pattern-matching-related methods to [TodayState].
extension TodayStatePatterns on TodayState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TodayLoading value)?  loading,TResult Function( TodayLoaded value)?  loaded,TResult Function( TodayFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TodayLoading() when loading != null:
return loading(_that);case TodayLoaded() when loaded != null:
return loaded(_that);case TodayFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TodayLoading value)  loading,required TResult Function( TodayLoaded value)  loaded,required TResult Function( TodayFailure value)  failure,}){
final _that = this;
switch (_that) {
case TodayLoading():
return loading(_that);case TodayLoaded():
return loaded(_that);case TodayFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TodayLoading value)?  loading,TResult? Function( TodayLoaded value)?  loaded,TResult? Function( TodayFailure value)?  failure,}){
final _that = this;
switch (_that) {
case TodayLoading() when loading != null:
return loading(_that);case TodayLoaded() when loaded != null:
return loaded(_that);case TodayFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( DateTime date,  List<TodayHabit> habits,  bool hasActiveHabits)?  loaded,TResult Function( String message)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TodayLoading() when loading != null:
return loading();case TodayLoaded() when loaded != null:
return loaded(_that.date,_that.habits,_that.hasActiveHabits);case TodayFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( DateTime date,  List<TodayHabit> habits,  bool hasActiveHabits)  loaded,required TResult Function( String message)  failure,}) {final _that = this;
switch (_that) {
case TodayLoading():
return loading();case TodayLoaded():
return loaded(_that.date,_that.habits,_that.hasActiveHabits);case TodayFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( DateTime date,  List<TodayHabit> habits,  bool hasActiveHabits)?  loaded,TResult? Function( String message)?  failure,}) {final _that = this;
switch (_that) {
case TodayLoading() when loading != null:
return loading();case TodayLoaded() when loaded != null:
return loaded(_that.date,_that.habits,_that.hasActiveHabits);case TodayFailure() when failure != null:
return failure(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class TodayLoading implements TodayState {
  const TodayLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodayLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TodayState.loading()';
}


}




/// @nodoc


class TodayLoaded implements TodayState {
  const TodayLoaded({required this.date, required  List<TodayHabit> habits, required this.hasActiveHabits}): _habits = habits;
  

 final  DateTime date;
 final  List<TodayHabit> _habits;
 List<TodayHabit> get habits {
  if (_habits is EqualUnmodifiableListView) return _habits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_habits);
}

 final  bool hasActiveHabits;

/// Create a copy of TodayState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodayLoadedCopyWith<TodayLoaded> get copyWith => _$TodayLoadedCopyWithImpl<TodayLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodayLoaded&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other._habits, _habits)&&(identical(other.hasActiveHabits, hasActiveHabits) || other.hasActiveHabits == hasActiveHabits));
}


@override
int get hashCode => Object.hash(runtimeType,date,const DeepCollectionEquality().hash(_habits),hasActiveHabits);

@override
String toString() {
  return 'TodayState.loaded(date: $date, habits: $habits, hasActiveHabits: $hasActiveHabits)';
}


}

/// @nodoc
abstract mixin class $TodayLoadedCopyWith<$Res> implements $TodayStateCopyWith<$Res> {
  factory $TodayLoadedCopyWith(TodayLoaded value, $Res Function(TodayLoaded) _then) = _$TodayLoadedCopyWithImpl;
@useResult
$Res call({
 DateTime date, List<TodayHabit> habits, bool hasActiveHabits
});




}
/// @nodoc
class _$TodayLoadedCopyWithImpl<$Res>
    implements $TodayLoadedCopyWith<$Res> {
  _$TodayLoadedCopyWithImpl(this._self, this._then);

  final TodayLoaded _self;
  final $Res Function(TodayLoaded) _then;

/// Create a copy of TodayState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? date = null,Object? habits = null,Object? hasActiveHabits = null,}) {
  return _then(TodayLoaded(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,habits: null == habits ? _self._habits : habits // ignore: cast_nullable_to_non_nullable
as List<TodayHabit>,hasActiveHabits: null == hasActiveHabits ? _self.hasActiveHabits : hasActiveHabits // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class TodayFailure implements TodayState {
  const TodayFailure(this.message);
  

 final  String message;

/// Create a copy of TodayState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodayFailureCopyWith<TodayFailure> get copyWith => _$TodayFailureCopyWithImpl<TodayFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodayFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'TodayState.failure(message: $message)';
}


}

/// @nodoc
abstract mixin class $TodayFailureCopyWith<$Res> implements $TodayStateCopyWith<$Res> {
  factory $TodayFailureCopyWith(TodayFailure value, $Res Function(TodayFailure) _then) = _$TodayFailureCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$TodayFailureCopyWithImpl<$Res>
    implements $TodayFailureCopyWith<$Res> {
  _$TodayFailureCopyWithImpl(this._self, this._then);

  final TodayFailure _self;
  final $Res Function(TodayFailure) _then;

/// Create a copy of TodayState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(TodayFailure(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
