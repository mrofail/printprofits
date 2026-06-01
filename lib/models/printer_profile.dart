import 'package:hive_flutter/hive_flutter.dart';

part 'printer_profile.g.dart';

@HiveType(typeId: 0)
class PrinterProfile extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double avgWattage;

  @HiveField(3)
  double peakWattage;

  @HiveField(4)
  bool hasAMS;

  @HiveField(5)
  double purgeWastePerColorChangeGrams;

  @HiveField(6)
  double defaultFailureRatePercent;

  @HiveField(7)
  double printTimeCorrectionFactor;

  @HiveField(8)
  String notes;

  PrinterProfile({
    required this.id,
    required this.name,
    required this.avgWattage,
    required this.peakWattage,
    required this.hasAMS,
    required this.purgeWastePerColorChangeGrams,
    required this.defaultFailureRatePercent,
    required this.printTimeCorrectionFactor,
    this.notes = '',
  });

  PrinterProfile copyWith({
    String? id,
    String? name,
    double? avgWattage,
    double? peakWattage,
    bool? hasAMS,
    double? purgeWastePerColorChangeGrams,
    double? defaultFailureRatePercent,
    double? printTimeCorrectionFactor,
    String? notes,
  }) {
    return PrinterProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      avgWattage: avgWattage ?? this.avgWattage,
      peakWattage: peakWattage ?? this.peakWattage,
      hasAMS: hasAMS ?? this.hasAMS,
      purgeWastePerColorChangeGrams:
          purgeWastePerColorChangeGrams ?? this.purgeWastePerColorChangeGrams,
      defaultFailureRatePercent:
          defaultFailureRatePercent ?? this.defaultFailureRatePercent,
      printTimeCorrectionFactor:
          printTimeCorrectionFactor ?? this.printTimeCorrectionFactor,
      notes: notes ?? this.notes,
    );
  }
}
