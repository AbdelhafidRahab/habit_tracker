// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'habit_form_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HabitFormState {

 HabitFormStatus get status;/// Id of the habit being edited, or `null` when creating a new habit.
 int? get habitId; String get name; String get iconName; int get color; int get scheduleMask;/// Minutes since midnight (`0..1439`), or `null` if reminder is off.
 int? get reminderMinutes; bool get isArchived;/// Whether validation errors should be shown (set after a save attempt).
 bool get showValidation; String? get errorMessage;
/// Create a copy of HabitFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HabitFormStateCopyWith<HabitFormState> get copyWith => _$HabitFormStateCopyWithImpl<HabitFormState>(this as HabitFormState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitFormState&&(identical(other.status, status) || other.status == status)&&(identical(other.habitId, habitId) || other.habitId == habitId)&&(identical(other.name, name) || other.name == name)&&(identical(other.iconName, iconName) || other.iconName == iconName)&&(identical(other.color, color) || other.color == color)&&(identical(other.scheduleMask, scheduleMask) || other.scheduleMask == scheduleMask)&&(identical(other.reminderMinutes, reminderMinutes) || other.reminderMinutes == reminderMinutes)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.showValidation, showValidation) || other.showValidation == showValidation)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,habitId,name,iconName,color,scheduleMask,reminderMinutes,isArchived,showValidation,errorMessage);

