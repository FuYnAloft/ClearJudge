enum FieldType { text, password, number, bool, select }

class RunnerField {
  final String label;
  final FieldType type;
  final bool nullable;
  final dynamic defaultValue;
  final String hint;
  final int? min;
  final int? max;
  final int? step;
  final List<String>? options;

  RunnerField({
    required this.label,
    required this.type,
    this.nullable = false,
    this.defaultValue,
    this.hint = '',
    this.min,
    this.max,
    this.step,
    this.options,
  });
}
