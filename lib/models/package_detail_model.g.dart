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
      recipientDestination: json['recipientDestination'] as String,
      portionCount: (json['portionCount'] as num).toInt(),
      scanStatus: json['scanStatus'] as bool? ?? false,
    );

Map<String, dynamic> _$$PackageDetailModelImplToJson(
        _$PackageDetailModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'shipmentId': instance.shipmentId,
      'uniqueQrCode': instance.uniqueQrCode,
      'recipientDestination': instance.recipientDestination,
      'portionCount': instance.portionCount,
      'scanStatus': instance.scanStatus,
    };