@override
String toString() {
  return 'HabitFormState(status: $status, habitId: $habitId, name: $name, iconName: $iconName, color: $color, scheduleMask: $scheduleMask, reminderMinutes: $reminderMinutes, isArchived: $isArchived, showValidation: $showValidation, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $HabitFormStateCopyWith<$Res>  {
  factory $HabitFormStateCopyWith(HabitFormState value, $Res Function(HabitFormState) _then) = _$HabitFormStateCopyWithImpl;
@useResult
$Res call({
 HabitFormStatus status, int? habitId, String name, String iconName, int color, int scheduleMask, int? reminderMinutes, bool isArchived, bool showValidation, String? errorMessage
});




}
/// @nodoc
class _$HabitFormStateCopyWithImpl<$Res>
    implements $HabitFormStateCopyWith<$Res> {
  _$HabitFormStateCopyWithImpl(this._self, this._then);

  final HabitFormState _self;
  final $Res Function(HabitFormState) _then;

/// Create a copy of HabitFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? habitId = freezed,Object? name = null,Object? iconName = null,Object? color = null,Object? scheduleMask = null,Object? reminderMinutes = freezed,Object? isArchived = null,Object? showValidation = null,Object? errorMessage = freezed,}) {
  return _then(HabitFormState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as HabitFormStatus,habitId: freezed == habitId ? _self.habitId : habitId // ignore: cast_nullable_to_non_nullable
as int?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,iconName: null == iconName ? _self.iconName : iconName // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,scheduleMask: null == scheduleMask ? _self.scheduleMask : scheduleMask // ignore: cast_nullable_to_non_nullable
as int,reminderMinutes: freezed == reminderMinutes ? _self.reminderMinutes : reminderMinutes // ignore: cast_nullable_to_non_nullable
as int?,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,showValidation: null == showValidation ? _self.showValidation : showValidation // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HabitFormState].
extension HabitFormStatePatterns on HabitFormState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HabitFormState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HabitFormState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HabitFormState value)  $default,){
final _that = this;
switch (_that) {
case _HabitFormState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HabitFormState value)?  $default,){
final _that = this;
switch (_that) {
case _HabitFormState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( HabitFormStatus status,  int? habitId,  String name,  String iconName,  int color,  int scheduleMask,  int? reminderMinutes,  bool isArchived,  bool showValidation,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HabitFormState() when $default != null:
return $default(_that.status,_that.habitId,_that.name,_that.iconName,_that.color,_that.scheduleMask,_that.reminderMinutes,_that.isArchived,_that.showValidation,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( HabitFormStatus status,  int? habitId,  String name,  String iconName,  int color,  int scheduleMask,  int? reminderMinutes,  bool isArchived,  bool showValidation,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _HabitFormState():
return $default(_that.status,_that.habitId,_that.name,_that.iconName,_that.color,_that.scheduleMask,_that.reminderMinutes,_that.isArchived,_that.showValidation,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( HabitFormStatus status,  int? habitId,  String name,  String iconName,  int color,  int scheduleMask,  int? reminderMinutes,  bool isArchived,  bool showValidation,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _HabitFormState() when $default != null:
return $default(_that.status,_that.habitId,_that.name,_that.iconName,_that.color,_that.scheduleMask,_that.reminderMinutes,_that.isArchived,_that.showValidation,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _HabitFormState extends HabitFormState {
  const _HabitFormState({this.status = HabitFormStatus.loading, this.habitId, this.name = '', this.iconName = HabitIcons.defaultName, this.color = HabitPalette.defaultColor, this.scheduleMask = Schedule.everyDay, this.reminderMinutes, this.isArchived = false, this.showValidation = false, this.errorMessage}): super._();
  

@override@JsonKey() final  HabitFormStatus status;
/// Id of the habit being edited, or `null` when creating a new habit.
@override final  int? habitId;
@override@JsonKey() final  String name;
@override@JsonKey() final  String iconName;
@override@JsonKey() final  int color;
@override@JsonKey() final  int scheduleMask;
/// Minutes since midnight (`0..1439`), or `null` if reminder is off.
@override final  int? reminderMinutes;
@override@JsonKey() final  bool isArchived;
/// Whether validation errors should be shown (set after a save attempt).
@override@JsonKey() final  bool showValidation;
@override final  String? errorMessage;

/// Create a copy of HabitFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HabitFormStateCopyWith<_HabitFormState> get copyWith => __$HabitFormStateCopyWithImpl<_HabitFormState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HabitFormState&&(identical(other.status, status) || other.status == status)&&(identical(other.habitId, habitId) || other.habitId == habitId)&&(identical(other.name, name) || other.name == name)&&(identical(other.iconName, iconName) || other.iconName == iconName)&&(identical(other.color, color) || other.color == color)&&(identical(other.scheduleMask, scheduleMask) || other.scheduleMask == scheduleMask)&&(identical(other.reminderMinutes, reminderMinutes) || other.reminderMinutes == reminderMinutes)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.showValidation, showValidation) || other.showValidation == showValidation)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,habitId,name,iconName,color,scheduleMask,reminderMinutes,isArchived,showValidation,errorMessage);

@override
String toString() {
  return 'HabitFormState(status: $status, habitId: $habitId, name: $name, iconName: $iconName, color: $color, scheduleMask: $scheduleMask, reminderMinutes: $reminderMinutes, isArchived: $isArchived, showValidation: $showValidation, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$HabitFormStateCopyWith<$Res> implements $HabitFormStateCopyWith<$Res> {
  factory _$HabitFormStateCopyWith(_HabitFormState value, $Res Function(_HabitFormState) _then) = __$HabitFormStateCopyWithImpl;
@override @useResult
$Res call({
 HabitFormStatus status, int? habitId, String name, String iconName, int color, int scheduleMask, int? reminderMinutes, bool isArchived, bool showValidation, String? errorMessage
});




}
/// @nodoc
class __$HabitFormStateCopyWithImpl<$Res>
    implements _$HabitFormStateCopyWith<$Res> {
  __$HabitFormStateCopyWithImpl(this._self, this._then);

  final _HabitFormState _self;
  final $Res Function(_HabitFormState) _then;

/// Create a copy of HabitFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? habitId = freezed,Object? name = null,Object? iconName = null,Object? color = null,Object? scheduleMask = null,Object? reminderMinutes = freezed,Object? isArchived = null,Object? showValidation = null,Object? errorMessage = freezed,}) {
  return _then(_HabitFormState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as HabitFormStatus,habitId: freezed == habitId ? _self.habitId : habitId // ignore: cast_nullable_to_non_nullable
as int?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,iconName: null == iconName ? _self.iconName : iconName // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,scheduleMask: null == scheduleMask ? _self.scheduleMask : scheduleMask // ignore: cast_nullable_to_non_nullable
as int,reminderMinutes: freezed == reminderMinutes ? _self.reminderMinutes : reminderMinutes // ignore: cast_nullable_to_non_nullable
as int?,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,showValidation: null == showValidation ? _self.showValidation : showValidation // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
