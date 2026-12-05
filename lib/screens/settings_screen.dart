import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/brand.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/surfaces.dart';
import '../data/app_state.dart';
import '../data/seed_data.dart';
import '../models/models.dart';
import 'auth_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _export(AppState state, BuildContext context) async {
    final strings = Strings.of(context);
    final payload = jsonEncode({
      'application': 'HARVESTIQ',
      'exportedAt': DateTime.now().toIso8601String(),
      'plots': state.plots.map((plot) => plot.toJson()).toList(),
      'calculations': state.calculations.map((calculation) => calculation.toJson()).toList(),
      'applications': state.applications.map((record) => record.toJson()).toList(),
      'seasons': state.seasons.map((season) => season.toJson()).toList(),
      'products': state.products.map((product) => product.toJson()).toList(),
      'crops': state.crops.map((crop) => crop.toJson()).toList(),
    });
    await SharePlus.instance.share(
      ShareParams(
        text: payload,
        subject: 'HARVESTIQ data export',
      ),
    );
    if (context.mounted) ToastNotification.show(context, strings.t('settings.export'));
  }

  Future<void> _editProfile(BuildContext context) async {
    final strings = Strings.of(context);
    final state = context.read<AppState>();
    final nameController = TextEditingController(text: state.user?.name ?? '');
    final emailController = TextEditingController(text: state.user?.email ?? '');
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.t('settings.account')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: AppInputs.text,
              decoration: InputDecoration(labelText: strings.t('auth.name')),
            ),
            const SizedBox(height: AppSpace.md),
            TextField(
              controller: emailController,
              style: AppInputs.text,
              decoration: InputDecoration(labelText: strings.t('auth.email')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.t('common.cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              await state.updateProfile(
                name: nameController.text,
                email: emailController.text,
              );
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            },
            child: Text(strings.t('common.save')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final settings = state.settings;

    return Scaffold(
      appBar: AppBar(title: Text(strings.t('settings.title'))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          Text(strings.t('settings.area'), style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            children: [
              for (final unit in AreaUnit.values)
                ChoiceChip(
                  label: Text(UnitLabels.areaLong[unit]!),
                  selected: settings.areaUnit == unit,
                  onSelected: (_) => state.updateSettings(settings.copyWith(areaUnit: unit)),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          Text(strings.t('settings.weight'), style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            children: [
              for (final unit in WeightUnit.values)
                ChoiceChip(
                  label: Text(UnitLabels.weight[unit]!),
                  selected: settings.weightUnit == unit,
                  onSelected: (_) => state.updateSettings(settings.copyWith(weightUnit: unit)),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          Text(strings.t('settings.currency'), style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final currency in Currency.values)
                ChoiceChip(
                  label: Text(UnitLabels.currencySymbol[currency]!),
                  selected: settings.currency == currency,
                  onSelected: (_) => state.updateSettings(settings.copyWith(currency: currency)),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          Text(strings.t('settings.language'), style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            children: [
              ChoiceChip(
                label: const Text('English'),
                selected: settings.language == 'en',
                onSelected: (_) => state.updateSettings(settings.copyWith(language: 'en')),
              ),
              ChoiceChip(
                label: const Text('Kinyarwanda'),
                selected: settings.language == 'rw',
                onSelected: (_) => state.updateSettings(settings.copyWith(language: 'rw')),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            strings.t('settings.language.note'),
            style: theme.textTheme.labelSmall?.copyWith(color: AppColors.secondary),
          ),
          const SizedBox(height: AppSpace.lg),
          Text(strings.t('settings.textSize'), style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            children: [
              (1.0, 'settings.textSize.standard'),
              (1.15, 'settings.textSize.large'),
              (1.3, 'settings.textSize.veryLarge'),
            ].map((option) {
              return ChoiceChip(
                label: Text(strings.t(option.$2)),
                selected: (settings.textScale - option.$1).abs() < 0.01,
                onSelected: (_) =>
                    state.updateSettings(settings.copyWith(textScale: option.$1)),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpace.xl),
          Text(strings.t('settings.sync'), style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpace.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      state.cloudAvailable ? Icons.cloud_done_rounded : Icons.smartphone_rounded,
                      color: AppColors.forest,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Text(
                        strings.t(
                          state.cloudAvailable ? 'settings.sync.cloud' : 'settings.sync.local',
                        ),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  state.pendingOperationCount == 0
                      ? strings.t('settings.sync.none')
                      : strings.tf('settings.sync.pending', {'count': '${state.pendingOperationCount}'}),
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                ),
                if (state.cloudAvailable && !state.cloudSignedIn) ...[
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    strings.t('settings.sync.cloudReady'),
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                  ),
                ],
                if (!state.cloudAvailable && state.cloudDiagnostic.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    state.cloudDiagnostic,
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                  ),
                ],
                if (state.syncMessage.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    state.syncMessage,
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.tertiary),
                  ),
                ],
                const SizedBox(height: AppSpace.md),
                SecondaryButton(
                  label: strings.t('settings.sync.action'),
                  icon: Icons.sync_rounded,
                  onPressed: () => state.syncNow(),
                ),
                if (state.cloudSignedIn) ...[
                  const SizedBox(height: AppSpace.sm),
                  SecondaryButton(
                    label: strings.t('settings.sync.migrate'),
                    icon: Icons.cloud_upload_outlined,
                    onPressed: () async {
                      final completed = await state.migrateToCloud();
                      if (!context.mounted) return;
                      ToastNotification.show(
                        context,
                        completed
                            ? strings.t('settings.sync.migrated')
                            : state.migrationMessage,
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Text(strings.t('settings.account'), style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpace.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KeyValueRow(label: strings.t('auth.name'), value: state.user?.name ?? '-'),
                KeyValueRow(label: strings.t('auth.email'), value: state.user?.email ?? '-'),
                KeyValueRow(
                  label: strings.t('settings.account'),
                  value: switch (state.user?.mode) {
                    SessionMode.demo => strings.t('common.demoBadge'),
                    SessionMode.localAccount => strings.t('settings.account.local'),
                    SessionMode.cloudAccount => strings.t('settings.account.cloud'),
                    _ => strings.t('more.guest'),
                  },
                ),
                const SizedBox(height: AppSpace.md),
                SecondaryButton(
                  label: strings.t('common.edit'),
                  icon: Icons.edit_outlined,
                  onPressed: () => _editProfile(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Text(strings.t('settings.export'), style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpace.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.t('settings.export.body'),
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                ),
                const SizedBox(height: AppSpace.md),
                SecondaryButton(
                  label: strings.t('settings.export'),
                  icon: Icons.ios_share_rounded,
                  onPressed: () => _export(state, context),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Callout(message: strings.t('settings.privacy.body'), tone: CalloutTone.neutral),
          const SizedBox(height: AppSpace.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BrandLogo(size: 30, showBackground: false),
                const SizedBox(height: AppSpace.sm),
                Text(strings.t('app.tagline'), style: theme.textTheme.bodySmall),
                const SizedBox(height: AppSpace.sm),
                Text(
                  strings.t('settings.about.body'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.secondary),
                ),
              ],
            ),
          ),
          if (state.user?.id == demoOwnerId) ...[
            const SizedBox(height: AppSpace.lg),
            SecondaryButton(
              label: strings.t('settings.resetDemo'),
              icon: Icons.restart_alt_rounded,
              onPressed: () async {
                final confirmed = await showConfirmDialog(
                  context: context,
                  title: strings.t('settings.resetDemo'),
                  body: strings.t('common.demoHint'),
                  confirmLabel: strings.t('common.reset'),
                  destructive: true,
                );
                if (confirmed && context.mounted) await state.resetDemoData();
              },
            ),
          ],
          const SizedBox(height: AppSpace.lg),
          PrimaryButton(
            label: strings.t('auth.signOut'),
            icon: Icons.logout_rounded,
            onPressed: () async {
              await state.signOut();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AuthScreen()),
                (route) => false,
              );
            },
          ),
          const SizedBox(height: AppSpace.md),
          TextButton(
            onPressed: () async {
              final confirmed = await showConfirmDialog(
                context: context,
                title: strings.t('settings.deleteAccount.title'),
                body: strings.t('settings.deleteAccount.body'),
                confirmLabel: strings.t('common.delete'),
                destructive: true,
              );
              if (!confirmed || !context.mounted) return;
              await state.deleteAccount();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AuthScreen()),
                (route) => false,
              );
            },
            child: Text(
              strings.t('settings.deleteAccount'),
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
          const SizedBox(height: AppSpace.xxl),
        ],
      ),
    );
  }
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final sections = [
      ('help.how.title', 'help.how.body', Icons.calculate_outlined),
      ('help.units.title', 'help.units.body', Icons.straighten_rounded),
      ('help.nutrients.title', 'help.nutrients.body', Icons.grain_rounded),
      ('help.bags.title', 'help.bags.body', Icons.shopping_bag_outlined),
      ('help.advice.title', 'help.advice.body', Icons.health_and_safety_outlined),
      ('help.data.title', 'help.data.body', Icons.science_outlined),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(strings.t('help.title'))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          for (final section in sections)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.md),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(section.$3, color: AppColors.forest, size: 20),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(child: Text(strings.t(section.$1), style: theme.textTheme.titleSmall)),
                      ],
                    ),
                    const SizedBox(height: AppSpace.sm),
                    Text(
                      strings.t(section.$2),
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
                    ),
                  ],
                ),
              ),
            ),
          Callout(message: strings.t('settings.about.body'), tone: CalloutTone.earth),
        ],
      ),
    );
  }
}
