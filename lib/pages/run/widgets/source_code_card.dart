import 'dart:io' show FileSystemEntity;

import 'package:clear_judge/generated/l10n.dart';
import 'package:clear_judge/widgets/control_card.dart';
import 'package:clear_judge/widgets/dashed_drop_zone.dart';
import 'package:clear_judge/widgets/dialogs/rename_dialog.dart';
import 'package:flutter/material.dart';
import 'package:pasteboard/pasteboard.dart';
import 'package:provider/provider.dart';

import '../providers/source_provider.dart';

class SourceCodeCard extends StatelessWidget {
  const SourceCodeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final hasContent = context.select<SourceProvider, bool>(
      (provider) => provider.hasContent,
    );
    return ControlCard(
      title: S.of(context).cardSourceTitle,
      icon: Icons.code,
      actions: [
        // 选择文件
        IconButton(
          onPressed: () {
            context.read<SourceProvider>().pickFile();
          },
          tooltip: S.of(context).tipSourceSelect,
          icon: const Icon(Icons.file_open_outlined, size: 18),
        ),
        // 粘贴
        IconButton(
          onPressed: () async {
            final files = await Pasteboard.files();
            if (files.length > 1) {
              print('Please paste only one source file.'); // TODO: 弹出提示
              return;
            } else if (files.length == 1) {
              final path = files.first;
              final type = await FileSystemEntity.type(path);
              if (type == .file) {
                if (!context.mounted) return; // 检查上下文是否仍然有效
                context.read<SourceProvider>().setFilePath(path);
              } else {
                print('The pasted item is not a file.'); // TODO: 弹出提示
              }
              return; // 防止同时复制了文件夹和文本（例如IDEA），导致文本被认为是源代码
            }

            final text = await Pasteboard.text;
            if (text != null && text.isNotEmpty) {
              if (!context.mounted) return; // 检查上下文是否仍然有效
              context.read<SourceProvider>().setRawCode(text);
            }
          },
          tooltip: S.of(context).tipSourcePaste,
          icon: const Icon(Icons.content_paste_go, size: 18),
        ),
        // 清空
        if (hasContent)
          IconButton(
            onPressed: context.read<SourceProvider>().clear,
            icon: const Icon(Icons.delete_outlined, size: 20),
            // 稍微大一点，因为delete图标本身比较小
            color: Theme.of(context).colorScheme.error,
            tooltip: S.of(context).tipSourceClear,
          ),
      ],
      footer: hasContent ? SourceRenameFooter() : null,
      child: SourceCodeCardBody(),
    );
  }
}

class SourceCodeCardBody extends StatelessWidget {
  const SourceCodeCardBody({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DashedDropZone(
      onDragDone: (detail) async {
        final files = detail.files.map((f) => f.path).toList();
        if (files.length > 1) {
          print('Please drag and drop only one source file.'); // TODO: 弹出提示
          return;
        } else if (files.length == 1) {
          final path = files.first;
          final type = await FileSystemEntity.type(path);
          if (type == .file) {
            if (!context.mounted) return; // 检查上下文是否仍然有效
            context.read<SourceProvider>().setFilePath(path);
          } else {
            print('The dragged item is not a file.'); // TODO: 弹出提示
          }
          return;
        }
      },
      child: Selector<SourceProvider, (bool, String)>(
        selector: (context, provider) =>
            (provider.hasContent, provider.fileName),
        builder: (context, record, _) {
          final (hasContent, fileName) = record;
          // 如果没有文件，显示点击上传样式
          if (!hasContent) {
            return InkWell(
              onTap: () => context.read<SourceProvider>().pickFile(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.upload_file,
                    size: 48,
                    color: colorScheme.primary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    S.of(context).labelSourceAddCenter,
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    S.of(context).labelSourceSupports,
                    style: TextStyle(color: colorScheme.outline, fontSize: 11),
                  ),
                ],
              ),
            );
          }

          // 如果有文件，显示文件信息
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 56,
                  color: colorScheme.secondary,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    fileName,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class SourceRenameFooter extends StatelessWidget {
  const SourceRenameFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final (baseName, extension) = context
        .select<SourceProvider, (String, String)>((p) => p.fileNameParts);

    final colorScheme = Theme.of(context).colorScheme;
    final textStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: colorScheme.onPrimary,
      fontFamily: 'monospace',
      fontWeight: .bold,
      letterSpacing: 0.0,
    );
    return Padding(
      padding: .symmetric(horizontal: 8, vertical: 6),
      child: Align(
        alignment: .centerRight,
        child: Tooltip(
          message: S.of(context).tipSourceRename,
          child: InkWell(
            borderRadius: .all(.circular(10)),
            hoverColor: colorScheme.surface.withValues(alpha: 0.15),
            splashColor: colorScheme.surface.withValues(alpha: 0.25),
            onTap: () async {
              final (String, String)? result =
                  await showDialog<(String, String)>(
                    context: context,
                    builder: (context) => RenameDialog(
                      baseName: baseName,
                      extension: extension.startsWith('.')
                          ? extension.substring(1)
                          : extension,
                    ),
                  );
              if (result != null) {
                final (newBaseName, newExt) = result;
                if (!context.mounted) return;
                await context.read<SourceProvider>().renameFile(
                  name: newBaseName,
                  ext: newExt,
                );
              }
            },
            child: SizedBox(
              height: .infinity,
              child: Ink(
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: .all(.circular(10)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  mainAxisSize: .min,
                  children: [
                    Icon(Icons.edit, size: 14, color: colorScheme.onPrimary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        baseName,
                        style: textStyle,
                        overflow: .ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    Text(extension, style: textStyle, maxLines: 1),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
