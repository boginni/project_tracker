class TokenUsageEntity {
  final int input;
  final int cacheCreation;
  final int cacheRead;
  final int output;

  const TokenUsageEntity({
    this.input = 0,
    this.cacheCreation = 0,
    this.cacheRead = 0,
    this.output = 0,
  });

  static const zero = TokenUsageEntity();

  int get total => input + cacheCreation + cacheRead + output;

  TokenUsageEntity operator +(TokenUsageEntity other) {
    return TokenUsageEntity(
      input: input + other.input,
      cacheCreation: cacheCreation + other.cacheCreation,
      cacheRead: cacheRead + other.cacheRead,
      output: output + other.output,
    );
  }
}
