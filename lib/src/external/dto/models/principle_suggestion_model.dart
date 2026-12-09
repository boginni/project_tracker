import '../../../domain/dto/entities/principle_suggestion_entity.dart';

class PrincipleSuggestionModel extends PrincipleSuggestionEntity {
  const PrincipleSuggestionModel({
    required super.title,
    required super.statement,
    required super.explanation,
    required super.implementation,
    required super.exceptions,
    required super.summary,
  });

  factory PrincipleSuggestionModel.fromJson(Map<String, dynamic> json) {
    String text(String key) => switch (json[key]) {
      final String value => value,
      _ => '',
    };

    return PrincipleSuggestionModel(
      title: text('title'),
      statement: text('statement'),
      explanation: text('explanation'),
      implementation: text('implementation'),
      exceptions: text('exceptions'),
      summary: text('summary'),
    );
  }
}
