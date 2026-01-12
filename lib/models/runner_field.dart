enum FieldType { text, password, number, bool, select }

enum FieldScope { settings, run }

class RunnerField {
  final String key; // 新增：用于存储数据的 Key (如 "time_limit", "cmd_path")
  final String label;
  final FieldType type;
  final FieldScope scope;
  final bool nullable;
  final dynamic defaultValue;
  final String hint;
  final int? min;
  final int? max;
  final int? step;
  final List<String>? options;

  RunnerField({
    required this.key,
    required this.label,
    required this.type,
    this.scope = FieldScope.run,
    this.nullable = false,
    this.defaultValue,
    this.hint = '',
    this.min,
    this.max,
    this.step,
    this.options,
  });
}
