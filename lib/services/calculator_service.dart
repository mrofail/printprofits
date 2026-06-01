import 'dart:math';
import '../models/calculation_result.dart';
import '../models/printer_profile.dart';
import '../providers/calculator_provider.dart';
import '../models/platform_fee.dart';

class CalculationInput {
  final PrinterProfile? printer;
  final List<FilamentSlotInput> filamentSlots;
  final int rawPrintTimeMinutes;
  final bool useCorrection;
  final double electricityRatePerKwh;
  final double failureRatePercent;
  final double postProcessingCost;
  final double packagingCost;
  final bool laborEnabled;
  final int laborMinutes;
  final double laborRatePerHour;
  final List<PlatformFee> platforms;
  final double shippingCost;
  final double taxPercent;
  final double desiredMarginPercent;
  final int quantityToProduce;
  final double avgSpoolCostForRecoup;

  const CalculationInput({
    this.printer,
    required this.filamentSlots,
    required this.rawPrintTimeMinutes,
    this.useCorrection = true,
    required this.electricityRatePerKwh,
    required this.failureRatePercent,
    this.postProcessingCost = 0,
    this.packagingCost = 0,
    this.laborEnabled = false,
    this.laborMinutes = 0,
    this.laborRatePerHour = 0,
    this.platforms = const [],
    this.shippingCost = 0,
    this.taxPercent = 0,
    required this.desiredMarginPercent,
    this.quantityToProduce = 1,
    this.avgSpoolCostForRecoup = 25.0,
  });
}

class CalculatorService {
  CalculationResult calculate(CalculationInput input) {
    final printer = input.printer;

    // ── Print time correction ──────────────────────────────────────────────
    final correctionFactor =
        (printer != null && input.useCorrection) ? printer.printTimeCorrectionFactor : 1.0;
    final correctedMinutes = (input.rawPrintTimeMinutes * correctionFactor).round();
    final correctedHours = correctedMinutes / 60.0;

    // ── Filament costs ─────────────────────────────────────────────────────
    double filamentCost = 0;
    double supportWasteCost = 0;
    final filamentCostsPerKg = <double>[];

    for (final slot in input.filamentSlots) {
      if (slot.filament == null) continue;
      final costPerKg = slot.filament!.costPerKg;
      filamentCostsPerKg.add(costPerKg);
      filamentCost += slot.usedGrams / 1000.0 * costPerKg;
      supportWasteCost += slot.supportGrams / 1000.0 * costPerKg;
    }

    // ── Purge waste (AMS only, only when multiple active slots) ───────────
    double purgeWasteCost = 0;
    if (printer != null && printer.hasAMS) {
      final activeSlots = input.filamentSlots.where((s) => s.filament != null).length;
      final purgeWasteCount = max(0, activeSlots - 1);
      if (purgeWasteCount > 0 && filamentCostsPerKg.isNotEmpty) {
        final avgCostPerKg =
            filamentCostsPerKg.reduce((a, b) => a + b) / filamentCostsPerKg.length;
        purgeWasteCost = purgeWasteCount *
            printer.purgeWastePerColorChangeGrams /
            1000.0 *
            avgCostPerKg;
      }
    }

    // ── Electricity ────────────────────────────────────────────────────────
    double electricityCost = 0;
    if (printer != null && correctedHours > 0) {
      electricityCost =
          correctedHours * (printer.avgWattage / 1000.0) * input.electricityRatePerKwh;
    }

    // ── Base cost + failure buffer ─────────────────────────────────────────
    final baseCost =
        filamentCost + purgeWasteCost + supportWasteCost + electricityCost;
    final failureBuffer = baseCost * (input.failureRatePercent / 100.0);

    // ── Labor ──────────────────────────────────────────────────────────────
    final laborCost = input.laborEnabled
        ? (input.laborMinutes / 60.0) * input.laborRatePerHour
        : 0.0;

    // ── Total before selling costs ─────────────────────────────────────────
    final totalBeforeSelling = baseCost +
        failureBuffer +
        laborCost +
        input.postProcessingCost +
        input.packagingCost;

    // ── Platform fees ──────────────────────────────────────────────────────
    double totalPercentFees = 0;
    double totalFixedFees = 0;
    for (final p in input.platforms) {
      totalPercentFees += p.percentFee / 100.0;
      totalFixedFees += p.flatFee + p.listingFee;
    }

    // ── Algebraic solve for suggested price ───────────────────────────────
    // suggestedPrice = (totalBeforeSelling + shippingCost + fixedFees)
    //                  / (1 - marginDecimal - sum(percentFees))
    final marginDecimal = input.desiredMarginPercent / 100.0;
    final denominator = 1.0 - marginDecimal - totalPercentFees;

    if (denominator <= 0.001) {
      // Margin + fees exceed 100% — no viable price possible
      throw ArgumentError(
          'Combined margin (${input.desiredMarginPercent.toStringAsFixed(0)}%) and platform fees '
          '(${(totalPercentFees * 100).toStringAsFixed(1)}%) exceed 100%. Reduce margin or deselect platforms.');
    }

    final suggestedPrice =
        (totalBeforeSelling + input.shippingCost + totalFixedFees) / denominator;

    // Guard against NaN / Infinity from edge inputs
    if (suggestedPrice.isNaN || suggestedPrice.isInfinite || suggestedPrice < 0) {
      throw ArgumentError('Could not compute a valid price. Please check your inputs.');
    }

    // ── Platform fee total on actual price ────────────────────────────────
    final platformFeeTotal =
        suggestedPrice * totalPercentFees + totalFixedFees;

    // ── Tax on suggested price ────────────────────────────────────────────
    final taxAmount = suggestedPrice * (input.taxPercent / 100.0);

    // ── Profit ────────────────────────────────────────────────────────────
    final profitPerUnit = suggestedPrice -
        totalBeforeSelling -
        platformFeeTotal -
        input.shippingCost -
        taxAmount;

    final marginActualPercent = suggestedPrice > 0
        ? (profitPerUnit / suggestedPrice) * 100.0
        : 0.0;

    // ── Recoup / break-even ────────────────────────────────────────────────
    final spoolRecoupUnits = profitPerUnit > 0
        ? (input.avgSpoolCostForRecoup / profitPerUnit).ceil()
        : 0;
    final breakEvenUnits = profitPerUnit > 0
        ? (totalBeforeSelling / profitPerUnit).ceil()
        : 0;

    // ── Bulk ──────────────────────────────────────────────────────────────
    final bulkTotalCost = totalBeforeSelling * input.quantityToProduce;
    final bulkSuggestedRevenue = suggestedPrice * input.quantityToProduce;

    return CalculationResult(
      filamentCost: filamentCost,
      purgeWasteCost: purgeWasteCost,
      supportWasteCost: supportWasteCost,
      electricityCost: electricityCost,
      failureBuffer: failureBuffer,
      laborCost: laborCost,
      postProcessingCost: input.postProcessingCost,
      packagingCost: input.packagingCost,
      platformFeeTotal: platformFeeTotal,
      shippingCost: input.shippingCost,
      totalCost: totalBeforeSelling,
      suggestedPricePerUnit: suggestedPrice,
      profitPerUnit: profitPerUnit,
      marginActualPercent: marginActualPercent,
      bulkTotalCost: bulkTotalCost,
      bulkSuggestedRevenue: bulkSuggestedRevenue,
      spoolRecoupUnits: spoolRecoupUnits,
      breakEvenUnits: breakEvenUnits,
    );
  }
}

final calculatorService = CalculatorService();
