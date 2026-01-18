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
              errorMessage: item.errorMessage,
              onTap: (item.diff != null || item.errorMessage != null)
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => DiffPage(
                            testCase: item.testCase,
                            diffResult: item.diff,
                            errorMessage: item.errorMessage,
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
