// Smoke test for the core pricing logic. The full app can't be pumped here
// without initializing Hive (providers read Hive.box() synchronously), so we
// exercise the pure CalculatorService instead — no platform plugins required.

import 'package:flutter_test/flutter_test.dart';

import 'package:printprofit/models/filament_profile.dart';
import 'package:printprofit/providers/calculator_provider.dart';
import 'package:printprofit/services/calculator_service.dart';

void main() {
  test('calculator produces a positive price from a basic job', () {
    final filament = FilamentProfile(
      id: 'test',
      brand: 'Test',
      material: 'PLA',
      colorName: 'White',
      colorHex: 'FFFFFF',
      costPerKg: 25,
      remainingGrams: 1000,
      density: 1.24,
    );

    final result = calculatorService.calculate(CalculationInput(
      filamentSlots: [FilamentSlotInput(filament: filament, usedGrams: 100)],
      rawPrintTimeMinutes: 120,
      electricityRatePerKwh: 0.16,
      failureRatePercent: 2,
      desiredMarginPercent: 40,
    ));

    expect(result.filamentCost, closeTo(2.5, 0.001)); // 100g of 25/kg
    expect(result.suggestedPricePerUnit, greaterThan(result.totalCost));
  });
}
