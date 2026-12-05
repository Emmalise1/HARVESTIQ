import 'package:intl/intl.dart';

import '../../engine/units.dart';
import '../../models/models.dart';

class Formatters {
  static String number(double value, {int decimals = 2}) {
    if (!value.isFinite) return '0';
    final format = NumberFormat.decimalPatternDigits(
      locale: 'en',
      decimalDigits: value.abs() >= 100 ? 0 : decimals,
    );
    return format.format(value);
  }

  static String compact(double value) {
    if (!value.isFinite) return '0';
    if (value.abs() >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    }
    if (value.abs() >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    return number(value, decimals: 0);
  }

  static String currency(double value, Currency currency) {
    final symbol =
        UnitLabels.currencySymbol[currency] ?? currency.name.toUpperCase();
    final amount = NumberFormat.decimalPatternDigits(
      locale: 'en',
      decimalDigits: 0,
    ).format(value);
    return '$symbol $amount';
  }

  static String costTotals(List<ProductLine> lines, Currency fallback) {
    final totals = <Currency, double>{};
    for (final line in lines) {
      if (!line.hasPrice) continue;
      totals[line.currency] = (totals[line.currency] ?? 0) + line.cost;
    }
    if (totals.isEmpty) return currency(0, fallback);
    return totals.entries
        .map((entry) => currency(entry.value, entry.key))
        .join(' + ');
  }

  static String date(DateTime date) => DateFormat('d MMM yyyy').format(date);

  static String shortDate(DateTime date) => DateFormat('d MMM').format(date);

  static String dayMonth(DateTime date) =>
      DateFormat('EEEE d MMM').format(date);

  static String isoDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  static String area(double value, AreaUnit unit) {
    final label = UnitLabels.area[unit] ?? '';
    return '${number(value, decimals: value.abs() >= 100 ? 0 : 2)} $label';
  }

  static String hectares(double value) {
    if (value >= 1) return '${number(value, decimals: 2)} ha';
    return '${number(value * 10000, decimals: 0)} m2';
  }

  static String kilograms(
    double value, {
    WeightUnit unit = WeightUnit.kilograms,
    int decimals = 2,
  }) {
    final converted = unit == WeightUnit.pounds
        ? kilogramsToUnit(value, unit)
        : value;
    final amount = NumberFormat.decimalPatternDigits(
      locale: 'en',
      decimalDigits: decimals,
    ).format(converted);
    return unit == WeightUnit.pounds ? '$amount lb' : '$amount kg';
  }

  static String percent(double value) => '${number(value * 100, decimals: 0)}%';
}

extension DateTimeX on DateTime {
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool get isPastDay {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return isBefore(today);
  }

  DateTime get dayStart => DateTime(year, month, day);

  String relativeLabel(String today, String yesterday) {
    if (isToday) return today;
    if (difference(DateTime.now()).inDays == -1) return yesterday;
    return Formatters.date(this);
  }
}
