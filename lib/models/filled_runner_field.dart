import './runner_field.dart';

class FilledRunnerField {
  final RunnerField field;
  final dynamic _value;

  FilledRunnerField({required this.field, required dynamic value})
    : _value = value;

  dynamic get value => isValid ? _value : field.defaultValue;

  bool get isValid {
    switch (field.type) {
      case FieldType.number:
        if (_value is! num) return false;
        if (field.min != null && _value < field.min!) return false;
        if (field.max != null && _value > field.max!) return false;
        return true;
      case FieldType.text:
      case FieldType.password:
        if (_value is! String) return false;
        return true;
      case FieldType.bool:
        return _value is bool;
      case FieldType.select:
        if (field.options == null) return false;
        return field.options!.contains(_value);
    }
  }
}
