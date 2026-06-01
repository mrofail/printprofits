import 'package:hive_flutter/hive_flutter.dart';

part 'calculation_result.g.dart';

@HiveType(typeId: 5)
class CalculationResult {
  @HiveField(0)
  double filamentCost;

  @HiveField(1)
  double purgeWasteCost;

  @HiveField(2)
  double supportWasteCost;

  @HiveField(3)
  double electricityCost;

  @HiveField(4)
  double failureBuffer;

  @HiveField(5)
  double laborCost;

  @HiveField(6)
  double postProcessingCost;

  @HiveField(7)
  double packagingCost;

  @HiveField(8)
  double platformFeeTotal;

  @HiveField(9)
  double shippingCost;

  @HiveField(10)
  double totalCost;

  @HiveField(11)
  double suggestedPricePerUnit;

  @HiveField(12)
  double profitPerUnit;

  @HiveField(13)
  double marginActualPercent;

  @HiveField(14)
  double bulkTotalCost;

  @HiveField(15)
  double bulkSuggestedRevenue;

  @HiveField(16)
  int spoolRecoupUnits;

  @HiveField(17)
  int breakEvenUnits;

  CalculationResult({
    required this.filamentCost,
    required this.purgeWasteCost,
    required this.supportWasteCost,
    required this.electricityCost,
    required this.failureBuffer,
    required this.laborCost,
    required this.postProcessingCost,
    required this.packagingCost,
    required this.platformFeeTotal,
    required this.shippingCost,
    required this.totalCost,
    required this.suggestedPricePerUnit,
    required this.profitPerUnit,
    required this.marginActualPercent,
    required this.bulkTotalCost,
    required this.bulkSuggestedRevenue,
    required this.spoolRecoupUnits,
    required this.breakEvenUnits,
  });
}
