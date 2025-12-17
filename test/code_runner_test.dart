import 'package:clear_judge/services/code_runner.dart';

///test code
void main() async {
  LocalRunner myRunner = .fromArgsString(
    executable: 'python',
    argsStringWhenFilePath: r'$Source$',
    argsStringWhenCodeString: r'-c $Source$',
  );

  await for (var result in myRunner.startAndWatch(
    sourceType: .filePath,
    source: '''./test/example_python_script.py''',
    input: 'Hello, World!',
  )) {
    print(result);
    await Future.delayed(Duration(milliseconds: 1000));
  }
}
