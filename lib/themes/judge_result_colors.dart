import 'package:flutter/material.dart';

@immutable
class JudgeResultColors extends ThemeExtension<JudgeResultColors> {
  final Color accepted;
  final Color wrongAnswer;
  final Color timeLimitExceeded;
  final Color memoryLimitExceeded;
  final Color runtimeError;
  final Color compilationError;
  final Color running;
  final Color internalError;

  const JudgeResultColors({
    this.accepted = const Color(0xFF388E3C),
    this.wrongAnswer = const Color(0xFFD32F2F),
    this.timeLimitExceeded = const Color(0xFFEF6C00),
    this.memoryLimitExceeded = const Color(0xFFD84315),
    this.runtimeError = const Color(0xFF7B1FA2),
    this.compilationError = const Color(0xFF455A64),
    this.running = const Color(0xFF1976D2),
    this.internalError = const Color(0xDD000000),
  });

  @override
  ThemeExtension<JudgeResultColors> copyWith({
    Color? accepted,
    Color? wrongAnswer,
    Color? timeLimitExceeded,
    Color? memoryLimitExceeded,
    Color? runtimeError,
    Color? compilationError,
    Color? running,
    Color? internalError,
  }) {
    return JudgeResultColors(
      accepted: accepted ?? this.accepted,
      wrongAnswer: wrongAnswer ?? this.wrongAnswer,
      timeLimitExceeded: timeLimitExceeded ?? this.timeLimitExceeded,
      memoryLimitExceeded: memoryLimitExceeded ?? this.memoryLimitExceeded,
      runtimeError: runtimeError ?? this.runtimeError,
      compilationError: compilationError ?? this.compilationError,
      running: running ?? this.running,
      internalError: internalError ?? this.internalError,
    );
  }

  @override
  ThemeExtension<JudgeResultColors> lerp(
    covariant ThemeExtension<JudgeResultColors>? other,
    double t,
  ) {
    if (other is! JudgeResultColors) return this;
    return JudgeResultColors(
      accepted: Color.lerp(accepted, other.accepted, t)!,
      wrongAnswer: Color.lerp(wrongAnswer, other.wrongAnswer, t)!,
      timeLimitExceeded: Color.lerp(
        timeLimitExceeded,
        other.timeLimitExceeded,
        t,
      )!,
      memoryLimitExceeded: Color.lerp(
        memoryLimitExceeded,
        other.memoryLimitExceeded,
        t,
      )!,
      runtimeError: Color.lerp(runtimeError, other.runtimeError, t)!,
      compilationError: Color.lerp(
        compilationError,
        other.compilationError,
        t,
      )!,
      running: Color.lerp(running, other.running, t)!,
      internalError: Color.lerp(internalError, other.internalError, t)!,
    );
  }
}
