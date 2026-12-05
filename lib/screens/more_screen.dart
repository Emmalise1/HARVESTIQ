import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/brand.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/surfaces.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import 'calculation_history_screen.dart';
import 'library/crop_library_screen.dart';
import 'library/fertiliser_library_screen.dart';
import 'notifications_screen.dart';
import 'record_application_screen.dart';
import 'seasons_screen.dart';
import 'settings_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final user = state.user;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
          children: [
            Text(strings.t('more.title'), style: theme.textTheme.headlineMedium),
            const SizedBox(height: AppSpace.lg),
            AppCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.forest,
                    child: Text(
                      user?.initials ?? 'F',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Manrope',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.name ?? strings.t('more.guest'), style: theme.textTheme.titleMedium),
                        Text(
                          user?.email.isEmpty ?? true
                              ? strings.t('more.guest')
                              : user!.email,
                          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    label: user?.mode == SessionMode.demo
                        ? strings.t('common.demoBadge')
                        : user?.mode == SessionMode.cloudAccount
                            ? strings.t('settings.account.cloud')
                            : user?.mode == SessionMode.localAccount
                                ? strings.t('more.account')
                                : strings.t('more.guest'),
                    color: AppColors.forest,
                    background: AppColors.sage,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            Text(strings.t('more.library.section'), style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpace.sm),
            _MoreTile(
              icon: Icons.inventory_2_outlined,
              label: strings.t('library.fertiliser.title'),
              trailing: '${state.products.length}',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FertiliserLibraryScreen()),
              ),
            ),
            _MoreTile(
              icon: Icons.spa_rounded,
              label: strings.t('library.crop.title'),
              trailing: '${state.crops.length}',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CropLibraryScreen()),
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            Text(strings.t('more.records.section'), style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpace.sm),
            _MoreTile(
              icon: Icons.history_rounded,
              label: strings.t('history.title'),
              trailing: '${state.applications.length}',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              ),
            ),
            _MoreTile(
              icon: Icons.functions_rounded,
              label: strings.t('calc.history.title'),
              trailing: '${state.calculations.length}',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CalculationHistoryScreen()),
              ),
            ),
            _MoreTile(
              icon: Icons.bar_chart_rounded,
              label: strings.t('seasons.title'),
              trailing: '${state.seasons.length}',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SeasonsScreen()),
              ),
            ),
            _MoreTile(
              icon: Icons.notifications_none_rounded,
              label: strings.t('notifications.title'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            Text(strings.t('more.app.section'), style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpace.sm),
            _MoreTile(
              icon: Icons.tune_rounded,
              label: strings.t('settings.title'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
            _MoreTile(
              icon: Icons.help_outline_rounded,
              label: strings.t('help.title'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HelpScreen()),
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            AppCard(
              color: AppColors.cream,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandLogo(size: 30, showBackground: false),
                  const SizedBox(height: AppSpace.sm),
                  Text(strings.t('app.tagline'), style: theme.textTheme.bodySmall),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    strings.t('settings.about.body'),
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.md),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.divider),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              children: [
                Icon(icon, size: 21, color: AppColors.forest),
                const SizedBox(width: AppSpace.md),
                Expanded(child: Text(label, style: theme.textTheme.titleSmall)),
                if (trailing != null)
                  Text(
                    trailing!,
                    style: theme.textTheme.labelMedium?.copyWith(color: AppColors.secondary),
                  ),
                const SizedBox(width: AppSpace.sm),
                const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.tertiary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final records = state.applicationHistory;

    return Scaffold(
      appBar: AppBar(title: Text(strings.t('history.title'))),
      body: records.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: EmptyState(
                title: strings.t('history.empty.title'),
                body: strings.t('history.empty.body'),
                icon: Icons.history_rounded,
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpace.lg),
              itemCount: records.length,
              itemBuilder: (context, index) {
                final record = records[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.md),
                  child: AppCard(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => RecordApplicationEditorScreen(recordId: record.id),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const IconSurface(
                              icon: Icons.edit_note_rounded,
                              color: AppColors.leaf,
                              background: AppColors.limeSoft,
                              size: 40,
                            ),
                            const SizedBox(width: AppSpace.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${record.productName} ${record.productLabel}',
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  Text(
                                    '${record.plotName} · ${record.stageName}',
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(color: AppColors.secondary),
                                  ),
                                ],
                              ),
                            ),
                            if (record.isDemo) const DemoBadge(),
                          ],
                        ),
                        const SizedBox(height: AppSpace.md),
                        KeyValueRow(
                          label: strings.t('record.compare.recommended'),
                          value: Formatters.kilograms(
                            record.plannedKg,
                            unit: state.settings.weightUnit,
                          ),
                        ),
                        KeyValueRow(
                          label: strings.t('record.compare.actual'),
                          value: Formatters.kilograms(
                            record.actualKg,
                            unit: state.settings.weightUnit,
                          ),
                          emphasised: true,
                        ),
                        KeyValueRow(
                          label: strings.t('record.compare.difference'),
                          value:
                              '${record.differenceKg >= 0 ? '+' : ''}${Formatters.kilograms(record.differenceKg, unit: state.settings.weightUnit)}',
                        ),
                        if (record.edits.isNotEmpty) ...[
                          const SizedBox(height: AppSpace.sm),
                          Text(
                            '${strings.t('record.edit.history')}: ${record.edits.length}',
                            style: theme.textTheme.labelSmall?.copyWith(color: AppColors.warning),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class RecordApplicationEditorScreen extends StatelessWidget {
  const RecordApplicationEditorScreen({super.key, required this.recordId});

  final String recordId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final matches = state.applications.where((record) => record.id == recordId).toList();
    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const SizedBox.shrink(),
      );
    }
    return RecordApplicationScreen(existingRecord: matches.first);
  }
}
