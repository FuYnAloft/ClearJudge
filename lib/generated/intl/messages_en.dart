// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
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
  String get localeName => 'en';

  static String m0(count) =>
      "${Intl.plural(count, one: 'Pair', other: 'Pairs')} Ready";

  static String m1(count) =>
      "${Intl.plural(count, one: '1 unknown file', other: '${count} unknown files')}";

  static String m2(count) =>
      "${Intl.plural(count, one: '1 orphan', other: '${count} orphans')} unmatched";

  static String m3(accepted, total) => "Accepted: ${accepted} / ${total}";

  static String m4(finished, total) => "${finished} / ${total} cases finished";

  static String m5(count) => "${count} Test Cases loaded";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "btnCasesDownload": MessageLookupByLibrary.simpleMessage(
      "Import from bank",
    ),
    "btnClear": MessageLookupByLibrary.simpleMessage("CLEAR"),
    "btnRunJudge": MessageLookupByLibrary.simpleMessage("RUN JUDGE"),
    "btnStopJudge": MessageLookupByLibrary.simpleMessage("STOP JUDGE"),
    "cardCasesTitle": MessageLookupByLibrary.simpleMessage("Test Data"),
    "cardRunnerTitle": MessageLookupByLibrary.simpleMessage("Runner Config"),
    "cardSourceTitle": MessageLookupByLibrary.simpleMessage("Source Code"),
    "devBankPageNotImpl": MessageLookupByLibrary.simpleMessage(
      "The question bank page is not finished yet\nYou can use the \"Import from Bank\" function on the running page first",
    ),
    "labelCasesAddCenter": MessageLookupByLibrary.simpleMessage(
      "Click / Drop / Paste to add test cases",
    ),
    "labelCasesPaired": m0,
    "labelCasesSupports": MessageLookupByLibrary.simpleMessage(
      "Supports zip files or input/output pairs",
    ),
    "labelCasesUnknown": m1,
    "labelCasesUnmatched": m2,
    "labelConcurrency": MessageLookupByLibrary.simpleMessage("CONCURRENCY"),
    "labelSourceAddCenter": MessageLookupByLibrary.simpleMessage(
      "Click / Drop / Paste to select source",
    ),
    "labelSourceSupports": MessageLookupByLibrary.simpleMessage(
      "Supports .cpp, .py, .java, etc.",
    ),
    "pageBankTitle": MessageLookupByLibrary.simpleMessage("Bank"),
    "pageRunTitle": MessageLookupByLibrary.simpleMessage("Run"),
    "pageSettingTitle": MessageLookupByLibrary.simpleMessage("Setting"),
    "summaryCompleted": MessageLookupByLibrary.simpleMessage(
      "Judgment completed",
    ),
    "summaryCompletedDetail": m3,
    "summaryJudging": MessageLookupByLibrary.simpleMessage(
      "Judging in progress",
    ),
    "summaryJudgingDetail": m4,
    "summaryNotReady": MessageLookupByLibrary.simpleMessage(
      "Not ready to judge",
    ),
    "summaryNotReadyNoCasesDetail": MessageLookupByLibrary.simpleMessage(
      "No test cases loaded",
    ),
    "summaryNotReadyNoConfigDetail": MessageLookupByLibrary.simpleMessage(
      "No runner profile selected",
    ),
    "summaryNotReadyNoSourceDetail": MessageLookupByLibrary.simpleMessage(
      "No source code",
    ),
    "summaryReady": MessageLookupByLibrary.simpleMessage("Ready to judge"),
    "summaryReadyDetail": m5,
    "tipCasesPaste": MessageLookupByLibrary.simpleMessage(
      "Paste from Clipboard (files or zip)",
    ),
    "tipCasesSelect": MessageLookupByLibrary.simpleMessage(
      "Select Test Case Files",
    ),
    "tipClearAll": MessageLookupByLibrary.simpleMessage("Clear All"),
    "tipSourceClear": MessageLookupByLibrary.simpleMessage("Clear Source"),
    "tipSourcePaste": MessageLookupByLibrary.simpleMessage(
      "Paste from Clipboard (file or text)",
    ),
    "tipSourceRename": MessageLookupByLibrary.simpleMessage(
      "Rename source file (does not affect the original file)",
    ),
    "tipSourceSelect": MessageLookupByLibrary.simpleMessage(
      "Select Source File",
    ),
  };
}
