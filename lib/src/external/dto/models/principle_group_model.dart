import '../../../domain/dto/entities/principle_group_entity.dart';

class PrincipleGroupModel extends PrincipleGroupEntity {
  const PrincipleGroupModel({
    required super.id,
    required super.title,
    super.description,
  });

  factory PrincipleGroupModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';

    return PrincipleGroupModel(
      id: id,
      title: json['title'] as String? ?? id,
      description: json['description'] as String? ?? '',
    );
  }

  static Map<String, dynamic> toJson(PrincipleGroupEntity group) {
    return {
      'id': group.id,
      'title': group.title,
      'description': group.description,
    };
  }
}
