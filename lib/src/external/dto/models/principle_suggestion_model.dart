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
    String text(String field) => switch (json[field]) {
      final String fieldText => fieldText,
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
