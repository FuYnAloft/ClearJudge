import 'package:flutter/material.dart';

/// 一个简单的包装器，确保异步函数在结束前不会被再次触发
VoidCallback? guardAsync(Future<void> Function()? action) {
  if (action == null) return null;
  bool isBusy = false;

  return () async {
    if (isBusy) return;
    isBusy = true;
    try {
      await action();
    } finally {
      isBusy = false;
    }
  };
}
