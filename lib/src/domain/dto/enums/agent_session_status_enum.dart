enum AgentSessionStatusEnum {
  working,
  waiting,
  ended,
  neverStarted,
  untracked;

  bool get isStopped =>
      this == ended || this == neverStarted || this == untracked;
}
