import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

/// Portfolio education entry synchronized with the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    this.id,
    required this.institution,
    required this.degree,
    this.description = '',
    required this.startedAt,
    this.endedAt,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String institution;
  final String degree;

  @JsonKey(defaultValue: '')
  final String description;

  final String startedAt;
  final String? endedAt;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
