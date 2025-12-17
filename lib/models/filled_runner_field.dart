import './runner_field.dart';

class FilledRunnerField {
  final RunnerField field;
  final dynamic value;

  FilledRunnerField({required this.field, required this.value});

  bool get isValid {
    switch (field.type) {
      case FieldType.number:
        if (value is! num) return false;
        if (field.min != null && value < field.min!) return false;
        if (field.max != null && value > field.max!) return false;
        return true;
      case FieldType.text:
      case FieldType.password:
        if (value is! String) return false;
        return true;
      case FieldType.bool:
        return value is bool;
      case FieldType.select:
        if (field.options == null) return false;
        return field.options!.contains(value);
    }
  }
}
