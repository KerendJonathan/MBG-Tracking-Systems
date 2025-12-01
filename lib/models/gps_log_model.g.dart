// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gps_log_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GPSLogModelAdapter extends TypeAdapter<GPSLogModel> {
  @override
  final int typeId = 0;

  @override
  GPSLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GPSLogModel(
      id: fields[0] as String,
      shipmentId: fields[1] as String,
      lat: fields[2] as double,
      lng: fields[3] as double,
      speed: fields[4] as double,
      heading: fields[5] as double,
      batteryLevel: fields[6] as int,
      timestamp: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, GPSLogModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.shipmentId)
      ..writeByte(2)
      ..write(obj.lat)
      ..writeByte(3)
      ..write(obj.lng)
      ..writeByte(4)
      ..write(obj.speed)
      ..writeByte(5)
      ..write(obj.heading)
      ..writeByte(6)
      ..write(obj.batteryLevel)
      ..writeByte(7)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GPSLogModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$GPSLogModelImpl _$$GPSLogModelImplFromJson(Map<String, dynamic> json) =>
    _$GPSLogModelImpl(
      id: json['id'] as String,
      shipmentId: json['shipmentId'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      speed: (json['speed'] as num).toDouble(),
      heading: (json['heading'] as num).toDouble(),
      batteryLevel: (json['batteryLevel'] as num).toInt(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$$GPSLogModelImplToJson(_$GPSLogModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'shipmentId': instance.shipmentId,
      'lat': instance.lat,
      'lng': instance.lng,
      'speed': instance.speed,
      'heading': instance.heading,
      'batteryLevel': instance.batteryLevel,
      'timestamp': instance.timestamp.toIso8601String(),
    };
