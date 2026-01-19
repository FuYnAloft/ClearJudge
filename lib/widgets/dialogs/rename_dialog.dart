import 'package:flutter/material.dart';

class RenameDialog extends StatefulWidget {
  // 修改处：拆分为两个参数
  final String baseName;
  final String extension;

  const RenameDialog({
    super.key,
    required this.baseName,
    required this.extension,
  });

  @override
  State<RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<RenameDialog> {
  late TextEditingController baseNameCtrl;
  late TextEditingController extCtrl;

  final List<String> recommendExts = [
    'py',
    'js',
    'java',
    'cpp',
    'c',
    'cs',
    'go',
    'rs',
    'kt',
    'ts',
    'dart',
  ];

  @override
  @override
  void initState() {
    super.initState();
    // 修改处：直接使用传入的参数初始化控制器
    baseNameCtrl = TextEditingController(text: widget.baseName);
    extCtrl = TextEditingController(text: widget.extension);
  }

  @override
  void dispose() {
    baseNameCtrl.dispose();
    extCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.pop(context, (baseNameCtrl.text, extCtrl.text));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // 统一定义输入框的 Decoration，保证高度一致
    InputDecoration getInputDecoration(String label, {Widget? suffix}) {
      return InputDecoration(
        labelText: label,
        isDense: true,
        // 关键：明确控制内边距，bottom: 8 决定了文字距离底线的距离
        // 这样我们就能算出那个"点"应该放多高
        contentPadding: const EdgeInsets.only(top: 4, bottom: 8),
        border: const UnderlineInputBorder(),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.4),
          ),
        ),
        suffixIcon: suffix,
        // 调整 suffix 图标的约束，防止它把输入框撑高
        suffixIconConstraints: const BoxConstraints(
          maxHeight: 32,
          minWidth: 32,
        ),
      );
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      child: Container(
        width: 440,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rename',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // 核心修改：使用 CrossAxisAlignment.end (底部对齐)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // 1. 文件名
                Expanded(
                  child: TextField(
                    controller: baseNameCtrl,
                    onSubmitted: (_) => _submit(),
                    decoration: getInputDecoration('Filename'),
                  ),
                ),

                // 2. 中间的点
                Padding(
                  // 这里的 bottom: 5 是微调的关键。
                  // 因为 TextField 的线在最底部，而 Text('.') 有自带的行高。
                  // 5.0 左右通常能让点正好压在灰线上。你可以尝试 4.0 - 6.0 之间调整。
                  padding: const EdgeInsets.only(left: 8, right: 8, bottom: 5),
                  child: Text(
                    '.',
                    style: TextStyle(
                      fontSize: 18, // 字体改小，不再那么突兀
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurfaceVariant,
                      height: 1.0, // 消除文字额外的行高影响
                    ),
                  ),
                ),

                // 3. 拓展名
                SizedBox(
                  width: 90,
                  child: TextField(
                    controller: extCtrl,
                    autofocus: true,
                    onSubmitted: (_) => _submit(),
                    style: TextStyle(
                      color: colorScheme.tertiary,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: getInputDecoration(
                      'Extension',
                      suffix: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          Icons.arrow_drop_down,
                          size: 18,
                          color: colorScheme.tertiary,
                        ),
                        onSelected: (String value) {
                          setState(() {
                            extCtrl.text = value;
                          });
                        },
                        tooltip: 'extension suggestions',
                        itemBuilder: (BuildContext context) {
                          return recommendExts.map((String choice) {
                            return PopupMenuItem<String>(
                              height: 32,
                              value: choice,
                              child: Text(
                                choice,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: colorScheme.tertiary,
                                ),
                              ),
                            );
                          }).toList();
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Confirm'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
