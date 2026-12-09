// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notices_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticesState {

 LoadStatus get status; NoticeFailure? get loadFailure; bool get isRefreshing;/// What the server last confirmed.
 List<Notice> get confirmed;/// Optimistic changes still in flight, by notice id.
 Map<String, PendingChange> get pending; bool get isMarkingAll; ReadFilter get filter; NoticeCategory? get category; String? get expandedId;/// The latest one-time event for the screen (snackbars).
 NoticeEvent? get event;
/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesStateCopyWith<NoticesState> get copyWith => _$NoticesStateCopyWithImpl<NoticesState>(this as NoticesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.isRefreshing, _this.isRefreshing) || other.isRefreshing == _this.isRefreshing)&&const DeepCollectionEquality().equals(other.confirmed, _this.confirmed)&&const DeepCollectionEquality().equals(other.pending, _this.pending)&&(identical(other.isMarkingAll, _this.isMarkingAll) || other.isMarkingAll == _this.isMarkingAll)&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.expandedId, _this.expandedId) || other.expandedId == _this.expandedId)&&(identical(other.event, _this.event) || other.event == _this.event));
}


@override
int get hashCode {
  final _this = this as NoticesState;
  return Object.hash(runtimeType,_this.status,_this.loadFailure,_this.isRefreshing,const DeepCollectionEquality().hash(_this.confirmed),const DeepCollectionEquality().hash(_this.pending),_this.isMarkingAll,_this.filter,_this.category,_this.expandedId,_this.event);
}

@override
String toString() {
  final _this = this as NoticesState;
  return 'NoticesState(status: ${_this.status}, loadFailure: ${_this.loadFailure}, isRefreshing: ${_this.isRefreshing}, confirmed: ${_this.confirmed}, pending: ${_this.pending}, isMarkingAll: ${_this.isMarkingAll}, filter: ${_this.filter}, category: ${_this.category}, expandedId: ${_this.expandedId}, event: ${_this.event})';
}


}

/// @nodoc
abstract mixin class $NoticesStateCopyWith<$Res>  {
  factory $NoticesStateCopyWith(NoticesState value, $Res Function(NoticesState) _then) = _$NoticesStateCopyWithImpl;
@useResult
$Res call({
 LoadStatus status, NoticeFailure? loadFailure, bool isRefreshing, List<Notice> confirmed, Map<String, PendingChange> pending, bool isMarkingAll, ReadFilter filter, NoticeCategory? category, String? expandedId, NoticeEvent? event
});




}
/// @nodoc
class _$NoticesStateCopyWithImpl<$Res>
    implements $NoticesStateCopyWith<$Res> {
  _$NoticesStateCopyWithImpl(this._self, this._then);

  final NoticesState _self;
  final $Res Function(NoticesState) _then;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? loadFailure = freezed,Object? isRefreshing = null,Object? confirmed = null,Object? pending = null,Object? isMarkingAll = null,Object? filter = null,Object? category = freezed,Object? expandedId = freezed,Object? event = freezed,}) {
  return _then(NoticesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LoadStatus,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as NoticeFailure?,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,confirmed: null == confirmed ? _self.confirmed : confirmed // ignore: cast_nullable_to_non_nullable
as List<Notice>,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as Map<String, PendingChange>,isMarkingAll: null == isMarkingAll ? _self.isMarkingAll : isMarkingAll // ignore: cast_nullable_to_non_nullable
as bool,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ReadFilter,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NoticeCategory?,expandedId: freezed == expandedId ? _self.expandedId : expandedId // ignore: cast_nullable_to_non_nullable
as String?,event: freezed == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as NoticeEvent?,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticesState].
extension NoticesStatePatterns on NoticesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesState value)  $default,){
final _that = this;
switch (_that) {
case _NoticesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LoadStatus status,  NoticeFailure? loadFailure,  bool isRefreshing,  List<Notice> confirmed,  Map<String, PendingChange> pending,  bool isMarkingAll,  ReadFilter filter,  NoticeCategory? category,  String? expandedId,  NoticeEvent? event)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
return $default(_that.status,_that.loadFailure,_that.isRefreshing,_that.confirmed,_that.pending,_that.isMarkingAll,_that.filter,_that.category,_that.expandedId,_that.event);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LoadStatus status,  NoticeFailure? loadFailure,  bool isRefreshing,  List<Notice> confirmed,  Map<String, PendingChange> pending,  bool isMarkingAll,  ReadFilter filter,  NoticeCategory? category,  String? expandedId,  NoticeEvent? event)  $default,) {final _that = this;
switch (_that) {
case _NoticesState():
return $default(_that.status,_that.loadFailure,_that.isRefreshing,_that.confirmed,_that.pending,_that.isMarkingAll,_that.filter,_that.category,_that.expandedId,_that.event);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LoadStatus status,  NoticeFailure? loadFailure,  bool isRefreshing,  List<Notice> confirmed,  Map<String, PendingChange> pending,  bool isMarkingAll,  ReadFilter filter,  NoticeCategory? category,  String? expandedId,  NoticeEvent? event)?  $default,) {final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
return $default(_that.status,_that.loadFailure,_that.isRefreshing,_that.confirmed,_that.pending,_that.isMarkingAll,_that.filter,_that.category,_that.expandedId,_that.event);case _:
  return null;

}
}

}

