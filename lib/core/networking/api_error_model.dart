import 'package:json_annotation/json_annotation.dart';

part 'api_error_model.g.dart';

/// Standard error body shape for optional future API responses.
@JsonSerializable()
class ApiErrorModel {
  const ApiErrorModel({this.message, this.statusCode});

  final String? message;
  final int? statusCode;

  factory ApiErrorModel.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorModelFromJson(json);

  Map<String, dynamic> toJson() => _$ApiErrorModelToJson(this);
}
