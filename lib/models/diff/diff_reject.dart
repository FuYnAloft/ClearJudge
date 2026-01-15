enum DiffRejectReason { binary, tooLarge, other }

class DiffRejectMessage {
  final DiffRejectReason reason;
  final String message;
  final bool rejectButSame;

  DiffRejectMessage(
    this.reason, {
    this.message = '',
    this.rejectButSame = false,
  });
}
