import 'dart:typed_data';

class TestCase {
  final Uint8List input;
  final Uint8List expect;
  final String id;
  final String label;

  TestCase({
    required this.input,
    required this.expect,
    this.id = '',
    String? label,
  }) : label = label ?? 'Test Case $id';
}
