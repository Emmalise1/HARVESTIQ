import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/brand.dart';
import '../core/widgets/surfaces.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import 'calculator/calculator_screen.dart';
import 'dashboard_screen.dart';
import 'record_application_screen.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _controller =
      TabController(length: 3, vsync: this, initialIndex: widget.initialTab);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.t('schedule.title')),
        bottom: TabBar(
          controller: _controller,
          tabs: [
            Tab(text: strings.t('schedule.tab.upcoming')),
            Tab(text: '${strings.t('schedule.tab.overdue')} (${state.overdueEntries.length})'),
            Tab(text: strings.t('schedule.tab.completed')),
          ],
        ),
      ),
      body: TabBarView(
        controller: _controller,
        children: [
          _EntryList(entries: state.upcomingEntries, kind: 'upcoming'),
          _EntryList(entries: state.overdueEntries, kind: 'overdue'),
          _EntryList(entries: state.completedEntries, kind: 'completed'),
        ],
      ),
    );
  }
}

class _EntryList extends StatelessWidget {
  const _EntryList({required this.entries, required this.kind});

  final List<ScheduleEntry> entries;
  final String kind;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
      children: [
        if (kind == 'upcoming') ...[
          AppCard(
            color: AppColors.cream,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      state.settings.remindersEnabled
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_off_rounded,
                      size: 20,
                      color: state.settings.remindersEnabled
                          ? AppColors.forest
                          : AppColors.tertiary,
                    ),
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
                  strings.t('schedule.reminders.note'),
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                ),
                if (!state.settings.remindersEnabled) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    strings.t('schedule.reminders.disabled'),
                    style: theme.textTheme.labelSmall?.copyWith(color: AppColors.warning),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
        ],
        if (entries.isEmpty)
          EmptyState(
            title: strings.t('schedule.empty.$kind.title'),
            body: strings.t('schedule.empty.$kind.body'),
            icon: kind == 'overdue'
                ? Icons.check_circle_outline_rounded
                : kind == 'completed'
                    ? Icons.task_alt_rounded
                    : Icons.event_available_rounded,
            actionLabel: kind == 'upcoming' ? strings.t('calc.title') : null,
            onAction: kind == 'upcoming'
                ? () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CalculatorScreen()),
                    )
                : null,
          )
        else
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.md),
              child: ScheduleCard(entry: entry, kind: kind),
            ),
      ],
    );
  }
}

class ScheduleCard extends StatefulWidget {
  const ScheduleCard({super.key, required this.entry, required this.kind});

  final ScheduleEntry entry;
  final String kind;

  @override
  State<ScheduleCard> createState() => _ScheduleCardState();
}

class _ScheduleCardState extends State<ScheduleCard> {
  bool _busy = false;

  Future<void> _reschedule(AppState state) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.entry.date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) return;
    await state.rescheduleEntry(widget.entry.id, picked);
    if (!mounted) return;
    ToastNotification.show(context, Strings.of(context).t('common.saved'));
  }

  Future<void> _markCompleted(AppState state) async {
    setState(() => _busy = true);
    await state.setScheduleStatus(widget.entry.id, ScheduleStatus.completed);
    if (!mounted) return;
    setState(() => _busy = false);
    ToastNotification.show(context, Strings.of(context).t('schedule.tab.completed'));
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final entry = widget.entry;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ApplicationScheduleItem(
            entry: entry,
            onRecord: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RecordApplicationScreen(scheduleEntry: entry),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          const Divider(),
          const SizedBox(height: AppSpace.sm),
          if (entry.method.isNotEmpty) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.agriculture_rounded, size: 16, color: AppColors.terracotta),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Text(entry.method, style: theme.textTheme.bodySmall),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
          ],
          if (entry.datesEstimated && entry.status == ScheduleStatus.planned) ...[
            Text(
              strings.t('schedule.estimated'),
              style: theme.textTheme.labelSmall?.copyWith(color: AppColors.warning),
            ),
            const SizedBox(height: AppSpace.sm),
          ],
          Row(
            children: [
              Expanded(
                child: entry.status == ScheduleStatus.completed
                    ? StatusBadge(
                        label: strings.t('schedule.tab.completed'),
                        color: AppColors.leaf,
                        background: AppColors.limeSoft,
                        icon: Icons.check_rounded,
                      )
                    : OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                        onPressed: _busy ? null : () => _markCompleted(state),
                        icon: const Icon(Icons.check_rounded, size: 17),
                        label: Text(strings.t('schedule.mark')),
                      ),
              ),
              const SizedBox(width: AppSpace.sm),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: () => _reschedule(state),
                icon: const Icon(Icons.event_rounded, size: 17),
                label: Text(strings.t('schedule.reschedule')),
              ),
              const SizedBox(width: AppSpace.sm),
              IconButton(
                tooltip: strings.t('schedule.reminders.title'),
                onPressed: () => state.toggleEntryReminder(entry.id),
                icon: Icon(
                  entry.reminderEnabled
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_none_rounded,
                  size: 20,
                  color: entry.reminderEnabled ? AppColors.forest : AppColors.tertiary,
                ),
              ),
            ],
          ),
          if (state.settings.remindersEnabled && entry.reminderEnabled) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              strings.tf('schedule.reminders.upcoming', {
                'date': Formatters.dayMonth(entry.date),
              }),
              style: theme.textTheme.labelSmall?.copyWith(color: AppColors.leaf),
            ),
          ],
        ],
      ),
    );
  }
}
