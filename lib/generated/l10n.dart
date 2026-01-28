// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Run`
  String get pageRunTitle {
    return Intl.message('Run', name: 'pageRunTitle', desc: '', args: []);
  }

  /// `Bank`
  String get pageBankTitle {
    return Intl.message('Bank', name: 'pageBankTitle', desc: '', args: []);
  }

  /// `Setting`
  String get pageSettingTitle {
    return Intl.message(
      'Setting',
      name: 'pageSettingTitle',
      desc: '',
      args: [],
    );
  }

  /// `CONCURRENCY`
  String get labelConcurrency {
    return Intl.message(
      'CONCURRENCY',
      name: 'labelConcurrency',
      desc: '',
      args: [],
    );
  }

  /// `Runner Config`
  String get cardRunnerTitle {
    return Intl.message(
      'Runner Config',
      name: 'cardRunnerTitle',
      desc: '',
      args: [],
    );
  }

  /// `Test Data`
  String get cardCasesTitle {
    return Intl.message(
      'Test Data',
      name: 'cardCasesTitle',
      desc: '',
      args: [],
    );
  }

  /// `Select Test Case Files`
  String get tipCasesSelect {
    return Intl.message(
      'Select Test Case Files',
      name: 'tipCasesSelect',
      desc: '',
      args: [],
    );
  }

  /// `Paste from Clipboard (files or zip)`
  String get tipCasesPaste {
    return Intl.message(
      'Paste from Clipboard (files or zip)',
      name: 'tipCasesPaste',
      desc: '',
      args: [],
    );
  }

  /// `Clear All`
  String get tipClearAll {
    return Intl.message('Clear All', name: 'tipClearAll', desc: '', args: []);
  }

  /// `{count, plural, one{Pair} other{Pairs}} Ready`
  String labelCasesPaired(int count) {
    return Intl.message(
      '${Intl.plural(count, one: 'Pair', other: 'Pairs')} Ready',
      name: 'labelCasesPaired',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{1 orphan} other{{count} orphans}} unmatched`
  String labelCasesUnmatched(int count) {
    return Intl.message(
      '${Intl.plural(count, one: '1 orphan', other: '$count orphans')} unmatched',
      name: 'labelCasesUnmatched',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{1 unknown file} other{{count} unknown files}}`
  String labelCasesUnknown(int count) {
    return Intl.plural(
      count,
      one: '1 unknown file',
      other: '$count unknown files',
      name: 'labelCasesUnknown',
      desc: '',
      args: [count],
    );
  }

  /// `Click / Drop / Paste to add test cases`
  String get labelCasesAddCenter {
    return Intl.message(
      'Click / Drop / Paste to add test cases',
      name: 'labelCasesAddCenter',
      desc: '',
      args: [],
    );
  }

  /// `Supports zip files or input/output pairs`
  String get labelCasesSupports {
    return Intl.message(
      'Supports zip files or input/output pairs',
      name: 'labelCasesSupports',
      desc: '',
      args: [],
    );
  }

  /// `Import from bank`
  String get btnCasesDownload {
    return Intl.message(
      'Import from bank',
      name: 'btnCasesDownload',
      desc: '',
      args: [],
    );
  }

  /// `Source Code`
  String get cardSourceTitle {
    return Intl.message(
      'Source Code',
      name: 'cardSourceTitle',
      desc: '',
      args: [],
    );
  }

  /// `Select Source File`
  String get tipSourceSelect {
    return Intl.message(
      'Select Source File',
      name: 'tipSourceSelect',
      desc: '',
      args: [],
    );
  }

  /// `Paste from Clipboard (file or text)`
  String get tipSourcePaste {
    return Intl.message(
      'Paste from Clipboard (file or text)',
      name: 'tipSourcePaste',
      desc: '',
      args: [],
    );
  }

  /// `Clear Source`
  String get tipSourceClear {
    return Intl.message(
      'Clear Source',
      name: 'tipSourceClear',
      desc: '',
      args: [],
    );
  }

  /// `Click / Drop / Paste to select source`
  String get labelSourceAddCenter {
    return Intl.message(
      'Click / Drop / Paste to select source',
      name: 'labelSourceAddCenter',
      desc: '',
      args: [],
    );
  }

  /// `Supports .cpp, .py, .java, etc.`
  String get labelSourceSupports {
    return Intl.message(
      'Supports .cpp, .py, .java, etc.',
      name: 'labelSourceSupports',
      desc: '',
      args: [],
    );
  }

  /// `Rename source file (does not affect the original file)`
  String get tipSourceRename {
    return Intl.message(
      'Rename source file (does not affect the original file)',
      name: 'tipSourceRename',
      desc: '',
      args: [],
    );
  }

  /// `Judging in progress`
  String get summaryJudging {
    return Intl.message(
      'Judging in progress',
      name: 'summaryJudging',
      desc: '',
      args: [],
    );
  }

  /// `{finished} / {total} cases finished`
  String summaryJudgingDetail(int finished, int total) {
    return Intl.message(
      '$finished / $total cases finished',
      name: 'summaryJudgingDetail',
      desc: '',
      args: [finished, total],
    );
  }

  /// `Not ready to judge`
  String get summaryNotReady {
    return Intl.message(
      'Not ready to judge',
      name: 'summaryNotReady',
      desc: '',
      args: [],
    );
  }

  /// `No source code`
  String get summaryNotReadyNoSourceDetail {
    return Intl.message(
      'No source code',
      name: 'summaryNotReadyNoSourceDetail',
      desc: '',
      args: [],
    );
  }

  /// `No runner profile selected`
  String get summaryNotReadyNoConfigDetail {
    return Intl.message(
      'No runner profile selected',
      name: 'summaryNotReadyNoConfigDetail',
      desc: '',
      args: [],
    );
  }

  /// `No test cases loaded`
  String get summaryNotReadyNoCasesDetail {
    return Intl.message(
      'No test cases loaded',
      name: 'summaryNotReadyNoCasesDetail',
      desc: '',
      args: [],
    );
  }

  /// `Judgment completed`
  String get summaryCompleted {
    return Intl.message(
      'Judgment completed',
      name: 'summaryCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Accepted: {accepted} / {total}`
  String summaryCompletedDetail(int accepted, int total) {
    return Intl.message(
      'Accepted: $accepted / $total',
      name: 'summaryCompletedDetail',
      desc: '',
      args: [accepted, total],
    );
  }

  /// `Ready to judge`
  String get summaryReady {
    return Intl.message(
      'Ready to judge',
      name: 'summaryReady',
      desc: '',
      args: [],
    );
  }

  /// `{count} Test Cases loaded`
  String summaryReadyDetail(int count) {
    return Intl.message(
      '$count Test Cases loaded',
      name: 'summaryReadyDetail',
      desc: '',
      args: [count],
    );
  }

  /// `RUN JUDGE`
  String get btnRunJudge {
    return Intl.message('RUN JUDGE', name: 'btnRunJudge', desc: '', args: []);
  }

  /// `STOP JUDGE`
  String get btnStopJudge {
    return Intl.message('STOP JUDGE', name: 'btnStopJudge', desc: '', args: []);
  }

  /// `CLEAR`
  String get btnClear {
    return Intl.message('CLEAR', name: 'btnClear', desc: '', args: []);
  }

  /// `The question bank page is not finished yet\nYou can use the "Import from Bank" function on the running page first`
  String get devBankPageNotImpl {
    return Intl.message(
      'The question bank page is not finished yet\nYou can use the "Import from Bank" function on the running page first',
      name: 'devBankPageNotImpl',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
