import 'package:freezed_annotation/freezed_annotation.dart';
import '../core/utils/firestore_date_time_converter.dart';
import 'package:hive/hive.dart';

part 'incident_model.freezed.dart';
part 'incident_model.g.dart';

enum IncidentCategory {
  @JsonValue('breakdown')
  breakdown,
  @JsonValue('traffic')
  traffic,
  @JsonValue('security')
  security,
}

@freezed
@HiveType(typeId: 1)
class IncidentModel with _$IncidentModel {
  const factory IncidentModel({
    @HiveField(0) required String id,
    @HiveField(1) required String shipmentId,
    @HiveField(2) required String driverId,
    @HiveField(3) required IncidentCategory category,
    @HiveField(4) required String description,
    @HiveField(5) String? photoUrl,
    @HiveField(6) required double lat,
    @HiveField(7) required double lng,
    @HiveField(8) @FirestoreDateTimeConverter() required DateTime timestamp,
    @HiveField(9) @Default(false) bool synced,
  }) = _IncidentModel;

  factory IncidentModel.fromJson(Map<String, dynamic> json) =>
      _$IncidentModelFromJson(json);
}
