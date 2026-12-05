import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/brand.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/surfaces.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import '../services/report_service.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, required this.calculation});

  final CalculationRecord calculation;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  bool _exporting = false;

  Future<void> _exportPdf(AppState state) async {
    final strings = Strings.of(context);
    setState(() => _exporting = true);
    try {
      final bytes = await ReportService.buildCalculationPdf(
        record: widget.calculation,
        farmerName: state.user?.name ?? 'Farmer',
        schedule: state.scheduleForCalculation(widget.calculation.id),
        currencyLabel:
            UnitLabels.currencySymbol[widget.calculation.currency] ?? '',
        plotAreaLabel: Formatters.hectares(widget.calculation.areaHectares),
        soilLabel: widget.calculation.soilType,
        targetsHeading: strings.t('results.targets'),
        productsHeading: strings.t('results.products'),
        costsHeading: strings.t('report.costs'),
        scheduleHeading: strings.t('report.schedule'),
        assumptionsHeading: strings.t('report.assumptions'),
        sourcesHeading: strings.t('report.sources'),
        warningsHeading: strings.t('report.warnings'),
        reportTitle: strings.t('report.title'),
        preparedFor: strings.t('report.farmer'),
        weightUnit: state.settings.weightUnit,
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              mimeType: 'application/pdf',
              name:
                  'HARVESTIQ-${widget.calculation.cropName.replaceAll(' ', '-')}.pdf',
            ),
          ],
          subject: 'HARVESTIQ report',
        ),
      );
      if (mounted) ToastNotification.show(context, strings.t('report.saved'));
    } catch (error) {
      if (mounted) {
        ToastNotification.show(
          context,
          strings.t('report.saveFailed'),
          success: false,
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _shareText(AppState state, Strings strings) async {
    final buffer = StringBuffer()
      ..writeln('HARVESTIQ - ${strings.t('report.title')}')
      ..writeln(
        strings
            .t('report.generated')
            .replaceAll('{date}', Formatters.date(DateTime.now())),
      )
      ..writeln()
      ..writeln('${strings.t('report.plot')}: ${widget.calculation.plotName}')
      ..writeln(
        '${strings.t('calc.review.crop')}: ${widget.calculation.cropName}',
      )
      ..writeln('${strings.t('plots.area')}: ${widget.calculation.areaLabel}')
      ..writeln()
      ..writeln(strings.t('results.targets'));
    for (final balance in widget.calculation.balances) {
      buffer.writeln(
        '${UnitLabels.nutrientLong[balance.kind]}: ${balance.targetKg.toStringAsFixed(1)} kg target, '
        '${balance.suppliedKg.toStringAsFixed(1)} kg planned supply',
      );
    }
    buffer.writeln();
    buffer.writeln(strings.t('results.products'));
    for (final line in widget.calculation.lines) {
      buffer.writeln(
        '${line.name} ${line.label}: ${line.quantityRequiredKg.toStringAsFixed(2)} kg, '
        '${line.bagsToBuy} bags, ${Formatters.currency(line.cost, line.currency)}',
      );
    }
    buffer
      ..writeln()
      ..writeln(
        '${strings.t('results.total')}: ${Formatters.costTotals(widget.calculation.lines, widget.calculation.currency)}',
      );
    await SharePlus.instance.share(
      ShareParams(text: buffer.toString(), subject: 'HARVESTIQ report'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final record = widget.calculation;
    final schedule = state.scheduleForCalculation(record.id);

    return Scaffold(
      appBar: AppBar(title: Text(strings.t('report.title'))),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(AppSpace.lg),
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpace.xl),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.divider),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const BrandLogo(size: 34, showBackground: false),
                      const Spacer(),
                      Text(
                        strings.tf('report.generated', {
                          'date': Formatters.date(DateTime.now()),
                        }),
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.lg),
                  Text(
                    strings.t('report.title'),
                    style: theme.textTheme.headlineSmall,
                  ),
                  const Divider(height: AppSpace.xxl),
                  _ReportSection(
                    title: strings.t('report.farmer'),
                    strings: strings,
                    rows: [
                      (strings.t('auth.name'), state.user?.name ?? '-'),
                      (strings.t('report.plot'), record.plotName),
                      (strings.t('calc.review.crop'), record.cropName),
                      (
                        strings.t('plots.area'),
                        '${record.areaLabel} (${Formatters.hectares(record.areaHectares)})',
                      ),
                      (strings.t('plots.soil'), record.soilType),
                      (
                        strings.t('common.created'),
                        Formatters.date(record.createdAt),
                      ),
                    ],
                  ),
                  _ReportSection(
                    title: strings.t('report.targets'),
                    strings: strings,
                    rows: [
                      for (final balance in record.balances)
                        (
                          UnitLabels.nutrientLong[balance.kind] ?? '',
                          '${balance.targetKg.toStringAsFixed(1)} kg target, '
                              '${balance.suppliedKg.toStringAsFixed(1)} kg planned supply',
                        ),
                    ],
                  ),
                  _ReportSection(
                    title: strings.t('report.requirements'),
                    strings: strings,
                    rows: [
                      for (final line in record.lines)
                        (
                          '${line.name} ${line.label}',
                          '${Formatters.kilograms(line.quantityRequiredKg, unit: state.settings.weightUnit)} · '
                              '${line.bagsToBuy} × ${line.bagSizeKg.toStringAsFixed(0)} kg · '
                              '${line.hasPrice ? Formatters.currency(line.cost, line.currency) : strings.t('library.product.noPrice')}',
                        ),
                      (strings.t('results.bags'), '${record.totalBags}'),
                      (
                        strings.t('results.total'),
                        Formatters.costTotals(record.lines, record.currency),
                      ),
                    ],
                  ),
                  if (schedule.isNotEmpty)
                    _ReportSection(
                      title: strings.t('report.schedule'),
                      strings: strings,
                      rows: [
                        for (final entry in schedule)
                          (
                            '${Formatters.date(entry.date)} · ${entry.stageName}',
                            '${entry.productName} ${entry.productLabel} · ${Formatters.kilograms(entry.quantityKg, unit: state.settings.weightUnit)}',
                          ),
                      ],
                    ),
                  _ReportSection(
                    title: strings.t('report.sources'),
                    strings: strings,
                    rows: [
                      (strings.t('library.crop.source'), record.sourceLabel),
                      (
                        strings.t('library.product.pricing'),
                        UnitLabels.provenance[record.provenance] ?? '',
                      ),
                    ],
                  ),
                  _ReportSection(
                    title: strings.t('report.warnings'),
                    strings: strings,
                    notes: [...record.warnings, strings.t('help.advice.body')],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            PrimaryButton(
              label: strings.t('report.export'),
              icon: Icons.picture_as_pdf_outlined,
              loading: _exporting,
              onPressed: () => _exportPdf(state),
            ),
            const SizedBox(height: AppSpace.md),
            SecondaryButton(
              label: strings.t('report.shareText'),
              icon: Icons.ios_share_rounded,
              onPressed: () => _shareText(state, strings),
            ),
            const SizedBox(height: AppSpace.xl),
          ],
        ),
      ),
    );
  }
}

class _ReportSection extends StatelessWidget {
  const _ReportSection({
    required this.title,
    required this.strings,
    this.rows = const [],
    this.notes,
  });

  final String title;
  final Strings strings;
  final List<(String, String)> rows;
  final List<String>? notes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.leaf,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          for (final entry in rows)
            KeyValueRow(label: entry.$1, value: entry.$2),
          for (final note in notes ?? const <String>[])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 14,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: Text(note, style: theme.textTheme.bodySmall)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
