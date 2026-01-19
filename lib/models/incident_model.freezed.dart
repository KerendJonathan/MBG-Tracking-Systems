// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'incident_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

IncidentModel _$IncidentModelFromJson(Map<String, dynamic> json) {
  return _IncidentModel.fromJson(json);
}

/// @nodoc
mixin _$IncidentModel {
  @HiveField(0)
  String get id => throw _privateConstructorUsedError;
  @HiveField(1)
  String get shipmentId => throw _privateConstructorUsedError;
  @HiveField(2)
  String get driverId => throw _privateConstructorUsedError;
  @HiveField(3)
  IncidentCategory get category => throw _privateConstructorUsedError;
  @HiveField(4)
  String get description => throw _privateConstructorUsedError;
  @HiveField(5)
  String? get photoUrl => throw _privateConstructorUsedError;
  @HiveField(6)
  double get lat => throw _privateConstructorUsedError;
  @HiveField(7)
  double get lng => throw _privateConstructorUsedError;
  @HiveField(8)
  @FirestoreDateTimeConverter()
  DateTime get timestamp => throw _privateConstructorUsedError;
  @HiveField(9)
  bool get synced => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $IncidentModelCopyWith<IncidentModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IncidentModelCopyWith<$Res> {
  factory $IncidentModelCopyWith(
          IncidentModel value, $Res Function(IncidentModel) then) =
      _$IncidentModelCopyWithImpl<$Res, IncidentModel>;
  @useResult
  $Res call(
      {@HiveField(0) String id,
      @HiveField(1) String shipmentId,
      @HiveField(2) String driverId,
      @HiveField(3) IncidentCategory category,
      @HiveField(4) String description,
      @HiveField(5) String? photoUrl,
      @HiveField(6) double lat,
      @HiveField(7) double lng,
      @HiveField(8) @FirestoreDateTimeConverter() DateTime timestamp,
      @HiveField(9) bool synced});
}

/// @nodoc
class _$IncidentModelCopyWithImpl<$Res, $Val extends IncidentModel>
    implements $IncidentModelCopyWith<$Res> {
  _$IncidentModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? shipmentId = null,
    Object? driverId = null,
    Object? category = null,
    Object? description = null,
    Object? photoUrl = freezed,
    Object? lat = null,
    Object? lng = null,
    Object? timestamp = null,
    Object? synced = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      shipmentId: null == shipmentId
          ? _value.shipmentId
          : shipmentId // ignore: cast_nullable_to_non_nullable
              as String,
      driverId: null == driverId
          ? _value.driverId
          : driverId // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as IncidentCategory,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      photoUrl: freezed == photoUrl
          ? _value.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      lat: null == lat
          ? _value.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double,
      lng: null == lng
          ? _value.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      synced: null == synced
          ? _value.synced
          : synced // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$IncidentModelImplCopyWith<$Res>
    implements $IncidentModelCopyWith<$Res> {
  factory _$$IncidentModelImplCopyWith(
          _$IncidentModelImpl value, $Res Function(_$IncidentModelImpl) then) =
      __$$IncidentModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@HiveField(0) String id,
      @HiveField(1) String shipmentId,
      @HiveField(2) String driverId,
      @HiveField(3) IncidentCategory category,
      @HiveField(4) String description,
      @HiveField(5) String? photoUrl,
      @HiveField(6) double lat,
      @HiveField(7) double lng,
      @HiveField(8) @FirestoreDateTimeConverter() DateTime timestamp,
      @HiveField(9) bool synced});
}

