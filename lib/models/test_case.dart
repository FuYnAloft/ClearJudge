import 'package:path/path.dart' as path;

class TestCase {
  final String inputPath;
  final String expectPath;
  final String inputName;
  final String expectName;
  final String id;

  TestCase({
    required this.inputPath,
    required this.expectPath,
    String? inputName,
    String? expectName,
    this.id = '',
  }) : inputName = inputName ?? path.basename(inputPath),
       expectName = expectName ?? path.basename(expectPath);
}
