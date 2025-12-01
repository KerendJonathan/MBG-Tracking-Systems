// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shipment_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ShipmentModelImpl _$$ShipmentModelImplFromJson(Map<String, dynamic> json) =>
    _$ShipmentModelImpl(
      id: json['id'] as String,
      driverId: json['driverId'] as String,
      vehicleId: json['vehicleId'] as String,
      shipmentCode: json['shipmentCode'] as String,
      status: $enumDecode(_$ShipmentStatusEnumMap, json['status']),
      departureTime: DateTime.parse(json['departureTime'] as String),
      arrivalTime: json['arrivalTime'] == null
          ? null
          : DateTime.parse(json['arrivalTime'] as String),
    );

Map<String, dynamic> _$$ShipmentModelImplToJson(_$ShipmentModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'driverId': instance.driverId,
      'vehicleId': instance.vehicleId,
      'shipmentCode': instance.shipmentCode,
      'status': _$ShipmentStatusEnumMap[instance.status]!,
      'departureTime': instance.departureTime.toIso8601String(),
      'arrivalTime': instance.arrivalTime?.toIso8601String(),
    };

const _$ShipmentStatusEnumMap = {
  ShipmentStatus.created: 'CREATED',
  ShipmentStatus.onRoute: 'ON_ROUTE',
  ShipmentStatus.arrived: 'ARRIVED',
  ShipmentStatus.done: 'DONE',
};
