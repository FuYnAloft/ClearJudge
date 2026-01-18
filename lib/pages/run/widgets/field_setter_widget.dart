import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/runner_defs.dart';
import '../providers/run_config_provider.dart';

class FieldSetterWidget extends StatefulWidget {
  final RunnerField field;

  const FieldSetterWidget({super.key, required this.field});

  @override
  State<FieldSetterWidget> createState() => _FieldSetterWidgetState();
}

class _FieldSetterWidgetState extends State<FieldSetterWidget> {
  // 仅针对 Text/Password 类型使用的控制器和焦点节点
  late TextEditingController _textController;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    // 初始化文本控制器（初始值为空，稍后在 build 中由 Selector 填充）
    _textController = TextEditingController();
    _focusNode = FocusNode();

    // 监听焦点变化，实现“焦点离开时更新 Provider”
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      // 焦点丢失，读取控制器的值并写入 Provider
      final provider = context.read<RunConfigProvider>();
      // 避免写入相同的值导致 notifyListeners
      if (provider.currentConfig[widget.field.key] != _textController.text) {
        provider.updateField(widget.field.key, _textController.text);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 使用 Selector 监听特定 Key 的值变化
    // selector 返回 dynamic，因为配置值可能是 int, bool, string 等
    return Selector<RunConfigProvider, dynamic>(
      selector: (context, provider) {
        // 获取当前值，如果为 null 则使用字段定义的默认值
        return provider.currentConfig[widget.field.key] ??
            widget.field.defaultValueNotNull;
      },
      shouldRebuild: (previous, next) => previous != next,
      builder: (context, currentValue, child) {
        switch (widget.field.type) {
          case FieldType.text:
          case FieldType.password:
            return _buildTextField(currentValue);
          case FieldType.number:
            return _buildSlider(currentValue);
          case FieldType.bool:
            return _buildCheckbox(currentValue);
          case FieldType.select:
            return _buildDropdown(currentValue);
        }
      },
    );
  }

  /// 构建文本输入框 (Text / Password)
  Widget _buildTextField(dynamic currentValue) {
    // 只有当 Provider 的值与 Controller 不一致时才更新 Text
    // 这解决了 Profile 切换时更新 UI 的问题，同时因为我们在编辑时 Provider 不会变，
    // 所以打字过程中不会重置光标位置
    final String textValue = currentValue?.toString() ?? '';
    if (_textController.text != textValue && !_focusNode.hasFocus) {
      _textController.text = textValue;
    }

    return TextField(
      controller: _textController,
      focusNode: _focusNode,
      obscureText: widget.field.type == FieldType.password,
      decoration: InputDecoration(
        labelText: widget.field.label,
        hintText: widget.field.hint.isNotEmpty ? widget.field.hint : null,
        border: const OutlineInputBorder(),
        isDense: true, // 稍微紧凑一点
      ),
    );
  }

  /// 构建滑块 (Number)
  Widget _buildSlider(dynamic currentValue) {
    // 确保值是 num 类型
    final num val = (currentValue is num)
        ? currentValue
        : widget.field.numberRange.min;
    final double doubleVal = val.toDouble();

    final min = widget.field.numberRange.min.toDouble();
    final max = widget.field.numberRange.max.toDouble();
    final step = widget.field.numberRange.step;

    // 判断是否应该以整数处理
    final bool isTypeInt =
        widget.field.numberRange.min is int &&
        widget.field.numberRange.max is int &&
        widget.field.defaultValue is int &&
        (step == null || step is int);

    // 确定小数位数：尝试从 step 计算精度，最大 5 位
    int fractionDigits = 0;
    if (!isTypeInt && step != null) {
      for (int i = 1; i <= 5; i++) {
        fractionDigits = i;
        if ((step - double.parse(step.toStringAsFixed(i))).abs() < 1e-10) {
          break;
        }
      }
    } else if (!isTypeInt) {
      fractionDigits = 2; // 默认两位
    }

    // 计算divisions (刻度数量)
    int? divisions;
    if (step != null && step > 0) {
      divisions = ((max - min) / step.toDouble()).round();
    }

    // 处理显示用的字符串
    String displayValue = isTypeInt
        ? val.round().toString()
        : val.toStringAsFixed(fractionDigits);

    return InputDecorator(
      decoration: InputDecoration(
        labelText: widget.field.label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: doubleVal.clamp(min, max), // 防止越界报错
                  min: min,
                  max: max,
                  divisions: divisions,
                  label: displayValue, // 拖动时显示的气泡
                  onChanged: (newValue) {
                    num finalValue;
                    if (isTypeInt) {
                      finalValue = newValue.round();
                    } else {
                      // 根据计算出的精度进行四舍五入
                      finalValue = double.parse(
                        newValue.toStringAsFixed(fractionDigits),
                      );
                    }
                    context.read<RunConfigProvider>().updateField(
                      widget.field.key,
                      finalValue,
                    );
                  },
                ),
              ),
              // 在尾部显示当前数值：缩小宽度
              SizedBox(
                width: 42, // 减小宽度
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    displayValue,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (widget.field.hint.isNotEmpty)
            Text(
              widget.field.hint,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
        ],
      ),
    );
  }

  /// 构建复选框 (Bool)
  Widget _buildCheckbox(dynamic currentValue) {
    final bool val = (currentValue is bool) ? currentValue : false;

    return CheckboxListTile(
      title: Text(widget.field.label),
      subtitle: widget.field.hint.isNotEmpty ? Text(widget.field.hint) : null,
      value: val,
      onChanged: (newValue) {
        if (newValue != null) {
          context.read<RunConfigProvider>().updateField(
            widget.field.key,
            newValue,
          );
        }
      },
      controlAffinity: ListTileControlAffinity.leading, // 勾选框在前面
      contentPadding: EdgeInsets.zero,
    );
  }

  /// 构建下拉菜单 (Select)
  Widget _buildDropdown(dynamic currentValue) {
    // 假设 select 类型存储的是 index (int)，根据你的 defaultValueNotNull 逻辑 (FieldType.select => 0)
    int index = (currentValue is int) ? currentValue : 0;

    // 安全检查，防止越界
    if (index < 0 || index >= widget.field.options.length) {
      index = 0;
    }

    return DropdownButtonFormField<int>(
      initialValue: index,
      decoration: InputDecoration(
        labelText: widget.field.label,
        helperText: widget.field.hint.isNotEmpty ? widget.field.hint : null,
        border: const OutlineInputBorder(),
      ),
      items: List.generate(widget.field.options.length, (i) {
        return DropdownMenuItem(value: i, child: Text(widget.field.options[i]));
      }),
      onChanged: (newIndex) {
        if (newIndex != null) {
          context.read<RunConfigProvider>().updateField(
            widget.field.key,
            newIndex,
          );
        }
      },
    );
  }
}
