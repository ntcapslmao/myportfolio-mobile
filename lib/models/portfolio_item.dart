import 'package:json_annotation/json_annotation.dart';

part 'portfolio_item.g.dart';

/// Media item belonging to a CreativeProject in the DRF backend.
@JsonSerializable(fieldRename: FieldRename.snake)
class PortfolioItem {
  const PortfolioItem({
    this.id,
    this.project,
    required this.title,
    this.imageUrl,
    this.videoEmbedUrl,
  });

  factory PortfolioItem.fromJson(Map<String, dynamic> json) =>
      _$PortfolioItemFromJson(json);

  @JsonKey(includeToJson: false)
  final int? id;

  @JsonKey(includeToJson: false)
  final String? project;

  final String title;
  final String? imageUrl;
  final String? videoEmbedUrl;

  Map<String, dynamic> toJson() => _$PortfolioItemToJson(this);
}
