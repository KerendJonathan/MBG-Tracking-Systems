// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'incident_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class IncidentModelAdapter extends TypeAdapter<IncidentModel> {
  @override
  final int typeId = 1;

  @override
  IncidentModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return IncidentModel(
      id: fields[0] as String,
      shipmentId: fields[1] as String,
      driverId: fields[2] as String,
      category: fields[3] as IncidentCategory,
      description: fields[4] as String,
      photoUrl: fields[5] as String?,
      lat: fields[6] as double,
      lng: fields[7] as double,
      timestamp: fields[8] as DateTime,
      synced: fields[9] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, IncidentModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.shipmentId)
      ..writeByte(2)
      ..write(obj.driverId)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.photoUrl)
      ..writeByte(6)
      ..write(obj.lat)
      ..writeByte(7)
      ..write(obj.lng)
      ..writeByte(8)
      ..write(obj.timestamp)
      ..writeByte(9)
      ..write(obj.synced);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IncidentModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$IncidentModelImpl _$$IncidentModelImplFromJson(Map<String, dynamic> json) =>
    _$IncidentModelImpl(
      id: json['id'] as String,
      shipmentId: json['shipmentId'] as String,
      driverId: json['driverId'] as String,
      category: $enumDecode(_$IncidentCategoryEnumMap, json['category']),
      description: json['description'] as String,
      photoUrl: json['photoUrl'] as String?,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      timestamp: const FirestoreDateTimeConverter().fromJson(json['timestamp']),
      synced: json['synced'] as bool? ?? false,
    );

Map<String, dynamic> _$$IncidentModelImplToJson(_$IncidentModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'shipmentId': instance.shipmentId,
      'driverId': instance.driverId,
      'category': _$IncidentCategoryEnumMap[instance.category]!,
      'description': instance.description,
      'photoUrl': instance.photoUrl,
      'lat': instance.lat,
      'lng': instance.lng,
      'timestamp':
          const FirestoreDateTimeConverter().toJson(instance.timestamp),
      'synced': instance.synced,
    };

const _$IncidentCategoryEnumMap = {
  IncidentCategory.breakdown: 'breakdown',
  IncidentCategory.traffic: 'traffic',
  IncidentCategory.security: 'security',
};
