// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shipment_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ShipmentModel _$ShipmentModelFromJson(Map<String, dynamic> json) {
  return _ShipmentModel.fromJson(json);
}

/// @nodoc
mixin _$ShipmentModel {
  String get id => throw _privateConstructorUsedError;
  String get driverId => throw _privateConstructorUsedError;
  String get vehicleId => throw _privateConstructorUsedError;
  String get shipmentCode => throw _privateConstructorUsedError;
  ShipmentStatus get status => throw _privateConstructorUsedError;
  @FirestoreDateTimeConverter()
  DateTime get departureTime => throw _privateConstructorUsedError;
  @FirestoreNullableDateTimeConverter()
  DateTime? get arrivalTime => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ShipmentModelCopyWith<ShipmentModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ShipmentModelCopyWith<$Res> {
  factory $ShipmentModelCopyWith(
          ShipmentModel value, $Res Function(ShipmentModel) then) =
      _$ShipmentModelCopyWithImpl<$Res, ShipmentModel>;
  @useResult
  $Res call(
      {String id,
      String driverId,
      String vehicleId,
      String shipmentCode,
      ShipmentStatus status,
      @FirestoreDateTimeConverter() DateTime departureTime,
      @FirestoreNullableDateTimeConverter() DateTime? arrivalTime});
}

/// @nodoc
class _$ShipmentModelCopyWithImpl<$Res, $Val extends ShipmentModel>
    implements $ShipmentModelCopyWith<$Res> {
  _$ShipmentModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? driverId = null,
    Object? vehicleId = null,
    Object? shipmentCode = null,
    Object? status = null,
    Object? departureTime = null,
    Object? arrivalTime = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      driverId: null == driverId
          ? _value.driverId
          : driverId // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleId: null == vehicleId
          ? _value.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as String,
      shipmentCode: null == shipmentCode
          ? _value.shipmentCode
          : shipmentCode // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as ShipmentStatus,
      departureTime: null == departureTime
          ? _value.departureTime
          : departureTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      arrivalTime: freezed == arrivalTime
          ? _value.arrivalTime
          : arrivalTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ShipmentModelImplCopyWith<$Res>
    implements $ShipmentModelCopyWith<$Res> {
  factory _$$ShipmentModelImplCopyWith(
          _$ShipmentModelImpl value, $Res Function(_$ShipmentModelImpl) then) =
      __$$ShipmentModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String driverId,
      String vehicleId,
      String shipmentCode,
      ShipmentStatus status,
      @FirestoreDateTimeConverter() DateTime departureTime,
      @FirestoreNullableDateTimeConverter() DateTime? arrivalTime});
}

/// @nodoc
class __$$ShipmentModelImplCopyWithImpl<$Res>
    extends _$ShipmentModelCopyWithImpl<$Res, _$ShipmentModelImpl>
    implements _$$ShipmentModelImplCopyWith<$Res> {
  __$$ShipmentModelImplCopyWithImpl(
      _$ShipmentModelImpl _value, $Res Function(_$ShipmentModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? driverId = null,
    Object? vehicleId = null,
    Object? shipmentCode = null,
    Object? status = null,
    Object? departureTime = null,
    Object? arrivalTime = freezed,
  }) {
    return _then(_$ShipmentModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      driverId: null == driverId
          ? _value.driverId
          : driverId // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleId: null == vehicleId
          ? _value.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as String,
      shipmentCode: null == shipmentCode
          ? _value.shipmentCode
          : shipmentCode // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as ShipmentStatus,
      departureTime: null == departureTime
          ? _value.departureTime
          : departureTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      arrivalTime: freezed == arrivalTime
          ? _value.arrivalTime
          : arrivalTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ShipmentModelImpl implements _ShipmentModel {
  const _$ShipmentModelImpl(
      {required this.id,
      required this.driverId,
      required this.vehicleId,
      required this.shipmentCode,
      required this.status,
      @FirestoreDateTimeConverter() required this.departureTime,
      @FirestoreNullableDateTimeConverter() this.arrivalTime});

  factory _$ShipmentModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ShipmentModelImplFromJson(json);

  @override
  final String id;
  @override
  final String driverId;
  @override
  final String vehicleId;
  @override
  final String shipmentCode;
  @override
  final ShipmentStatus status;
  @override
  @FirestoreDateTimeConverter()
  final DateTime departureTime;
  @override
  @FirestoreNullableDateTimeConverter()
  final DateTime? arrivalTime;

  @override
  String toString() {
    return 'ShipmentModel(id: $id, driverId: $driverId, vehicleId: $vehicleId, shipmentCode: $shipmentCode, status: $status, departureTime: $departureTime, arrivalTime: $arrivalTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ShipmentModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.driverId, driverId) ||
                other.driverId == driverId) &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId) &&
            (identical(other.shipmentCode, shipmentCode) ||
                other.shipmentCode == shipmentCode) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.departureTime, departureTime) ||
                other.departureTime == departureTime) &&
            (identical(other.arrivalTime, arrivalTime) ||
                other.arrivalTime == arrivalTime));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, id, driverId, vehicleId,
      shipmentCode, status, departureTime, arrivalTime);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ShipmentModelImplCopyWith<_$ShipmentModelImpl> get copyWith =>
      __$$ShipmentModelImplCopyWithImpl<_$ShipmentModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ShipmentModelImplToJson(
      this,
    );
  }
}

abstract class _ShipmentModel implements ShipmentModel {
  const factory _ShipmentModel(
          {required final String id,
          required final String driverId,
          required final String vehicleId,
          required final String shipmentCode,
          required final ShipmentStatus status,
          @FirestoreDateTimeConverter() required final DateTime departureTime,
          @FirestoreNullableDateTimeConverter() final DateTime? arrivalTime}) =
      _$ShipmentModelImpl;

  factory _ShipmentModel.fromJson(Map<String, dynamic> json) =
      _$ShipmentModelImpl.fromJson;

  @override
  String get id;
  @override
  String get driverId;
  @override
  String get vehicleId;
  @override
  String get shipmentCode;
  @override
  ShipmentStatus get status;
  @override
  @FirestoreDateTimeConverter()
  DateTime get departureTime;
  @override
  @FirestoreNullableDateTimeConverter()
  DateTime? get arrivalTime;
  @override
  @JsonKey(ignore: true)
  _$$ShipmentModelImplCopyWith<_$ShipmentModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
