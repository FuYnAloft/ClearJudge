// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a zh_CN locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'zh_CN';

  static String m0(count) => "对已就绪";

  static String m1(count) => "${count} 个未知文件";

  static String m2(count) => "${count} 个孤立文件未匹配";

  static String m3(accepted, total) => "Accepted: ${accepted} / ${total}";

  static String m4(finished, total) => "${finished} / ${total} 个用例已完成";

  static String m5(count) => "已加载 ${count} 个测试用例";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "btnCasesDownload": MessageLookupByLibrary.simpleMessage("从在线题库导入"),
    "btnClear": MessageLookupByLibrary.simpleMessage("清空"),
    "btnRunJudge": MessageLookupByLibrary.simpleMessage("开始评测"),
    "btnStopJudge": MessageLookupByLibrary.simpleMessage("停止评测"),
    "cardCasesTitle": MessageLookupByLibrary.simpleMessage("测试数据"),
    "cardRunnerTitle": MessageLookupByLibrary.simpleMessage("运行器配置"),
    "cardSourceTitle": MessageLookupByLibrary.simpleMessage("源代码"),
    "devBankPageNotImpl": MessageLookupByLibrary.simpleMessage(
      "题库页面还没有做完\n可以先用运行页的“从题库导入”功能",
    ),
    "labelCasesAddCenter": MessageLookupByLibrary.simpleMessage(
      "点击 / 拖拽 / 粘贴以添加测试用例",
    ),
    "labelCasesPaired": m0,
    "labelCasesSupports": MessageLookupByLibrary.simpleMessage(
      "支持 zip 文件或输入/输出对",
    ),
    "labelCasesUnknown": m1,
    "labelCasesUnmatched": m2,
    "labelConcurrency": MessageLookupByLibrary.simpleMessage("并发量"),
    "labelSourceAddCenter": MessageLookupByLibrary.simpleMessage(
      "点击 / 拖拽 / 粘贴以选择源代码",
    ),
    "labelSourceSupports": MessageLookupByLibrary.simpleMessage(
      "支持 .cpp .py .java 等",
    ),
    "pageBankTitle": MessageLookupByLibrary.simpleMessage("题库"),
    "pageRunTitle": MessageLookupByLibrary.simpleMessage("运行"),
    "pageSettingTitle": MessageLookupByLibrary.simpleMessage("设置"),
    "summaryCompleted": MessageLookupByLibrary.simpleMessage("评测已完成"),
    "summaryCompletedDetail": m3,
    "summaryJudging": MessageLookupByLibrary.simpleMessage("正在评测中"),
    "summaryJudgingDetail": m4,
    "summaryNotReady": MessageLookupByLibrary.simpleMessage("未准备好评测"),
    "summaryNotReadyNoCasesDetail": MessageLookupByLibrary.simpleMessage(
      "未加载测试用例",
    ),
    "summaryNotReadyNoConfigDetail": MessageLookupByLibrary.simpleMessage(
      "未选择运行器配置",
    ),
    "summaryNotReadyNoSourceDetail": MessageLookupByLibrary.simpleMessage(
      "未选择源代码",
    ),
    "summaryReady": MessageLookupByLibrary.simpleMessage("测评准备就绪"),
    "summaryReadyDetail": m5,
    "tipCasesPaste": MessageLookupByLibrary.simpleMessage("从剪贴板粘贴（文件或 zip）"),
    "tipCasesSelect": MessageLookupByLibrary.simpleMessage("选择测试用例文件"),
    "tipClearAll": MessageLookupByLibrary.simpleMessage("清空全部"),
    "tipSourceClear": MessageLookupByLibrary.simpleMessage("清除源代码"),
    "tipSourcePaste": MessageLookupByLibrary.simpleMessage("从剪贴板粘贴（文件或文本）"),
    "tipSourceRename": MessageLookupByLibrary.simpleMessage("重命名源代码（不会影响原文件）"),
    "tipSourceSelect": MessageLookupByLibrary.simpleMessage("选择源代码文件"),
  };
}
