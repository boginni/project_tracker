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

  TokenUsageEntity operator +(TokenUsageEntity otherUsage) {
    return TokenUsageEntity(
      input: input + otherUsage.input,
      cacheCreation: cacheCreation + otherUsage.cacheCreation,
      cacheRead: cacheRead + otherUsage.cacheRead,
      output: output + otherUsage.output,
    );
  }
}
