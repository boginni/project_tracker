class PrincipleSuggestionEntity {
  final String title;
  final String statement;
  final String explanation;
  final String implementation;
  final String exceptions;
  final String summary;

  const PrincipleSuggestionEntity({
    required this.title,
    required this.statement,
    required this.explanation,
    required this.implementation,
    required this.exceptions,
    required this.summary,
  });

  @override
  bool operator ==(Object other) =>
      other is PrincipleSuggestionEntity &&
      other.title == title &&
      other.statement == statement &&
      other.explanation == explanation &&
      other.implementation == implementation &&
      other.exceptions == exceptions &&
      other.summary == summary;

  @override
  int get hashCode => Object.hash(
    title,
    statement,
    explanation,
    implementation,
    exceptions,
    summary,
  );
}
