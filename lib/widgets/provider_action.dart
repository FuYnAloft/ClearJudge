import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// T: Provider 类型
/// V: 监听的字段类型
class ProviderAction<T, V> extends StatelessWidget {
  /// 选择要监听的特定字段
  final V Function(T value) selector;

  /// 构建 UI。它把选中的值 [value] 和 provider 实例 [notifier] 都传给你
  final Widget Function(BuildContext context, V value, T notifier) builder;

  const ProviderAction({
    super.key,
    required this.selector,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    // 1. 精准监听：只有 selector 返回的值变化时，这里的 builder 才会重新执行
    final value = context.select<T, V>(selector);

    // 2. 获取引用：获取 provider 实例用于调用方法，read 不会引起重建
    final notifier = context.read<T>();

    // 3. 将数据和方法源分发给外部
    return builder(context, value, notifier);
  }
}
