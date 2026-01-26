import 'package:clear_judge/mixins/config_persistence_mixin.dart';
import 'package:clear_judge/providers/bank_config_provider.dart';
import 'package:clear_judge/providers/runner_profile_provider.dart';
import 'package:clear_judge/providers/theme_controller.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:open_dir/open_dir.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final runnerProvider = context.read<RunnerProfileProvider>();
    final bankProvider = context.read<BankConfigProvider>();
    final themeController = context.read<ThemeController>();
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          crossAxisAlignment: .center,
          spacing: 12,
          children: [
            Text('设置页还没做好，暂时需要手改配置文件', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            Text('题库配置', style: textTheme.titleMedium),
            _configActions(runnerProvider),
            Text('运行器配置', style: textTheme.titleMedium),
            _configActions(bankProvider),
            const SizedBox(height: 12),
            Text('主题色', style: textTheme.titleMedium),
            FractionallySizedBox(
              widthFactor: 0.7,
              child: SizedBox(
                height: 36,
                child: ColorPickerSlider(
                  .hue,
                  .fromColor(themeController.seedColor),
                  (HSVColor color) =>
                      themeController.setSeedColor(color.toColor()),
                  displayThumbColor: true,
                  fullThumbColor: true,
                ),
              ),
            ),
            Text('', style: textTheme.titleLarge),
          ],
        ),
      ),
    );
  }

  Row _configActions(ConfigPersistenceMixin p) {
    return Row(
      mainAxisSize: .min,
      spacing: 8.0,
      children: [
        ElevatedButton.icon(
          icon: Icon(Icons.file_open_rounded),
          label: Text('打开配置文件'),
          onPressed: () async {
            await OpenDir().openNativeDir(
              path: (await getApplicationSupportDirectory()).path,
              highlightedFileName: '${p.configName}.json',
            );
          },
        ),
        ElevatedButton.icon(
          icon: Icon(Icons.refresh),
          label: Text('加载配置'),
          onPressed: () async {
            await p.loadFromFile();
          },
        ),
        ElevatedButton.icon(
          icon: Icon(Icons.save_alt),
          label: Text('保存配置'),
          onPressed: () async {
            await p.saveToFile();
          },
        ),
        ElevatedButton.icon(
          icon: Icon(Icons.upload_file),
          label: Text('导入配置'),
          onPressed: () async {
            final result = await FilePicker.platform.pickFiles(
              dialogTitle: '选择配置文件导入',
              allowedExtensions: ['json'],
              type: FileType.custom,
            );
            if (result != null && result.files.isNotEmpty) {
              final filePath = result.files.first.path;
              if (filePath != null) {
                await p.loadFromFile(filePath);
              }
            }
          },
        ),
        ElevatedButton.icon(
          icon: Icon(Icons.open_in_new),
          label: Text('导出配置'),
          onPressed: () async {
            final path = await FilePicker.platform.saveFile(
              dialogTitle: '选择配置文件导出位置',
              fileName: '${p.configName}.json',
              allowedExtensions: ['json'],
              type: FileType.custom,
            );
            if (path != null) {
              await p.saveToFile(path);
            }
          },
        ),
      ],
    );
  }
}
