enum PrincipleImportanceEnum {
  niceToHave,
  helpful,
  important,
  veryImportant,
  essential;

  static PrincipleImportanceEnum of(int percent) => switch (percent) {
    <= 20 => niceToHave,
    <= 40 => helpful,
    <= 60 => important,
    <= 80 => veryImportant,
    _ => essential,
  };
}
