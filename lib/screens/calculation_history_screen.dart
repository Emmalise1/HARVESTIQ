import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/surfaces.dart';
import '../data/app_state.dart';
import 'dashboard_screen.dart';

class CalculationHistoryScreen extends StatelessWidget {
  const CalculationHistoryScreen({super.key});

  Future<void> _delete(BuildContext context, String id) async {
    final strings = Strings.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: strings.t('calc.delete.title'),
      body: strings.t('calc.delete.body'),
      confirmLabel: strings.t('common.delete'),
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<AppState>().deleteCalculation(id);
    if (!context.mounted) return;
    ToastNotification.show(context, strings.t('common.delete'));
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final calculations = state.recentCalculations;

    return Scaffold(
      appBar: AppBar(title: Text(strings.t('calc.history.title'))),
      body: SafeArea(
        bottom: false,
        child: calculations.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(AppSpace.lg),
                child: EmptyState(
                  title: strings.t('calc.history.empty.title'),
                  body: strings.t('calc.history.empty.body'),
                  icon: Icons.history_rounded,
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.lg,
                  AppSpace.lg,
                  AppSpace.lg,
                  AppSpace.xxl,
                ),
                children: [
                  Text(
                    strings.t('calc.history.subtitle'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  for (final calculation in calculations)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.md),
                      child: CalculationTile(
                        calculation: calculation,
                        onDelete: () => _delete(context, calculation.id),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
