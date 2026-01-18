import 'package:clear_judge/pages/diff/diff_page.dart';
import 'package:clear_judge/pages/run/widgets/case_monitor_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/judge_execution_provider.dart';

class ResultMatrixSliver extends StatelessWidget {
  const ResultMatrixSliver({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<JudgeExecutionProvider>(
      builder: (context, provider, child) {
        final items = provider.items;

        if (items.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: Container(
              alignment: Alignment.center,
              child: const Text("Waiting for run..."),
            ),
          );
        }

        return SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 230,
            childAspectRatio: 1.5,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          delegate: SliverChildBuilderDelegate((context, index) {
            final item = items[index];
            return CaseMonitorCard(
              name: item.testCase.name,
              status: item.status,
              timeUsed: item.timeUsed,
              memoryUsedBytes: item.memoryUsedBytes,
              errorMessage: item.errorMessage ?? item.diff?.toString(),
              // TODO: 实现 Diff 界面后这里只显示简报
              onTap: (item.diff != null)
                  ? () {
                      print(item.diff); // TODO: 真正实现查看 Diff 界面
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => DiffPage(
                            testCase: item.testCase,
                            diffResult: item.diff,
                          ),
                        ),
                      );
                    }
                  : null,
            );
          }, childCount: items.length),
        );
      },
    );
  }
}
