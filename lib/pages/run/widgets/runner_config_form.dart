import 'package:clear_judge/models/runner_defs.dart';
import 'package:clear_judge/pages/run/providers/run_config_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'field_setter_widget.dart';

class RunnerConfigForm extends StatelessWidget {
  const RunnerConfigForm({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. 顶部：Profile 选择器
        _ProfileSelector(),

        const Divider(height: 1),

        // 2. 底部：动态字段列表（占据剩余空间）
        const Expanded(child: _DynamicFieldsList()),
      ],
    );
  }
}

/// 内部组件：Profile 下拉选择
class _ProfileSelector extends StatelessWidget {
  const _ProfileSelector();

  @override
  Widget build(BuildContext context) {
    // 监听 Provider，获取当前选中的 Profile 和所有可选列表
    // 使用 Consumer 确保列表更新时重建
    return Consumer<RunConfigProvider>(
      builder: (context, provider, _) {
        final profiles = provider.availableProfiles;

        return DropdownButtonFormField<String>(
          isDense: true,
          initialValue: provider.selectedProfile?.id,
          decoration: const InputDecoration(
            border: .none,
            contentPadding: .symmetric(vertical: 12),
            prefixIcon: Padding(
              padding: .directional(start: 12, end: 10),
              child: Icon(Icons.directions_run_rounded),
            ),
            suffixIcon: Padding(
              padding: EdgeInsets.only(right: 12.0), // 这里控制倒三角离右边缘的距离
              child: Icon(Icons.arrow_drop_down),
            ),
          ),
          isExpanded: true,
          items: profiles.map((profile) {
            return DropdownMenuItem(
              value: profile.id,
              child: Row(
                children: [
                  // 根据类型显示不同图标
                  Icon(
                    profile.type == RunnerType.local
                        ? Icons.computer
                        : Icons.cloud_outlined,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(profile.name, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (newId) {
            if (newId != null) {
              provider.selectProfile(newId);
            }
          },
        );
      },
    );
  }
}

/// 内部组件：动态字段列表
class _DynamicFieldsList extends StatefulWidget {
  const _DynamicFieldsList();

  @override
  State<_DynamicFieldsList> createState() => _DynamicFieldsListState();
}

class _DynamicFieldsListState extends State<_DynamicFieldsList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
      ),
      child: Consumer<RunConfigProvider>(
        builder: (context, provider, child) {
          // 1. 处理加载状态
          if (provider.isLoadingFields) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(strokeWidth: 2),
                  SizedBox(height: 8),
                  Text("正在拉取配置...", style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          final fields = provider.fields;

          // 2. 处理空状态
          if (fields.isEmpty) {
            return const Center(
              child: Text("该运行器无需额外配置", style: TextStyle(color: Colors.grey)),
            );
          }

          // 3. 构建列表
          return Scrollbar(
            controller: _scrollController,
            thumbVisibility: true, // 桌面端常驻显示滚动条
            trackVisibility: true, // 显示滚动条轨道
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: fields.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final field = fields[index];
                // 使用之前的 FieldSetterWidget
                return FieldSetterWidget(
                  key: ValueKey(field.key), // 关键：添加 Key 确保复用正确
                  field: field,
                );
              },
            ),
          );
        },
      ),
    );
  }
}
