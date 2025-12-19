import 'dart:typed_data';

class TestCase {
  final Uint8List input;
  final Uint8List expect;
  final String inputName;
  final String expectName;
  final String id;
  final String label;

  TestCase({
    required this.input,
    required this.expect,
    this.inputName = 'case.in',
    this.expectName = 'case.out',
    this.id = '',
    String? label,
  }) : label = label ?? 'Test Case $id';
}
