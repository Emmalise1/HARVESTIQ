import '../models/models.dart';
import 'calculation_engine.dart';

class ScheduleItem {
  const ScheduleItem({
    required this.productId,
    required this.productName,
    required this.productLabel,
    required this.stageKey,
    required this.stageName,
    required this.quantityKg,
    required this.dayAfterPlanting,
    required this.method,
    required this.shares,
  });

  final String productId;
  final String productName;
  final String productLabel;
  final String stageKey;
  final String stageName;
  final double quantityKg;
  final int dayAfterPlanting;
  final String method;
  final Map<NutrientKind, double> shares;
}

class SchedulePlanner {
  static List<ScheduleItem> plan({
    required CalculationResult result,
    required List<GrowthStage> stages,
  }) {
    if (!result.success || stages.isEmpty) return const [];

    final items = <ScheduleItem>[];
    for (final line in result.lines) {
      final contributions = <NutrientKind, double>{};
      var totalWeight = 0.0;
      for (final kind in NutrientKind.values) {
        final supplied = line.nutrientsSupplied[kind] ?? 0;
        if (supplied <= 1e-9) continue;
        contributions[kind] = supplied;
        totalWeight += supplied;
      }
      if (totalWeight <= 1e-9) continue;

      for (final stage in stages) {
        var stageWeight = 0.0;
        final shares = <NutrientKind, double>{};
        for (final entry in contributions.entries) {
          final share = stage.shareOf(entry.key);
          shares[entry.key] = share;
          stageWeight += entry.value * share;
        }
        if (stageWeight <= 1e-9) continue;
        final quantity = line.quantityRequiredKg * stageWeight / totalWeight;
        if (quantity <= 1e-6) continue;
        items.add(ScheduleItem(
          productId: line.productId,
          productName: line.name,
          productLabel: line.label,
          stageKey: stage.key,
          stageName: stage.name,
          quantityKg: quantity,
          dayAfterPlanting: stage.dayAfterPlanting,
          method: stage.method,
          shares: shares,
        ));
      }
    }

    items.sort((a, b) {
      if (a.dayAfterPlanting != b.dayAfterPlanting) {
        return a.dayAfterPlanting.compareTo(b.dayAfterPlanting);
      }
      return a.productName.compareTo(b.productName);
    });
    return items;
  }
}
