import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class NutrientCoverageChart extends StatelessWidget {
  const NutrientCoverageChart({super.key, required this.rows});

  final List<CoverageRowData> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final row in rows) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(row.label, style: theme.textTheme.titleSmall),
                    const SizedBox(width: AppSpace.sm),
                    if (row.deficit)
                      _Tag(label: row.deficitLabel, color: AppColors.danger, background: AppColors.dangerSoft)
                    else if (row.oversupply)
                      _Tag(label: row.overLabel, color: AppColors.warning, background: AppColors.warningSoft)
                    else
                      _Tag(label: row.coveredLabel, color: AppColors.leaf, background: AppColors.limeSoft),
                    const Spacer(),
                    Text(
                      '${row.suppliedLabel} / ${row.targetLabel}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.secondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.sm),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final scale = row.scaleMax <= 0 ? 1.0 : row.scaleMax;
                    final supplyWidth = (row.supplied / scale) * constraints.maxWidth;
                    final targetOffset = (row.target / scale) * constraints.maxWidth;
                    return Stack(
                      children: [
                        Container(
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppColors.cream,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 420),
                          curve: Curves.easeOutCubic,
                          width: supplyWidth.clamp(0, constraints.maxWidth),
                          height: 14,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.leaf, AppColors.leafDark],
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                        Positioned(
                          left: targetOffset.clamp(0, constraints.maxWidth - 2),
                          top: -3,
                          child: Container(
                            width: 2,
                            height: 20,
                            decoration: BoxDecoration(
                              color: AppColors.forest,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  '${row.targetLabel} target marker shown as a vertical line',
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class CoverageRowData {
  const CoverageRowData({
    required this.label,
    required this.target,
    required this.supplied,
    required this.targetLabel,
    required this.suppliedLabel,
    required this.deficitLabel,
    required this.overLabel,
    required this.coveredLabel,
    required this.deficit,
    required this.oversupply,
    required this.scaleMax,
  });

  final String label;
  final double target;
  final double supplied;
  final String targetLabel;
  final String suppliedLabel;
  final String deficitLabel;
  final String overLabel;
  final String coveredLabel;
  final bool deficit;
  final bool oversupply;
  final double scaleMax;
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color, required this.background});

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class GroupedBarChart extends StatelessWidget {
  const GroupedBarChart({
    super.key,
    required this.series,
    required this.legend,
  });

  final List<BarGroup> series;
  final List<ChartLegendItem> legend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final max = series.fold<double>(0, (current, group) {
      final groupMax = group.values.fold<double>(0, (sum, value) => value > sum ? value : sum);
      return groupMax > current ? groupMax : current;
    });
    final safeMax = max <= 0 ? 1.0 : max;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 170,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final group in series)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var index = 0; index < group.values.length; index++)
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 3),
                                  child: Tooltip(
                                    message: group.labels[index],
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 420),
                                      width: 16,
                                      height: 6 + (group.values[index] / safeMax) * 110,
                                      decoration: BoxDecoration(
                                        color: legend[index % legend.length].color,
                                        borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(5),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpace.sm),
                        Text(
                          group.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Wrap(
          spacing: AppSpace.lg,
          runSpacing: AppSpace.sm,
          children: [
            for (final item in legend)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: item.color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: AppSpace.xs),
                  Text(item.label, style: theme.textTheme.labelSmall),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class BarGroup {
  const BarGroup({required this.title, required this.values, required this.labels});

  final String title;
  final List<double> values;
  final List<String> labels;
}

class ChartLegendItem {
  const ChartLegendItem({required this.label, required this.color});

  final String label;
  final Color color;
}

class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.values,
    required this.labels,
    this.color = AppColors.leaf,
    this.height = 140,
  });

  final List<double> values;
  final List<String> labels;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (values.length < 2) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'Two or more records are needed to show a trend.',
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
          ),
        ),
      );
    }
    final max = values.fold<double>(0, (current, value) => value > current ? value : current);
    final safeMax = max <= 0 ? 1.0 : max;
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var index = 0; index < values.length; index++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Tooltip(
                          message: '${labels[index]}: ${values[index].toStringAsFixed(0)}',
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 420),
                            width: double.infinity,
                            height: 8 + (values[index] / safeMax) * 90,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [color, color.withValues(alpha: 0.55)],
                              ),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                    Text(
                      labels[index],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
