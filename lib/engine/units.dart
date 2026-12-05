import '../models/models.dart';

const double squareMetresPerAre = 100;
const double squareMetresPerHectare = 10000;
const double squareMetresPerAcre = 4046.8564224;
const double maximumReasonableHectares = 100000;

double areaToSquareMetres(double value, AreaUnit unit) {
  switch (unit) {
    case AreaUnit.squareMetres:
      return value;
    case AreaUnit.ares:
      return value * squareMetresPerAre;
    case AreaUnit.hectares:
      return value * squareMetresPerHectare;
    case AreaUnit.acres:
      return value * squareMetresPerAcre;
  }
}

double areaToHectares(double value, AreaUnit unit) =>
    areaToSquareMetres(value, unit) / squareMetresPerHectare;

double hectaresToArea(double hectares, AreaUnit unit) {
  final squareMetres = hectares * squareMetresPerHectare;
  switch (unit) {
    case AreaUnit.squareMetres:
      return squareMetres;
    case AreaUnit.ares:
      return squareMetres / squareMetresPerAre;
    case AreaUnit.hectares:
      return hectares;
    case AreaUnit.acres:
      return squareMetres / squareMetresPerAcre;
  }
}

double kilogramsToUnit(double kilograms, WeightUnit unit) =>
    unit == WeightUnit.kilograms ? kilograms : kilograms * 2.2046226218;

double unitToKilograms(double value, WeightUnit unit) =>
    unit == WeightUnit.kilograms ? value : value / 2.2046226218;

String? validateAreaValue(double value, AreaUnit unit) {
  if (!value.isFinite) {
    return 'Please enter a valid plot area using numbers only.';
  }
  if (value <= 0) {
    return 'Please enter a plot area greater than zero so we can calculate your fertiliser requirements.';
  }
  if (areaToHectares(value, unit) > maximumReasonableHectares) {
    return 'That plot area looks unusually large. Please confirm the value and the unit you selected.';
  }
  return null;
}