/// @nodoc


class _NoticesState extends NoticesState {
  const _NoticesState({this.status = LoadStatus.loading, this.loadFailure, this.isRefreshing = false,  List<Notice> confirmed = const <Notice>[],  Map<String, PendingChange> pending = const <String, PendingChange>{}, this.isMarkingAll = false, this.filter = ReadFilter.all, this.category, this.expandedId, this.event}): _confirmed = confirmed,_pending = pending,super._();
  

@override@JsonKey() final  LoadStatus status;
@override final  NoticeFailure? loadFailure;
@override@JsonKey() final  bool isRefreshing;
/// What the server last confirmed.
 final  List<Notice> _confirmed;
/// What the server last confirmed.
@override@JsonKey() List<Notice> get confirmed {
  if (_confirmed is EqualUnmodifiableListView) return _confirmed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_confirmed);
}

/// Optimistic changes still in flight, by notice id.
 final  Map<String, PendingChange> _pending;
/// Optimistic changes still in flight, by notice id.
@override@JsonKey() Map<String, PendingChange> get pending {
  if (_pending is EqualUnmodifiableMapView) return _pending;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_pending);
}

@override@JsonKey() final  bool isMarkingAll;
@override@JsonKey() final  ReadFilter filter;
@override final  NoticeCategory? category;
@override final  String? expandedId;
/// The latest one-time event for the screen (snackbars).
@override final  NoticeEvent? event;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesStateCopyWith<_NoticesState> get copyWith => __$NoticesStateCopyWithImpl<_NoticesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesState&&(identical(other.status, status) || other.status == status)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&const DeepCollectionEquality().equals(other.confirmed, _confirmed)&&const DeepCollectionEquality().equals(other.pending, _pending)&&(identical(other.isMarkingAll, isMarkingAll) || other.isMarkingAll == isMarkingAll)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.category, category) || other.category == category)&&(identical(other.expandedId, expandedId) || other.expandedId == expandedId)&&(identical(other.event, event) || other.event == event));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,loadFailure,isRefreshing,const DeepCollectionEquality().hash(_confirmed),const DeepCollectionEquality().hash(_pending),isMarkingAll,filter,category,expandedId,event);
}

@override
String toString() {
    return 'NoticesState(status: $status, loadFailure: $loadFailure, isRefreshing: $isRefreshing, confirmed: $confirmed, pending: $pending, isMarkingAll: $isMarkingAll, filter: $filter, category: $category, expandedId: $expandedId, event: $event)';
}


}

/// @nodoc
abstract mixin class _$NoticesStateCopyWith<$Res> implements $NoticesStateCopyWith<$Res> {
  factory _$NoticesStateCopyWith(_NoticesState value, $Res Function(_NoticesState) _then) = __$NoticesStateCopyWithImpl;
@override @useResult
$Res call({
 LoadStatus status, NoticeFailure? loadFailure, bool isRefreshing, List<Notice> confirmed, Map<String, PendingChange> pending, bool isMarkingAll, ReadFilter filter, NoticeCategory? category, String? expandedId, NoticeEvent? event
});




}
/// @nodoc
class __$NoticesStateCopyWithImpl<$Res>
    implements _$NoticesStateCopyWith<$Res> {
  __$NoticesStateCopyWithImpl(this._self, this._then);

  final _NoticesState _self;
  final $Res Function(_NoticesState) _then;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? loadFailure = freezed,Object? isRefreshing = null,Object? confirmed = null,Object? pending = null,Object? isMarkingAll = null,Object? filter = null,Object? category = freezed,Object? expandedId = freezed,Object? event = freezed,}) {
  return _then(_NoticesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LoadStatus,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as NoticeFailure?,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,confirmed: null == confirmed ? _self._confirmed : confirmed // ignore: cast_nullable_to_non_nullable
as List<Notice>,pending: null == pending ? _self._pending : pending // ignore: cast_nullable_to_non_nullable
as Map<String, PendingChange>,isMarkingAll: null == isMarkingAll ? _self.isMarkingAll : isMarkingAll // ignore: cast_nullable_to_non_nullable
as bool,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ReadFilter,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NoticeCategory?,expandedId: freezed == expandedId ? _self.expandedId : expandedId // ignore: cast_nullable_to_non_nullable
as String?,event: freezed == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as NoticeEvent?,
  ));
}


}

// dart format on
