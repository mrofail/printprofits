import 'package:hive_flutter/hive_flutter.dart';
import 'filament_slot.dart';
import 'platform_fee.dart';
import 'calculation_result.dart';

part 'print_job.g.dart';

@HiveType(typeId: 4)
class PrintJob extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String modelName;

  @HiveField(2)
  String makerWorldUrl;

  @HiveField(3)
  String thumbnailUrl;

  @HiveField(4)
  String printerId;

  @HiveField(5)
  String printerName;

  @HiveField(6)
  List<FilamentSlot> filamentSlots;

  @HiveField(7)
  int printTimeMinutes;

  @HiveField(8)
  int rawSlicedTimeMinutes;

  @HiveField(9)
  double electricityCostPerKwh;

  @HiveField(10)
  double failureRatePercent;

  @HiveField(11)
  double postProcessingCost;

  @HiveField(12)
  double packagingCost;

  @HiveField(13)
  int laborMinutes;

  @HiveField(14)
  double laborRatePerHour;

  @HiveField(15)
  List<PlatformFee> platformFees;

  @HiveField(16)
  double shippingCost;

  @HiveField(17)
  double taxPercent;

  @HiveField(18)
  double desiredMarginPercent;

  @HiveField(19)
  int quantityToProduce;

  @HiveField(20)
  String notes;

  @HiveField(21)
  DateTime createdAt;

  @HiveField(22)
  CalculationResult result;

  PrintJob({
    required this.id,
    required this.modelName,
    this.makerWorldUrl = '',
    this.thumbnailUrl = '',
    required this.printerId,
    required this.printerName,
    required this.filamentSlots,
    required this.printTimeMinutes,
    this.rawSlicedTimeMinutes = 0,
    required this.electricityCostPerKwh,
    required this.failureRatePercent,
    this.postProcessingCost = 0,
    this.packagingCost = 0,
    this.laborMinutes = 0,
    this.laborRatePerHour = 0,
    required this.platformFees,
    this.shippingCost = 0,
    this.taxPercent = 0,
    required this.desiredMarginPercent,
    this.quantityToProduce = 1,
    this.notes = '',
    required this.createdAt,
    required this.result,
  });
}
