import '../models/models.dart';
import 'calculation_engine.dart';

class ExplanationEngine {
  static List<String> paragraphs({
    required String plotName,
    required double areaHectares,
    required String cropName,
    required NutrientTarget targetsPerHectare,
    required CalculationResult result,
    required Currency currency,
    double nitrogenCreditKgPerHa = 0,
  }) {
    if (!result.success) {
      return [
        'We could not complete this calculation with the products you selected.',
        'Check that at least one available product supplies each nutrient your crop needs, then calculate again.',
      ];
    }

    final paragraphs = <String>[];
    final areaText = areaHectares >= 1
        ? '${areaHectares.toStringAsFixed(2)} hectares'
        : '${(areaHectares * 10000).toStringAsFixed(0)} square metres';

    paragraphs.add(
      'Your plot, ${plotName.isEmpty ? 'this plot' : plotName}, measures $areaText. '
      'For every hectare of $cropName you chose a target of '
      '${targetsPerHectare.n.toStringAsFixed(0)} kg nitrogen, '
      '${targetsPerHectare.p2o5.toStringAsFixed(0)} kg phosphate and '
      '${targetsPerHectare.k2o.toStringAsFixed(0)} kg potash. '
      'Multiplying those targets by your plot size gives the total nutrients your plot needs in kilograms.',
    );

    final credit = nitrogenCreditKgPerHa > 0 ? nitrogenCreditKgPerHa : 0.0;
    if (credit > 0) {
      paragraphs.add(
        'Your soil test result of ${credit.toStringAsFixed(0)} kg nitrogen per hectare was deducted from the nitrogen target. '
        'The plan therefore targets ${targetsPerHectare.n.toStringAsFixed(0)} kg nitrogen per hectare, '
        'so nitrogen already present in the soil is not paid for twice.',
      );
    }

    for (final balance in result.balances) {
      if (balance.targetKg <= 0) continue;
      final names = balance.coveredByProducts.isEmpty
          ? 'no product'
          : balance.coveredByProducts.join(' and ');
      paragraphs.add(
        '${UnitLabels.nutrientLong[balance.kind]}: the plot needs ${balance.targetKg.toStringAsFixed(2)} kg. '
        '${names.capitalize()} ${balance.coveredByProducts.length == 1 ? 'supplies' : 'supply'} '
        '${balance.suppliedKg.toStringAsFixed(2)} kg of it, '
        '${balance.isCovered ? 'which covers the target.' : 'which leaves a shortage of ${balance.deficitKg.toStringAsFixed(2)} kg.'}'
        '${balance.hasOversupply ? ' The plan supplies ${balance.oversupplyKg.toStringAsFixed(2)} kg more than the target, which is normal when one product carries several nutrients.' : ''}',
      );
    }

    for (final line in result.lines) {
      final suppliedParts = <String>[];
      if (line.nutrientsSupplied[NutrientKind.nitrogen]! > 0) {
        suppliedParts.add(
          '${line.nutrientsSupplied[NutrientKind.nitrogen]!.toStringAsFixed(2)} kg nitrogen',
        );
      }
      if (line.nutrientsSupplied[NutrientKind.phosphate]! > 0) {
        suppliedParts.add(
          '${line.nutrientsSupplied[NutrientKind.phosphate]!.toStringAsFixed(2)} kg phosphate',
        );
      }
      if (line.nutrientsSupplied[NutrientKind.potash]! > 0) {
        suppliedParts.add(
          '${line.nutrientsSupplied[NutrientKind.potash]!.toStringAsFixed(2)} kg potash',
        );
      }
      final bagSentence = line.bagsToBuy > 0
          ? 'That is ${line.bagsToBuy} bag${line.bagsToBuy == 1 ? '' : 's'} of ${line.bagSizeKg.toStringAsFixed(0)} kg, '
              'a total of ${line.quantityPurchasedKg.toStringAsFixed(0)} kg to collect from the shop.'
          : 'No whole bags were added for this product.';
      paragraphs.add(
        '${line.name} (${line.label}): because it contains ${line.nPercent.toStringAsFixed(0)}% nitrogen, '
        '${line.p2o5Percent.toStringAsFixed(0)}% phosphate and ${line.k2oPercent.toStringAsFixed(0)}% potash, '
        '${line.quantityRequiredKg.toStringAsFixed(2)} kg of it is enough to deliver '
        '${suppliedParts.isEmpty ? 'its share of nutrients' : suppliedParts.join(', ')}. '
        '$bagSentence '
        'You keep ${line.unusedKg.toStringAsFixed(2)} kg as a reserve after applying the calculated amount.',
      );
    }

    final currencySymbol = UnitLabels.currencySymbol[currency] ?? currency.name;
    final totalText = result.hasMixedCurrencies
        ? 'Prices are recorded in more than one currency, so totals are shown separately for each currency.'
        : 'Buying every product in whole bags costs about $currencySymbol ${result.totalCost.toStringAsFixed(0)}. '
            'If shops sold loose quantities, the same amount of fertiliser would cost about '
            '$currencySymbol ${result.lines.fold<double>(0, (sum, line) => sum + line.looseCost).toStringAsFixed(0)}. '
            'The difference is the extra fertiliser you pay for when you must round up to full bags.';
    paragraphs.add(totalText);

    if (result.warnings.isNotEmpty) {
      paragraphs.add('Points to review: ${result.warnings.join(' ')}');
    }
    if (result.notes.isNotEmpty) {
      paragraphs.add(result.notes.join(' '));
    }

    paragraphs.add(
      'These figures are guidance built from the crop recommendation and the prices stored in your library. '
      'A soil test and advice from a local agricultural extension officer should confirm them before you buy.',
    );
    return paragraphs;
  }

}

extension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
