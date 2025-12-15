import 'package:clear_judge/utils/code_runner.dart';

///test code
void main() async {
  LocalRunner myRunner = .fromArgsString(
    executable: 'python',
    argsStringWhenFilePath: r'$Source$',
    argsStringWhenCodeString: r'-c $Source$',
  );
  // var id = myRunner.start(
  //   sourceType: .filePath,
  //   source: './dev/example_python_script.py',
  //   input: 'hello',
  // );

  await for (var result in myRunner.startAndWatch(
    sourceType: .filePath,
    source: '''./test/example_python_script.py''',
    input: 'Hello, World!',
  )) {
    print(result);
    await Future.delayed(Duration(milliseconds: 1000));
  }
}
