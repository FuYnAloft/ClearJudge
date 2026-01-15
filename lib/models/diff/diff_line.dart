import 'package:more/diff.dart';

class DiffLine {
  static const int ellipsisMagic = -1;

  final int? leftLineNumber;
  final int? rightLineNumber;
  final String left;
  final String right;
  final OperationType operationType;

  DiffLine({
    this.leftLineNumber,
    this.rightLineNumber,
    this.left = '',
    this.right = '',
    this.operationType = .equal,
  });

  DiffLine.ellipsis()
    : leftLineNumber = ellipsisMagic,
      rightLineNumber = ellipsisMagic,
      left = '...',
      right = '...',
      operationType = .equal;

  bool get hasleftMinus =>
      operationType == .delete || operationType == .replace;
  bool get hasRightPlus =>
      operationType == .insert || operationType == .replace;
  bool get isEllipsis =>
      leftLineNumber == ellipsisMagic && rightLineNumber == ellipsisMagic;

  @override
  String toString() {
    return 'LineDiff(leftLineNumber: $leftLineNumber, rightLineNumber: $rightLineNumber, left: "$left", right: "$right", operationType: $operationType)';
  }
}
