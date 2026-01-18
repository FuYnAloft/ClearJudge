import 'package:clear_judge/models/diff/diff_line.dart';
import 'package:flutter/material.dart';
import 'package:linked_scroll_controller/linked_scroll_controller.dart';
import 'package:more/diff.dart';

class SideBySideDiffView extends StatefulWidget {
  final List<DiffLine> diffLines;
  final double lineHeight;
  final TextStyle textStyle;
  final double gutterWidth;

  const SideBySideDiffView({
    super.key,
    required this.diffLines,
    this.lineHeight = 24.0, // 固定行高默认值
    this.gutterWidth = 50.0, // 行号区域宽度
    this.textStyle = const TextStyle(
      fontFamily: 'monospace',
      fontSize: 14,
      height: 1.2, // 调整行高倍率以垂直居中
    ),
  });

  @override
  State<SideBySideDiffView> createState() => _SideBySideDiffViewState();
}

class _SideBySideDiffViewState extends State<SideBySideDiffView> {
  late LinkedScrollControllerGroup _controllers;
  late ScrollController _leftGutterController;
  late ScrollController _leftContentController;
  late ScrollController _rightGutterController;
  late ScrollController _rightContentController;

  @override
  void initState() {
    super.initState();
    _controllers = LinkedScrollControllerGroup();
    _leftGutterController = _controllers.addAndGet();
    _leftContentController = _controllers.addAndGet();
    _rightGutterController = _controllers.addAndGet();
    _rightContentController = _controllers.addAndGet();
  }

  @override
  void dispose() {
    _leftGutterController.dispose();
    _leftContentController.dispose();
    _rightGutterController.dispose();
    _rightContentController.dispose();
    super.dispose();
  }

  // 获取背景颜色
  Color? _getBackgroundColor(OperationType type, bool isLeft) {
    // 简单的配色方案
    const deleteColor = Color(0xFFFFCDD2); // 浅红
    const insertColor = Color(0xFFC8E6C9); // 浅绿
    const replaceDeleteColor = Color(0xFFFFE0E0); // 更浅的红
    const replaceInsertColor = Color(0xFFE0F2F1); // 更浅的绿

    switch (type) {
      case OperationType.delete:
        return isLeft ? deleteColor : null;
      case OperationType.insert:
        return isLeft ? null : insertColor;
      case OperationType.replace:
        return isLeft ? replaceDeleteColor : replaceInsertColor;
      case OperationType.equal:
        return null;
    }
  }

  // 构建单个单元格
  Widget _buildCell({
    required String text,
    required int? lineNum,
    required bool isGutter,
    required bool isLeft,
    required OperationType opType,
    required bool isEllipsis,
  }) {
    final bgColor = _getBackgroundColor(opType, isLeft);

    // 如果是Gutter(行号)，样式不同
    if (isGutter) {
      return Container(
        height: widget.lineHeight,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 8),
        color: Colors.grey[200], // 行号栏背景
        child: Text(
          isEllipsis ? '...' : (lineNum?.toString() ?? ''),
          style: widget.textStyle.copyWith(color: Colors.grey[600]),
          maxLines: 1,
        ),
      );
    }

    // 内容区域
    return Container(
      height: widget.lineHeight,
      color: bgColor,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: isEllipsis ? .center : .centerLeft, // 如果是省略号则居中
      child: Text(
        '$text\r\n', // 复制时有换行 TODO: 确认在Linux上的表现
        style: widget.textStyle,
        maxLines: 1,
        overflow: TextOverflow.fade, // 溢出淡出
        softWrap: false, // 强制不换行
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 使用 itemExtent 对性能和对齐至关重要
    final itemExtent = widget.lineHeight;
    final itemCount = widget.diffLines.length;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          // 1. 左行号
          SizedBox(
            width: widget.gutterWidth,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                scrollbars: false, // 禁用滚动条
              ),
              child: ListView.builder(
                controller: _leftGutterController,
                itemExtent: itemExtent,
                itemCount: itemCount,
                itemBuilder: (context, index) {
                  final line = widget.diffLines[index];
                  return _buildCell(
                    text: '',
                    lineNum: line.leftLineNumber,
                    isGutter: true,
                    isLeft: true,
                    opType: line.operationType,
                    isEllipsis: line.isEllipsis,
                  );
                },
              ),
            ),
          ),

          // 2. 左内容 (可选择，包裹 SelectionArea)
          Expanded(
            child: SelectionArea(
              child: ListView.builder(
                controller: _leftContentController,
                itemExtent: itemExtent,
                itemCount: itemCount,
                itemBuilder: (context, index) {
                  final line = widget.diffLines[index];
                  return _buildCell(
                    text: line.left,
                    lineNum: null,
                    isGutter: false,
                    isLeft: true,
                    opType: line.operationType,
                    isEllipsis: line.isEllipsis,
                  );
                },
              ),
            ),
          ),

          // 分割线
          VerticalDivider(width: 1, thickness: 1, color: Colors.grey.shade300),

          // 3. 右行号
          SizedBox(
            width: widget.gutterWidth,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                scrollbars: false, // 禁用滚动条
              ),
              child: ListView.builder(
                controller: _rightGutterController,

                itemExtent: itemExtent,
                itemCount: itemCount,
                itemBuilder: (context, index) {
                  final line = widget.diffLines[index];
                  return _buildCell(
                    text: '',
                    lineNum: line.rightLineNumber,
                    isGutter: true,
                    isLeft: false,
                    opType: line.operationType,
                    isEllipsis: line.isEllipsis,
                  );
                },
              ),
            ),
          ),

          // 4. 右内容 (可选择，包裹 SelectionArea)
          Expanded(
            child: SelectionArea(
              child: ListView.builder(
                controller: _rightContentController,
                itemExtent: itemExtent,
                itemCount: itemCount,
                itemBuilder: (context, index) {
                  final line = widget.diffLines[index];
                  return _buildCell(
                    text: line.right,
                    lineNum: null,
                    isGutter: false,
                    isLeft: false,
                    opType: line.operationType,
                    isEllipsis: line.isEllipsis,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
