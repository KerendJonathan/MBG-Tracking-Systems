import 'package:freezed_annotation/freezed_annotation.dart';
import '../core/utils/firestore_date_time_converter.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

enum UserRole {
  @JsonValue('driver')
  driver,
  @JsonValue('admin')
  admin,
}

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String fullName,
    required String email,
    required UserRole role,
    @FirestoreDateTimeConverter() required DateTime createdAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}
