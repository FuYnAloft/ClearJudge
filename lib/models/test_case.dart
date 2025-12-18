import 'dart:typed_data';

class TestCase {
  final Uint8List input;
  final Uint8List output;
  final int index;
  final String id;
  final String label;

  TestCase({
    required this.input,
    required this.output,
    this.index = -1,
    this.id = '',
    String? label,
  }) : label = label ?? (index >= 0 ? 'Test Case #$index' : 'Test Case');
}
