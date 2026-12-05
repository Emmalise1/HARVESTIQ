import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/utils/formatters.dart';
import '../models/models.dart';

class ReportService {
  static Future<Uint8List> buildCalculationPdf({
    required CalculationRecord record,
    required String farmerName,
    required List<ScheduleEntry> schedule,
    required String currencyLabel,
    required String plotAreaLabel,
    required String soilLabel,
    required String targetsHeading,
    required String productsHeading,
    required String costsHeading,
    required String scheduleHeading,
    required String assumptionsHeading,
    required String sourcesHeading,
    required String warningsHeading,
    required String reportTitle,
    required String preparedFor,
    required WeightUnit weightUnit,
  }) async {
    final document = pw.Document();
    final green = PdfColor.fromHex('#153D2E');
    final leaf = PdfColor.fromHex('#2F7D4A');
    final ivory = PdfColor.fromHex('#F8F6EF');
    final charcoal = PdfColor.fromHex('#252D28');
    final muted = PdfColor.fromHex('#6B7A70');

    String weight(double kilograms) => weightUnit == WeightUnit.pounds
        ? '${(kilograms * 2.2046226218).toStringAsFixed(1)} lb'
        : '${kilograms.toStringAsFixed(2)} kg';

    String totalsText() {
      final totals = <Currency, double>{};
      for (final line in record.lines) {
        if (!line.hasPrice) continue;
        totals[line.currency] = (totals[line.currency] ?? 0) + line.cost;
      }
      if (totals.isEmpty) return '$currencyLabel 0';
      return totals.entries
          .map((entry) {
            final symbol =
                UnitLabels.currencySymbol[entry.key] ??
                entry.key.name.toUpperCase();
            return '$symbol ${entry.value.toStringAsFixed(0)}';
          })
          .join(' + ');
    }

    pw.Widget sectionTitle(String title) {
      return pw.Padding(
        padding: const pw.EdgeInsets.only(top: 16, bottom: 6),
        child: pw.Text(
          title.toUpperCase(),
          style: pw.TextStyle(
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 1.2,
            color: leaf,
          ),
        ),
      );
    }

    pw.Widget row(String label, String value, {bool strong = false}) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Text(
                label,
                style: pw.TextStyle(fontSize: 9.5, color: muted),
              ),
            ),
            pw.SizedBox(width: 12),
            pw.Expanded(
              child: pw.Text(
                value,
                textAlign: pw.TextAlign.right,
                style: pw.TextStyle(
                  fontSize: 9.5,
                  color: charcoal,
                  fontWeight: strong
                      ? pw.FontWeight.bold
                      : pw.FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      );
    }

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: green,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'HARVESTIQ',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    letterSpacing: 3,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  reportTitle,
                  style: pw.TextStyle(fontSize: 12, color: PdfColors.white),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  'Generated ${Formatters.date(DateTime.now())}',
                  style: pw.TextStyle(fontSize: 8.5, color: PdfColors.white),
                ),
              ],
            ),
          ),
          sectionTitle(preparedFor),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: ivory,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              children: [
                row('Farmer', farmerName),
                row('Plot', record.plotName),
                row('Crop', record.cropName),
                row('Area', '${record.areaLabel} ($plotAreaLabel)'),
                row('Soil type', soilLabel),
                row('Date', Formatters.date(record.createdAt)),
                if (record.notes.isNotEmpty) row('Notes', record.notes),
              ],
            ),
          ),
          sectionTitle(targetsHeading),
          pw.Column(
            children: [
              for (final balance in record.balances)
                row(
                  UnitLabels.nutrientLong[balance.kind] ?? '',
                  '${balance.targetKg.toStringAsFixed(1)} kg target, '
                  '${balance.suppliedKg.toStringAsFixed(1)} kg planned supply',
                ),
            ],
          ),
          sectionTitle(productsHeading),
          pw.TableHelper.fromTextArray(
            headers: [
              'Product',
              'Label',
              'Required',
              'Bags',
              'Bag size',
              'Nutrients supplied',
            ],
            headerStyle: pw.TextStyle(
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: pw.BoxDecoration(color: green),
            cellStyle: const pw.TextStyle(fontSize: 8.5),
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.center,
              2: pw.Alignment.centerRight,
              3: pw.Alignment.center,
              4: pw.Alignment.centerRight,
              5: pw.Alignment.centerRight,
            },
            data: [
              for (final line in record.lines)
                [
                  line.name,
                  line.label,
                  weight(line.quantityRequiredKg),
                  '${line.bagsToBuy}',
                  '${line.bagSizeKg.toStringAsFixed(0)} kg',
                  'N ${line.nutrientsSupplied[NutrientKind.nitrogen]!.toStringAsFixed(1)} / '
                      'P2O5 ${line.nutrientsSupplied[NutrientKind.phosphate]!.toStringAsFixed(1)} / '
                      'K2O ${line.nutrientsSupplied[NutrientKind.potash]!.toStringAsFixed(1)}',
                ],
            ],
          ),
          sectionTitle(costsHeading),
          pw.Column(
            children: [
              for (final line in record.lines)
                row(
                  '${line.name} (${line.hasPrice ? '$currencyLabel ${line.pricePerBag.toStringAsFixed(0)} per bag' : 'price missing'})',
                  line.hasPrice
                      ? '$currencyLabel ${line.cost.toStringAsFixed(0)}'
                      : 'Not included',
                ),
              row('Total purchase cost', totalsText(), strong: true),
              row('Total bags to buy', '${record.totalBags}'),
              row('Fertiliser required', weight(record.totalRequiredKg)),
              row('Quantity to collect', weight(record.totalPurchasedKg)),
            ],
          ),
          if (schedule.isNotEmpty) ...[
            sectionTitle(scheduleHeading),
            pw.TableHelper.fromTextArray(
              headers: ['Date', 'Stage', 'Product', 'Quantity'],
              headerStyle: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: pw.BoxDecoration(color: green),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              data: [
                for (final entry in schedule)
                  [
                    Formatters.date(entry.date),
                    entry.stageName,
                    '${entry.productName} ${entry.productLabel}',
                    weight(entry.quantityKg),
                  ],
              ],
            ),
          ],
          sectionTitle(assumptionsHeading),
          pw.Bullet(
            text: 'Areas converted to hectares before nutrient targets were applied.',
            style: const pw.TextStyle(fontSize: 9),
          ),
          pw.Bullet(
            text: 'Bag counts rounded up to whole bags.',
            style: const pw.TextStyle(fontSize: 9),
          ),
          pw.Bullet(
            text: record.method,
            style: const pw.TextStyle(fontSize: 9),
          ),
          sectionTitle(sourcesHeading),
          pw.Text(record.sourceLabel, style: const pw.TextStyle(fontSize: 9.5)),
          sectionTitle(warningsHeading),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              for (final warning in record.warnings)
                pw.Bullet(
                  text: warning,
                  style: const pw.TextStyle(fontSize: 9),
                ),
              pw.Bullet(
                text:
                    'This plan is guidance built from the configured crop data and prices. '
                    'Confirm it with a soil test and a local agricultural extension officer.',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ],
          ),
        ],
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          padding: const pw.EdgeInsets.only(top: 8),
          child: pw.Text(
            'HARVESTIQ - Grow smarter. Feed your soil. Harvest more. - Page ${context.pageNumber}',
            style: pw.TextStyle(fontSize: 8, color: muted),
          ),
        ),
      ),
    );

    return document.save();
  }
}
