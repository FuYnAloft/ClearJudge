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

  DiffRejectMessage.binary({this.rejectButSame = false, String? message})
    : reason = DiffRejectReason.binary,
      message = message ?? 'Binary content or Unknown encoding format';

  DiffRejectMessage.tooLarge({this.rejectButSame = false, String? message})
    : reason = DiffRejectReason.tooLarge,
      message = message ?? 'Content too large to diff';
}
