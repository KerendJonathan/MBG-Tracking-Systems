// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_detail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PackageDetailModelImpl _$$PackageDetailModelImplFromJson(
        Map<String, dynamic> json) =>
    _$PackageDetailModelImpl(
      id: json['id'] as String,
      shipmentId: json['shipmentId'] as String,
      uniqueQrCode: json['uniqueQrCode'] as String,
      recipientName: json['recipientName'] as String,
      recipientDestination: json['recipientDestination'] as String,
      portionCount: (json['portionCount'] as num).toInt(),
      deliveryDate:
          const FirestoreDateTimeConverter().fromJson(json['deliveryDate']),
      receivedAt: const FirestoreNullableDateTimeConverter()
          .fromJson(json['receivedAt']),
      scannedAt: const FirestoreNullableDateTimeConverter()
          .fromJson(json['scannedAt']),
      scannedByDriverId: json['scannedByDriverId'] as String?,
      scanStatus: json['scanStatus'] as bool? ?? false,
    );

Map<String, dynamic> _$$PackageDetailModelImplToJson(
        _$PackageDetailModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'shipmentId': instance.shipmentId,
      'uniqueQrCode': instance.uniqueQrCode,
      'recipientName': instance.recipientName,
      'recipientDestination': instance.recipientDestination,
      'portionCount': instance.portionCount,
      'deliveryDate':
          const FirestoreDateTimeConverter().toJson(instance.deliveryDate),
      'receivedAt': const FirestoreNullableDateTimeConverter()
          .toJson(instance.receivedAt),
      'scannedAt':
          const FirestoreNullableDateTimeConverter().toJson(instance.scannedAt),
      'scannedByDriverId': instance.scannedByDriverId,
      'scanStatus': instance.scanStatus,
    };
