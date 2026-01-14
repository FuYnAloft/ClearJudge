/// 评测结果，包括ac和wa，包括running等运行时状态
enum JudgeStatus {
  accepted,
  wrongAnswer,
  timeLimitExceeded,
  memoryLimitExceeded,
  runtimeError,
  compilationError,
  internalError,
  pending,
  running,
  canceled,
  unknown;

  bool get isNotFinished => switch (this) {
    .pending || .running => true,
    _ => false,
  };

  bool get isFinished => !isNotFinished;

  bool get needsDetails => switch (this) {
    .wrongAnswer ||
    .runtimeError ||
    .compilationError ||
    .internalError ||
    .unknown => true,
    _ => false,
  };
}
