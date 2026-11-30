import 'package:json_annotation/json_annotation.dart';
import 'package:myportfolio_mobile/models/portfolio_item.dart';

part 'creative_project.g.dart';

/// Creative project entry synchronized with the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class CreativeProject {
  const CreativeProject({
    this.id,
    required this.title,
    required this.description,
    required this.startedAt,
    this.endedAt,
    this.dateAdded,
    this.items = const <PortfolioItem>[],
  });

  factory CreativeProject.fromJson(Map<String, dynamic> json) =>
      _$CreativeProjectFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;
  final String startedAt;
  final String? endedAt;

  @JsonKey(includeToJson: false)
  final DateTime? dateAdded;

  @JsonKey(includeToJson: false, defaultValue: <PortfolioItem>[])
  final List<PortfolioItem> items;

  Map<String, dynamic> toJson() => _$CreativeProjectToJson(this);
}
