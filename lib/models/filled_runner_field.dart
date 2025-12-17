import './runner_field.dart';

class FilledRunnerField {
  final RunnerField field;
  final dynamic _value;

  FilledRunnerField({required this.field, required dynamic value})
    : _value = value;

  dynamic get value => isValid ? _value : field.defaultValue;

  bool get isValid {
    if (_value == null) {
      return field.nullable;
    }

    switch (field.type) {
      case FieldType.text:
        return _value is String;
      case FieldType.password:
        return _value is String;
      case FieldType.number:
        if (_value is! num) return false;
        final numValue = _value;
        if (field.min != null && numValue < field.min!) return false;
        if (field.max != null && numValue > field.max!) return false;
        return true;
      case FieldType.bool:
        return _value is bool;
      case FieldType.select:
        return field.options != null && field.options!.contains(_value);
    }
  }
}
