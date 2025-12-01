// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gps_log_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

GPSLogModel _$GPSLogModelFromJson(Map<String, dynamic> json) {
  return _GPSLogModel.fromJson(json);
}

/// @nodoc
mixin _$GPSLogModel {
  @HiveField(0)
  String get id => throw _privateConstructorUsedError;
  @HiveField(1)
  String get shipmentId => throw _privateConstructorUsedError;
  @HiveField(2)
  double get lat => throw _privateConstructorUsedError;
  @HiveField(3)
  double get lng => throw _privateConstructorUsedError;
  @HiveField(4)
  double get speed => throw _privateConstructorUsedError;
  @HiveField(5)
  double get heading => throw _privateConstructorUsedError;
  @HiveField(6)
  int get batteryLevel => throw _privateConstructorUsedError;
  @HiveField(7)
  DateTime get timestamp => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $GPSLogModelCopyWith<GPSLogModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GPSLogModelCopyWith<$Res> {
  factory $GPSLogModelCopyWith(
          GPSLogModel value, $Res Function(GPSLogModel) then) =
      _$GPSLogModelCopyWithImpl<$Res, GPSLogModel>;
  @useResult
  $Res call(
      {@HiveField(0) String id,
      @HiveField(1) String shipmentId,
      @HiveField(2) double lat,
      @HiveField(3) double lng,
      @HiveField(4) double speed,
      @HiveField(5) double heading,
      @HiveField(6) int batteryLevel,
      @HiveField(7) DateTime timestamp});
}

/// @nodoc
class _$GPSLogModelCopyWithImpl<$Res, $Val extends GPSLogModel>
    implements $GPSLogModelCopyWith<$Res> {
  _$GPSLogModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? shipmentId = null,
    Object? lat = null,
    Object? lng = null,
    Object? speed = null,
    Object? heading = null,
    Object? batteryLevel = null,
    Object? timestamp = null,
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
      lat: null == lat
          ? _value.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double,
      lng: null == lng
          ? _value.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double,
      speed: null == speed
          ? _value.speed
          : speed // ignore: cast_nullable_to_non_nullable
              as double,
      heading: null == heading
          ? _value.heading
          : heading // ignore: cast_nullable_to_non_nullable
              as double,
      batteryLevel: null == batteryLevel
          ? _value.batteryLevel
          : batteryLevel // ignore: cast_nullable_to_non_nullable
              as int,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$GPSLogModelImplCopyWith<$Res>
    implements $GPSLogModelCopyWith<$Res> {
  factory _$$GPSLogModelImplCopyWith(
          _$GPSLogModelImpl value, $Res Function(_$GPSLogModelImpl) then) =
      __$$GPSLogModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@HiveField(0) String id,
      @HiveField(1) String shipmentId,
      @HiveField(2) double lat,
      @HiveField(3) double lng,
      @HiveField(4) double speed,
      @HiveField(5) double heading,
      @HiveField(6) int batteryLevel,
      @HiveField(7) DateTime timestamp});
}

/// @nodoc
class __$$GPSLogModelImplCopyWithImpl<$Res>
    extends _$GPSLogModelCopyWithImpl<$Res, _$GPSLogModelImpl>
    implements _$$GPSLogModelImplCopyWith<$Res> {
  __$$GPSLogModelImplCopyWithImpl(
      _$GPSLogModelImpl _value, $Res Function(_$GPSLogModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? shipmentId = null,
    Object? lat = null,
    Object? lng = null,
    Object? speed = null,
    Object? heading = null,
    Object? batteryLevel = null,
    Object? timestamp = null,
  }) {
    return _then(_$GPSLogModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      shipmentId: null == shipmentId
          ? _value.shipmentId
          : shipmentId // ignore: cast_nullable_to_non_nullable
              as String,
      lat: null == lat
          ? _value.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double,
      lng: null == lng
          ? _value.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double,
      speed: null == speed
          ? _value.speed
          : speed // ignore: cast_nullable_to_non_nullable
              as double,
      heading: null == heading
          ? _value.heading
          : heading // ignore: cast_nullable_to_non_nullable
              as double,
      batteryLevel: null == batteryLevel
          ? _value.batteryLevel
          : batteryLevel // ignore: cast_nullable_to_non_nullable
              as int,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$GPSLogModelImpl implements _GPSLogModel {
  const _$GPSLogModelImpl(
      {@HiveField(0) required this.id,
      @HiveField(1) required this.shipmentId,
      @HiveField(2) required this.lat,
      @HiveField(3) required this.lng,
      @HiveField(4) required this.speed,
      @HiveField(5) required this.heading,
      @HiveField(6) required this.batteryLevel,
      @HiveField(7) required this.timestamp});

  factory _$GPSLogModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$GPSLogModelImplFromJson(json);

  @override
  @HiveField(0)
  final String id;
  @override
  @HiveField(1)
  final String shipmentId;
  @override
  @HiveField(2)
  final double lat;
  @override
  @HiveField(3)
  final double lng;
  @override
  @HiveField(4)
  final double speed;
  @override
  @HiveField(5)
  final double heading;
  @override
  @HiveField(6)
  final int batteryLevel;
  @override
  @HiveField(7)
  final DateTime timestamp;

  @override
  String toString() {
    return 'GPSLogModel(id: $id, shipmentId: $shipmentId, lat: $lat, lng: $lng, speed: $speed, heading: $heading, batteryLevel: $batteryLevel, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GPSLogModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.shipmentId, shipmentId) ||
                other.shipmentId == shipmentId) &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng) &&
            (identical(other.speed, speed) || other.speed == speed) &&
            (identical(other.heading, heading) || other.heading == heading) &&
            (identical(other.batteryLevel, batteryLevel) ||
                other.batteryLevel == batteryLevel) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, id, shipmentId, lat, lng, speed,
      heading, batteryLevel, timestamp);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$GPSLogModelImplCopyWith<_$GPSLogModelImpl> get copyWith =>
      __$$GPSLogModelImplCopyWithImpl<_$GPSLogModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$GPSLogModelImplToJson(
      this,
    );
  }
}

abstract class _GPSLogModel implements GPSLogModel {
  const factory _GPSLogModel(
      {@HiveField(0) required final String id,
      @HiveField(1) required final String shipmentId,
      @HiveField(2) required final double lat,
      @HiveField(3) required final double lng,
      @HiveField(4) required final double speed,
      @HiveField(5) required final double heading,
      @HiveField(6) required final int batteryLevel,
      @HiveField(7) required final DateTime timestamp}) = _$GPSLogModelImpl;

  factory _GPSLogModel.fromJson(Map<String, dynamic> json) =
      _$GPSLogModelImpl.fromJson;

  @override
  @HiveField(0)
  String get id;
  @override
  @HiveField(1)
  String get shipmentId;
  @override
  @HiveField(2)
  double get lat;
  @override
  @HiveField(3)
  double get lng;
  @override
  @HiveField(4)
  double get speed;
  @override
  @HiveField(5)
  double get heading;
  @override
  @HiveField(6)
  int get batteryLevel;
  @override
  @HiveField(7)
  DateTime get timestamp;
  @override
  @JsonKey(ignore: true)
  _$$GPSLogModelImplCopyWith<_$GPSLogModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
