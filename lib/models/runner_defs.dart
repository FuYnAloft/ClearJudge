/// 运行器类型
enum RunnerType { local, remote }

/// 字段出现的位置
enum FieldScope {
  settings, // 只出现在设置页（如：API Key, 编译器路径）
  run, // 只出现在运行页（如：时间限制, 题目ID）
  both; // 两边都出现（较少见，但保留可能性）

  bool get inRunPage => this == .run || this == .both;
  bool get inSettingsPage => this == .settings || this == .both;
}

/// 字段类型
enum FieldType { text, password, number, bool, select }

/// 数值范围定义
class NumberRange {
  final num min;
  final num max;
  final num? step;

  const NumberRange(this.min, this.max, [this.step]);
}

/// 字段定义（元数据）
class RunnerField {
  final String key; // 存入 Map 的键，例如 "time_limit"
  final String label; // UI 显示的名称
  final String hint;
  final FieldType type; // enum: text, number, bool, select, password
  final FieldScope scope; // 关键：决定在哪个页面渲染
  final dynamic defaultValue;
  final List<String> options; // For select type
  final NumberRange numberRange; // For number type

  const RunnerField({
    required this.key,
    required this.label,
    required this.type,
    required this.scope,
    this.hint = '',
    this.defaultValue,
    this.options = const ["missing_options"],
    this.numberRange = const NumberRange(0, 10, 1),
  });

  /// 获取一个非空的默认值，未设置时根据类型返回合理的默认值
  dynamic get defaultValueNotNull =>
      defaultValue ??
      switch (type) {
        FieldType.text || FieldType.password => '',
        FieldType.number => numberRange.min,
        FieldType.bool => false,
        FieldType.select => 0,
      };
}

/// 运行器配置档案（存储在磁盘上的“预设”），会被[GlobalProfileProvider]持有。
class RunnerProfile {
  final String id;
  String name;
  final RunnerType type;

  // "base" 含义取决于类型：
  // Local -> 可执行文件路径/命令 (如 "g++")
  // Remote -> API Base URL (如 "https://judge.api.com")
  String base;

  // 存储在设置页填写的“静态配置”
  Map<String, dynamic> staticConfig;

  RunnerProfile({
    required this.id,
    required this.name,
    required this.type,
    required this.base,
    this.staticConfig = const {},
  });

  // 用于深拷贝修改
  RunnerProfile copyWith({
    String? name,
    String? base,
    Map<String, dynamic>? staticConfig,
  }) {
    return RunnerProfile(
      id: id,
      name: name ?? this.name,
      type: type,
      base: base ?? this.base,
      staticConfig: staticConfig ?? this.staticConfig,
    );
  }
}
