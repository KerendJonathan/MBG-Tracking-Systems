import 'package:freezed_annotation/freezed_annotation.dart';
import '../core/utils/firestore_date_time_converter.dart';

part 'package_detail_model.freezed.dart';
part 'package_detail_model.g.dart';

@freezed
class PackageDetailModel with _$PackageDetailModel {
  const factory PackageDetailModel({
    required String id,
    required String shipmentId,
    required String uniqueQrCode,
    required String recipientName,
    required String recipientDestination,
    required int portionCount,
    @FirestoreDateTimeConverter() required DateTime deliveryDate,
    @FirestoreNullableDateTimeConverter() DateTime? receivedAt,
    @FirestoreNullableDateTimeConverter() DateTime? scannedAt,
    String? scannedByDriverId,
    @Default(false) bool scanStatus,
  }) = _PackageDetailModel;

  factory PackageDetailModel.fromJson(Map<String, dynamic> json) =>
      _$PackageDetailModelFromJson(json);
}
