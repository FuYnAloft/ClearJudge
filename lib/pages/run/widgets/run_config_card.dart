import 'package:clear_judge/widgets/control_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/run_config_provider.dart';
import 'runner_config_form.dart';

class RunConfigCard extends StatelessWidget {
  const RunConfigCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ControlCard(
      title: 'Runner Config',
      icon: Icons.tune,
      footer: ConcurrencySlider(),
      child: RunnerConfigForm(),
    );
  }
}

class ConcurrencySlider extends StatelessWidget {
  const ConcurrencySlider({super.key});

  @override
  Widget build(BuildContext context) {
    final concurrency = context.select<RunConfigProvider, int>(
      (p) => p.concurrencyLimit,
    );

    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const .symmetric(horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.speed_rounded, size: 16),
          Text(" CONCURRENCY", style: textTheme.labelMedium),
          Expanded(
            child: Slider(
              value: concurrency.toDouble(),
              min: 1,
              max: 16,
              divisions: 15,
              label: "$concurrency",
              onChanged: (value) {
                context.read<RunConfigProvider>().updateConcurrencyLimit(
                  value.toInt(),
                );
              },
            ),
          ),
          SizedBox(
            width: 18,
            child: Align(
              alignment: .centerRight,
              child: Text(
                concurrency.toString(),
                style: textTheme.labelLarge?.copyWith(fontWeight: .bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
