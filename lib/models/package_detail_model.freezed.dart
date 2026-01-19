// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'package_detail_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

PackageDetailModel _$PackageDetailModelFromJson(Map<String, dynamic> json) {
  return _PackageDetailModel.fromJson(json);
}

/// @nodoc
mixin _$PackageDetailModel {
  String get id => throw _privateConstructorUsedError;
  String get shipmentId => throw _privateConstructorUsedError;
  String get uniqueQrCode => throw _privateConstructorUsedError;
  String get recipientName => throw _privateConstructorUsedError;
  String get recipientDestination => throw _privateConstructorUsedError;
  int get portionCount => throw _privateConstructorUsedError;
  @FirestoreDateTimeConverter()
  DateTime get deliveryDate => throw _privateConstructorUsedError;
  @FirestoreNullableDateTimeConverter()
  DateTime? get receivedAt => throw _privateConstructorUsedError;
  @FirestoreNullableDateTimeConverter()
  DateTime? get scannedAt => throw _privateConstructorUsedError;
  String? get scannedByDriverId => throw _privateConstructorUsedError;
  bool get scanStatus => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $PackageDetailModelCopyWith<PackageDetailModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PackageDetailModelCopyWith<$Res> {
  factory $PackageDetailModelCopyWith(
          PackageDetailModel value, $Res Function(PackageDetailModel) then) =
      _$PackageDetailModelCopyWithImpl<$Res, PackageDetailModel>;
  @useResult
  $Res call(
      {String id,
      String shipmentId,
      String uniqueQrCode,
      String recipientName,
      String recipientDestination,
      int portionCount,
      @FirestoreDateTimeConverter() DateTime deliveryDate,
      @FirestoreNullableDateTimeConverter() DateTime? receivedAt,
      @FirestoreNullableDateTimeConverter() DateTime? scannedAt,
      String? scannedByDriverId,
      bool scanStatus});
}

/// @nodoc
class _$PackageDetailModelCopyWithImpl<$Res, $Val extends PackageDetailModel>
    implements $PackageDetailModelCopyWith<$Res> {
  _$PackageDetailModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? shipmentId = null,
    Object? uniqueQrCode = null,
    Object? recipientName = null,
    Object? recipientDestination = null,
    Object? portionCount = null,
    Object? deliveryDate = null,
    Object? receivedAt = freezed,
    Object? scannedAt = freezed,
    Object? scannedByDriverId = freezed,
    Object? scanStatus = null,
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
      uniqueQrCode: null == uniqueQrCode
          ? _value.uniqueQrCode
          : uniqueQrCode // ignore: cast_nullable_to_non_nullable
              as String,
      recipientName: null == recipientName
          ? _value.recipientName
          : recipientName // ignore: cast_nullable_to_non_nullable
              as String,
      recipientDestination: null == recipientDestination
          ? _value.recipientDestination
          : recipientDestination // ignore: cast_nullable_to_non_nullable
              as String,
      portionCount: null == portionCount
          ? _value.portionCount
          : portionCount // ignore: cast_nullable_to_non_nullable
              as int,
      deliveryDate: null == deliveryDate
          ? _value.deliveryDate
          : deliveryDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      receivedAt: freezed == receivedAt
          ? _value.receivedAt
          : receivedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      scannedAt: freezed == scannedAt
          ? _value.scannedAt
          : scannedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      scannedByDriverId: freezed == scannedByDriverId
          ? _value.scannedByDriverId
          : scannedByDriverId // ignore: cast_nullable_to_non_nullable
              as String?,
      scanStatus: null == scanStatus
          ? _value.scanStatus
          : scanStatus // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PackageDetailModelImplCopyWith<$Res>
    implements $PackageDetailModelCopyWith<$Res> {
  factory _$$PackageDetailModelImplCopyWith(_$PackageDetailModelImpl value,
          $Res Function(_$PackageDetailModelImpl) then) =
      __$$PackageDetailModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String shipmentId,
      String uniqueQrCode,
      String recipientName,
      String recipientDestination,
      int portionCount,
      @FirestoreDateTimeConverter() DateTime deliveryDate,
      @FirestoreNullableDateTimeConverter() DateTime? receivedAt,
      @FirestoreNullableDateTimeConverter() DateTime? scannedAt,
      String? scannedByDriverId,
      bool scanStatus});
}

