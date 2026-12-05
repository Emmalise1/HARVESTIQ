import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/surfaces.dart';
import '../data/app_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final entries = [
      ...state.upcomingEntries,
      ...state.overdueEntries,
    ];
    final reminders = entries.where((entry) => entry.reminderEnabled).toList();

    return Scaffold(
      appBar: AppBar(title: Text(strings.t('notifications.title'))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          AppCard(
            color: AppColors.cream,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.notifications_active_rounded,
                        color: AppColors.forest, size: 20),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Text(
                        strings.t('schedule.reminders.title'),
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    Switch(
                      value: state.settings.remindersEnabled,
                      onChanged: (value) => state.updateSettings(
                        state.settings.copyWith(remindersEnabled: value),
                      ),
                    ),
                  ],
                ),
                Text(
                  strings.t('notifications.permission.body'),
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          if (reminders.isEmpty)
            EmptyState(
              title: strings.t('notifications.empty.title'),
              body: strings.t('notifications.empty.body'),
              icon: Icons.notifications_none_rounded,
            )
          else ...[
            for (final entry in reminders)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.md),
                child: AppCard(
                  child: Row(
                    children: [
                      Icon(
                        entry.overdue
                            ? Icons.notification_important_rounded
                            : Icons.notifications_rounded,
                        color: entry.overdue ? AppColors.warning : AppColors.leaf,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${entry.plotName} · ${entry.productName}',
                              style: theme.textTheme.titleSmall,
                            ),
                            Text(
                              '${strings.tf('schedule.reminders.upcoming', {'date': Formatters.dayMonth(entry.date)})} · ${entry.stageName}',
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: AppColors.secondary),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => state.toggleEntryReminder(entry.id),
                        icon: Icon(
                          entry.reminderEnabled
                              ? Icons.toggle_on_rounded
                              : Icons.toggle_off_rounded,
                          color: entry.reminderEnabled ? AppColors.leaf : AppColors.tertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: AppSpace.lg),
          Callout(message: strings.t('schedule.reminders.note'), tone: CalloutTone.info),
        ],
      ),
    );
  }
}
