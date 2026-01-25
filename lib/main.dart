import 'dart:async';
import 'dart:io' show Platform;

import 'package:bot_toast/bot_toast.dart';
import 'package:clear_judge/providers/theme_mode_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

import 'app_shell.dart';
import 'generated/l10n.dart';
import 'pages/main_scaffold.dart';
import 'pages/run/providers/judge_execution_provider.dart';
import 'pages/run/providers/run_config_provider.dart';
import 'pages/run/providers/source_provider.dart';
import 'pages/run/providers/test_cases_provider.dart';
import 'providers/bank_config_provider.dart';
import 'providers/runner_profile_provider.dart';
import 'services/job_manager.dart';
import 'themes/judge_result_colors.dart';
import 'utils/cache_manager.dart';
import 'widgets/custom_error_widget.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // 确保 Flutter 绑定已初始化

  await CacheManager.init(); // 初始化缓存管理器
  unawaited(CacheManager.clearAll()); // 异步清理缓存

  if (Platform.isAndroid || Platform.isIOS) {
    // 设置状态栏背景透明
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
    );
    // 让 App 内容延伸到系统边缘
    await SystemChrome.setEnabledSystemUIMode(.edgeToEdge);
  }

  // 仅在桌面端初始化 WindowManager
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await windowManager.ensureInitialized();

    WindowOptions windowOptions = const WindowOptions(
      size: Size(1200, 800),
      // 新增：设置最小窗口尺寸为 400x400
      minimumSize: Size(400, 400),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      // 核心：隐藏原生标题栏，但保留内容绘制到标题栏区域的能力
      titleBarStyle: .hidden,
    );

    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.setMinimumSize(const Size(400, 400));
      await windowManager.show();
      await windowManager.focus();
    });
  }

  // 在 runApp 之前添加拦截逻辑
  FlutterError.onError = (FlutterErrorDetails details) {
    // 判断错误信息中是否包含 'overflowed' 关键字
    bool isOverflowError = details.exceptionAsString().contains('overflowed');

    if (isOverflowError) {
      // 如果是溢出错误，直接返回，不执行默认的打印逻辑
      return;
    }

    // 其他错误则调用默认处理（仍然打印到控制台）
    FlutterError.presentError(details);
  };

  // 自定义错误界面
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return CustomErrorWidget(errorMessage: details.exception.toString());
  };

  // 初始化 JobManager （全局单例）
  final jobManager = JobManager();

  runApp(
    MultiProvider(
      providers: [
        // 1. 基础服务
        Provider<JobManager>.value(value: jobManager),

        // 2. 全局状态管理
        ChangeNotifierProvider(create: (_) => SourceProvider()),
        ChangeNotifierProvider(create: (_) => TestCasesProvider()),
        ChangeNotifierProvider(
          create: (_) => RunnerProfileProvider()..loadFromFile(),
        ),

        // 创建依赖关系，当 settings 更新时可以触发 runConfig 的更新
        ChangeNotifierProxyProvider<RunnerProfileProvider, RunConfigProvider>(
          create: (context) => RunConfigProvider(
            Provider.of<RunnerProfileProvider>(context, listen: false),
            Provider.of<JobManager>(context, listen: false),
          ),
          update: (context, settings, runConfig) {
            return runConfig!..updateDependency(settings);
          },
        ),

        ChangeNotifierProvider(
          create: (_) => JudgeExecutionProvider(jobManager),
        ),
        ChangeNotifierProvider(create: (_) => ThemeModeController(.light)),
        ChangeNotifierProvider(
          create: (_) => BankConfigProvider()..loadFromFile(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final seedColor = Colors.purple;

    final ColorScheme lightColorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: .light,
    );
    final ColorScheme darkColorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: .dark,
    );

    final botToastBuilder = BotToastInit();
    return Selector<ThemeModeController, ThemeMode>(
      selector: (_, p) => p.mode,
      builder: (_, mode, _) => MaterialApp(
        navigatorKey: navigatorKey,
        localizationsDelegates: [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,

        debugShowCheckedModeBanner: false,
        // debugShowMaterialGrid: true,
        title: 'Clear Judge App',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: lightColorScheme,
          scaffoldBackgroundColor: lightColorScheme.surfaceContainerLowest,
          extensions: const [JudgeResultColors()],
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: darkColorScheme,
          scaffoldBackgroundColor: darkColorScheme.surfaceContainerLowest,
          extensions: const [JudgeResultColors()],
        ),
        themeMode: mode,
        // 核心架构：使用 builder 在 Navigator 外层包裹 Shell
        builder: (context, child) {
          child = botToastBuilder(context, child);
          child = AppShell(navigator: child);
          child = _globalEscapeHotkeyWrap(child);
          return child;
        },
        navigatorObservers: [BotToastNavigatorObserver()],
        // 这里的 home 实际上是 Navigator 栈底的页面
        home: const MainScaffold(),
      ),
    );
  }
}

Widget _globalEscapeHotkeyWrap(Widget content) {
  return Shortcuts(
    shortcuts: const {SingleActivator(LogicalKeyboardKey.escape): _PopIntent()},
    child: Actions(
      actions: {
        _PopIntent: CallbackAction<_PopIntent>(
          onInvoke: (intent) {
            final navigator = navigatorKey.currentState;
            if (navigator != null && navigator.canPop()) {
              navigator.pop();
            }
            return null;
          },
        ),
      },
      child: content,
    ),
  );
}

class _PopIntent extends Intent {
  const _PopIntent();
}
