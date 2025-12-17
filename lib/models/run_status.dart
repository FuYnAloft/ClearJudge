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
