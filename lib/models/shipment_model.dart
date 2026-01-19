import 'package:freezed_annotation/freezed_annotation.dart';
import '../core/utils/firestore_date_time_converter.dart';

part 'shipment_model.freezed.dart';
part 'shipment_model.g.dart';

enum ShipmentStatus {
  @JsonValue('CREATED')
  created,
  @JsonValue('ON_ROUTE')
  onRoute,
  @JsonValue('ARRIVED')
  arrived,
  @JsonValue('DONE')
  done,
}

@freezed
class ShipmentModel with _$ShipmentModel {
  const factory ShipmentModel({
    required String id,
    required String driverId,
    required String vehicleId,
    required String shipmentCode,
    required ShipmentStatus status,
    @FirestoreDateTimeConverter() required DateTime departureTime,
    @FirestoreNullableDateTimeConverter() DateTime? arrivalTime,
  }) = _ShipmentModel;

  factory ShipmentModel.fromJson(Map<String, dynamic> json) =>
      _$ShipmentModelFromJson(json);
}
