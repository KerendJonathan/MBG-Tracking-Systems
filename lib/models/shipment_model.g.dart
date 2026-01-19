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
      departureTime:
          const FirestoreDateTimeConverter().fromJson(json['departureTime']),
      arrivalTime: const FirestoreNullableDateTimeConverter()
          .fromJson(json['arrivalTime']),
    );

Map<String, dynamic> _$$ShipmentModelImplToJson(_$ShipmentModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'driverId': instance.driverId,
      'vehicleId': instance.vehicleId,
      'shipmentCode': instance.shipmentCode,
      'status': _$ShipmentStatusEnumMap[instance.status]!,
      'departureTime':
          const FirestoreDateTimeConverter().toJson(instance.departureTime),
      'arrivalTime': const FirestoreNullableDateTimeConverter()
          .toJson(instance.arrivalTime),
    };

const _$ShipmentStatusEnumMap = {
  ShipmentStatus.created: 'CREATED',
  ShipmentStatus.onRoute: 'ON_ROUTE',
  ShipmentStatus.arrived: 'ARRIVED',
  ShipmentStatus.done: 'DONE',
};
