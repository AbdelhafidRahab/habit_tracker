// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'insights_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InsightsState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InsightsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InsightsState()';
}


}

/// @nodoc
class $InsightsStateCopyWith<$Res>  {
$InsightsStateCopyWith(InsightsState _, $Res Function(InsightsState) __);
}


/// Adds pattern-matching-related methods to [InsightsState].
extension InsightsStatePatterns on InsightsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InsightsLoading value)?  loading,TResult Function( InsightsLoaded value)?  loaded,TResult Function( InsightsFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InsightsLoading() when loading != null:
return loading(_that);case InsightsLoaded() when loaded != null:
return loaded(_that);case InsightsFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InsightsLoading value)  loading,required TResult Function( InsightsLoaded value)  loaded,required TResult Function( InsightsFailure value)  failure,}){
final _that = this;
switch (_that) {
case InsightsLoading():
return loading(_that);case InsightsLoaded():
return loaded(_that);case InsightsFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InsightsLoading value)?  loading,TResult? Function( InsightsLoaded value)?  loaded,TResult? Function( InsightsFailure value)?  failure,}){
final _that = this;
switch (_that) {
case InsightsLoading() when loading != null:
return loading(_that);case InsightsLoaded() when loaded != null:
return loaded(_that);case InsightsFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AggregateInsights insights,  bool hasActiveHabits)?  loaded,TResult Function( String message)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InsightsLoading() when loading != null:
return loading();case InsightsLoaded() when loaded != null:
return loaded(_that.insights,_that.hasActiveHabits);case InsightsFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AggregateInsights insights,  bool hasActiveHabits)  loaded,required TResult Function( String message)  failure,}) {final _that = this;
switch (_that) {
case InsightsLoading():
return loading();case InsightsLoaded():
return loaded(_that.insights,_that.hasActiveHabits);case InsightsFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AggregateInsights insights,  bool hasActiveHabits)?  loaded,TResult? Function( String message)?  failure,}) {final _that = this;
switch (_that) {
case InsightsLoading() when loading != null:
return loading();case InsightsLoaded() when loaded != null:
return loaded(_that.insights,_that.hasActiveHabits);case InsightsFailure() when failure != null:
return failure(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class InsightsLoading implements InsightsState {
  const InsightsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InsightsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InsightsState.loading()';
}


}




/// @nodoc


class InsightsLoaded implements InsightsState {
  const InsightsLoaded({required this.insights, required this.hasActiveHabits});
  

 final  AggregateInsights insights;
 final  bool hasActiveHabits;

/// Create a copy of InsightsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InsightsLoadedCopyWith<InsightsLoaded> get copyWith => _$InsightsLoadedCopyWithImpl<InsightsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InsightsLoaded&&(identical(other.insights, insights) || other.insights == insights)&&(identical(other.hasActiveHabits, hasActiveHabits) || other.hasActiveHabits == hasActiveHabits));
}


@override
int get hashCode => Object.hash(runtimeType,insights,hasActiveHabits);

@override
String toString() {
  return 'InsightsState.loaded(insights: $insights, hasActiveHabits: $hasActiveHabits)';
}


}

/// @nodoc
abstract mixin class $InsightsLoadedCopyWith<$Res> implements $InsightsStateCopyWith<$Res> {
  factory $InsightsLoadedCopyWith(InsightsLoaded value, $Res Function(InsightsLoaded) _then) = _$InsightsLoadedCopyWithImpl;
@useResult
$Res call({
 AggregateInsights insights, bool hasActiveHabits
});




}
/// @nodoc
class _$InsightsLoadedCopyWithImpl<$Res>
    implements $InsightsLoadedCopyWith<$Res> {
  _$InsightsLoadedCopyWithImpl(this._self, this._then);

  final InsightsLoaded _self;
  final $Res Function(InsightsLoaded) _then;

/// Create a copy of InsightsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? insights = null,Object? hasActiveHabits = null,}) {
  return _then(InsightsLoaded(
insights: null == insights ? _self.insights : insights // ignore: cast_nullable_to_non_nullable
as AggregateInsights,hasActiveHabits: null == hasActiveHabits ? _self.hasActiveHabits : hasActiveHabits // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class InsightsFailure implements InsightsState {
  const InsightsFailure(this.message);
  

 final  String message;

/// Create a copy of InsightsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InsightsFailureCopyWith<InsightsFailure> get copyWith => _$InsightsFailureCopyWithImpl<InsightsFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InsightsFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'InsightsState.failure(message: $message)';
}


}

/// @nodoc
abstract mixin class $InsightsFailureCopyWith<$Res> implements $InsightsStateCopyWith<$Res> {
  factory $InsightsFailureCopyWith(InsightsFailure value, $Res Function(InsightsFailure) _then) = _$InsightsFailureCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$InsightsFailureCopyWithImpl<$Res>
    implements $InsightsFailureCopyWith<$Res> {
  _$InsightsFailureCopyWithImpl(this._self, this._then);

  final InsightsFailure _self;
  final $Res Function(InsightsFailure) _then;

/// Create a copy of InsightsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(InsightsFailure(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
