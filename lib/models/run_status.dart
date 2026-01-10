/// 运行状态枚举，不包含评测结果，不应该被前端直接使用
enum RunStatus {
  pending,
  compiling,
  running,
  success,
  failed,
  timeout,
  canceled,
  internalError,
  connectionError,
  remoteError,
  error,
  unknown;

  bool get isFinished =>
      this == .success ||
      this == .failed ||
      this == .timeout ||
      this == .internalError ||
      this == .connectionError ||
      this == .remoteError ||
      this == .error ||
      this == .unknown ||
      this == .canceled;
}
