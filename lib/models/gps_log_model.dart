import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'gps_log_model.freezed.dart';
part 'gps_log_model.g.dart';

@freezed
@HiveType(typeId: 0)
class GPSLogModel with _$GPSLogModel {
  const factory GPSLogModel({
    @HiveField(0) required String id,
    @HiveField(1) required String shipmentId,
    @HiveField(2) required double lat,
    @HiveField(3) required double lng,
    @HiveField(4) required double speed,
    @HiveField(5) required double heading,
    @HiveField(6) required int batteryLevel,
    @HiveField(7) required DateTime timestamp,
  }) = _GPSLogModel;

  factory GPSLogModel.fromJson(Map<String, dynamic> json) =>
      _$GPSLogModelFromJson(json);
}