/// @nodoc
class __$$IncidentModelImplCopyWithImpl<$Res>
    extends _$IncidentModelCopyWithImpl<$Res, _$IncidentModelImpl>
    implements _$$IncidentModelImplCopyWith<$Res> {
  __$$IncidentModelImplCopyWithImpl(
      _$IncidentModelImpl _value, $Res Function(_$IncidentModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? shipmentId = null,
    Object? driverId = null,
    Object? category = null,
    Object? description = null,
    Object? photoUrl = freezed,
    Object? lat = null,
    Object? lng = null,
    Object? timestamp = null,
    Object? synced = null,
  }) {
    return _then(_$IncidentModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      shipmentId: null == shipmentId
          ? _value.shipmentId
          : shipmentId // ignore: cast_nullable_to_non_nullable
              as String,
      driverId: null == driverId
          ? _value.driverId
          : driverId // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as IncidentCategory,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      photoUrl: freezed == photoUrl
          ? _value.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      lat: null == lat
          ? _value.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double,
      lng: null == lng
          ? _value.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      synced: null == synced
          ? _value.synced
          : synced // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$IncidentModelImpl implements _IncidentModel {
  const _$IncidentModelImpl(
      {@HiveField(0) required this.id,
      @HiveField(1) required this.shipmentId,
      @HiveField(2) required this.driverId,
      @HiveField(3) required this.category,
      @HiveField(4) required this.description,
      @HiveField(5) this.photoUrl,
      @HiveField(6) required this.lat,
      @HiveField(7) required this.lng,
      @HiveField(8) @FirestoreDateTimeConverter() required this.timestamp,
      @HiveField(9) this.synced = false});

  factory _$IncidentModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$IncidentModelImplFromJson(json);

  @override
  @HiveField(0)
  final String id;
  @override
  @HiveField(1)
  final String shipmentId;
  @override
  @HiveField(2)
  final String driverId;
  @override
  @HiveField(3)
  final IncidentCategory category;
  @override
  @HiveField(4)
  final String description;
  @override
  @HiveField(5)
  final String? photoUrl;
  @override
  @HiveField(6)
  final double lat;
  @override
  @HiveField(7)
  final double lng;
  @override
  @HiveField(8)
  @FirestoreDateTimeConverter()
  final DateTime timestamp;
  @override
  @JsonKey()
  @HiveField(9)
  final bool synced;

  @override
  String toString() {
    return 'IncidentModel(id: $id, shipmentId: $shipmentId, driverId: $driverId, category: $category, description: $description, photoUrl: $photoUrl, lat: $lat, lng: $lng, timestamp: $timestamp, synced: $synced)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IncidentModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.shipmentId, shipmentId) ||
                other.shipmentId == shipmentId) &&
            (identical(other.driverId, driverId) ||
                other.driverId == driverId) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.photoUrl, photoUrl) ||
                other.photoUrl == photoUrl) &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.synced, synced) || other.synced == synced));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, id, shipmentId, driverId,
      category, description, photoUrl, lat, lng, timestamp, synced);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$IncidentModelImplCopyWith<_$IncidentModelImpl> get copyWith =>
      __$$IncidentModelImplCopyWithImpl<_$IncidentModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IncidentModelImplToJson(
      this,
    );
  }
}

abstract class _IncidentModel implements IncidentModel {
  const factory _IncidentModel(
      {@HiveField(0) required final String id,
      @HiveField(1) required final String shipmentId,
      @HiveField(2) required final String driverId,
      @HiveField(3) required final IncidentCategory category,
      @HiveField(4) required final String description,
      @HiveField(5) final String? photoUrl,
      @HiveField(6) required final double lat,
      @HiveField(7) required final double lng,
      @HiveField(8)
      @FirestoreDateTimeConverter()
      required final DateTime timestamp,
      @HiveField(9) final bool synced}) = _$IncidentModelImpl;

  factory _IncidentModel.fromJson(Map<String, dynamic> json) =
      _$IncidentModelImpl.fromJson;

  @override
  @HiveField(0)
  String get id;
  @override
  @HiveField(1)
  String get shipmentId;
  @override
  @HiveField(2)
  String get driverId;
  @override
  @HiveField(3)
  IncidentCategory get category;
  @override
  @HiveField(4)
  String get description;
  @override
  @HiveField(5)
  String? get photoUrl;
  @override
  @HiveField(6)
  double get lat;
  @override
  @HiveField(7)
  double get lng;
  @override
  @HiveField(8)
  @FirestoreDateTimeConverter()
  DateTime get timestamp;
  @override
  @HiveField(9)
  bool get synced;
  @override
  @JsonKey(ignore: true)
  _$$IncidentModelImplCopyWith<_$IncidentModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