/// @nodoc
class __$$PackageDetailModelImplCopyWithImpl<$Res>
    extends _$PackageDetailModelCopyWithImpl<$Res, _$PackageDetailModelImpl>
    implements _$$PackageDetailModelImplCopyWith<$Res> {
  __$$PackageDetailModelImplCopyWithImpl(_$PackageDetailModelImpl _value,
      $Res Function(_$PackageDetailModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? shipmentId = null,
    Object? uniqueQrCode = null,
    Object? recipientName = null,
    Object? recipientDestination = null,
    Object? portionCount = null,
    Object? deliveryDate = null,
    Object? receivedAt = freezed,
    Object? scannedAt = freezed,
    Object? scannedByDriverId = freezed,
    Object? scanStatus = null,
  }) {
    return _then(_$PackageDetailModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      shipmentId: null == shipmentId
          ? _value.shipmentId
          : shipmentId // ignore: cast_nullable_to_non_nullable
              as String,
      uniqueQrCode: null == uniqueQrCode
          ? _value.uniqueQrCode
          : uniqueQrCode // ignore: cast_nullable_to_non_nullable
              as String,
      recipientName: null == recipientName
          ? _value.recipientName
          : recipientName // ignore: cast_nullable_to_non_nullable
              as String,
      recipientDestination: null == recipientDestination
          ? _value.recipientDestination
          : recipientDestination // ignore: cast_nullable_to_non_nullable
              as String,
      portionCount: null == portionCount
          ? _value.portionCount
          : portionCount // ignore: cast_nullable_to_non_nullable
              as int,
      deliveryDate: null == deliveryDate
          ? _value.deliveryDate
          : deliveryDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      receivedAt: freezed == receivedAt
          ? _value.receivedAt
          : receivedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      scannedAt: freezed == scannedAt
          ? _value.scannedAt
          : scannedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      scannedByDriverId: freezed == scannedByDriverId
          ? _value.scannedByDriverId
          : scannedByDriverId // ignore: cast_nullable_to_non_nullable
              as String?,
      scanStatus: null == scanStatus
          ? _value.scanStatus
          : scanStatus // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PackageDetailModelImpl implements _PackageDetailModel {
  const _$PackageDetailModelImpl(
      {required this.id,
      required this.shipmentId,
      required this.uniqueQrCode,
      required this.recipientName,
      required this.recipientDestination,
      required this.portionCount,
      @FirestoreDateTimeConverter() required this.deliveryDate,
      @FirestoreNullableDateTimeConverter() this.receivedAt,
      @FirestoreNullableDateTimeConverter() this.scannedAt,
      this.scannedByDriverId,
      this.scanStatus = false});

  factory _$PackageDetailModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$PackageDetailModelImplFromJson(json);

  @override
  final String id;
  @override
  final String shipmentId;
  @override
  final String uniqueQrCode;
  @override
  final String recipientName;
  @override
  final String recipientDestination;
  @override
  final int portionCount;
  @override
  @FirestoreDateTimeConverter()
  final DateTime deliveryDate;
  @override
  @FirestoreNullableDateTimeConverter()
  final DateTime? receivedAt;
  @override
  @FirestoreNullableDateTimeConverter()
  final DateTime? scannedAt;
  @override
  final String? scannedByDriverId;
  @override
  @JsonKey()
  final bool scanStatus;

  @override
  String toString() {
    return 'PackageDetailModel(id: $id, shipmentId: $shipmentId, uniqueQrCode: $uniqueQrCode, recipientName: $recipientName, recipientDestination: $recipientDestination, portionCount: $portionCount, deliveryDate: $deliveryDate, receivedAt: $receivedAt, scannedAt: $scannedAt, scannedByDriverId: $scannedByDriverId, scanStatus: $scanStatus)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PackageDetailModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.shipmentId, shipmentId) ||
                other.shipmentId == shipmentId) &&
            (identical(other.uniqueQrCode, uniqueQrCode) ||
                other.uniqueQrCode == uniqueQrCode) &&
            (identical(other.recipientName, recipientName) ||
                other.recipientName == recipientName) &&
            (identical(other.recipientDestination, recipientDestination) ||
                other.recipientDestination == recipientDestination) &&
            (identical(other.portionCount, portionCount) ||
                other.portionCount == portionCount) &&
            (identical(other.deliveryDate, deliveryDate) ||
                other.deliveryDate == deliveryDate) &&
            (identical(other.receivedAt, receivedAt) ||
                other.receivedAt == receivedAt) &&
            (identical(other.scannedAt, scannedAt) ||
                other.scannedAt == scannedAt) &&
            (identical(other.scannedByDriverId, scannedByDriverId) ||
                other.scannedByDriverId == scannedByDriverId) &&
            (identical(other.scanStatus, scanStatus) ||
                other.scanStatus == scanStatus));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      shipmentId,
      uniqueQrCode,
      recipientName,
      recipientDestination,
      portionCount,
      deliveryDate,
      receivedAt,
      scannedAt,
      scannedByDriverId,
      scanStatus);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$PackageDetailModelImplCopyWith<_$PackageDetailModelImpl> get copyWith =>
      __$$PackageDetailModelImplCopyWithImpl<_$PackageDetailModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PackageDetailModelImplToJson(
      this,
    );
  }
}

abstract class _PackageDetailModel implements PackageDetailModel {
  const factory _PackageDetailModel(
      {required final String id,
      required final String shipmentId,
      required final String uniqueQrCode,
      required final String recipientName,
      required final String recipientDestination,
      required final int portionCount,
      @FirestoreDateTimeConverter() required final DateTime deliveryDate,
      @FirestoreNullableDateTimeConverter() final DateTime? receivedAt,
      @FirestoreNullableDateTimeConverter() final DateTime? scannedAt,
      final String? scannedByDriverId,
      final bool scanStatus}) = _$PackageDetailModelImpl;

  factory _PackageDetailModel.fromJson(Map<String, dynamic> json) =
      _$PackageDetailModelImpl.fromJson;

  @override
  String get id;
  @override
  String get shipmentId;
  @override
  String get uniqueQrCode;
  @override
  String get recipientName;
  @override
  String get recipientDestination;
  @override
  int get portionCount;
  @override
  @FirestoreDateTimeConverter()
  DateTime get deliveryDate;
  @override
  @FirestoreNullableDateTimeConverter()
  DateTime? get receivedAt;
  @override
  @FirestoreNullableDateTimeConverter()
  DateTime? get scannedAt;
  @override
  String? get scannedByDriverId;
  @override
  bool get scanStatus;
  @override
  @JsonKey(ignore: true)
  _$$PackageDetailModelImplCopyWith<_$PackageDetailModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
