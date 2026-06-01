import 'package:hive_flutter/hive_flutter.dart';

part 'filament_slot.g.dart';

@HiveType(typeId: 2)
class FilamentSlot {
  @HiveField(0)
  String filamentId;

  @HiveField(1)
  double usedGrams;

  @HiveField(2)
  double supportGrams;

  @HiveField(3)
  bool isAMSSlot;

  /// Denormalized for history resilience — readable even if filament is deleted.
  @HiveField(4)
  String filamentName;

  @HiveField(5)
  String colorHex;

  @HiveField(6)
  double costPerKg;

  FilamentSlot({
    required this.filamentId,
    required this.usedGrams,
    this.supportGrams = 0,
    this.isAMSSlot = false,
    required this.filamentName,
    required this.colorHex,
    required this.costPerKg,
  });

  FilamentSlot copyWith({
    String? filamentId,
    double? usedGrams,
    double? supportGrams,
    bool? isAMSSlot,
    String? filamentName,
    String? colorHex,
    double? costPerKg,
  }) {
    return FilamentSlot(
      filamentId: filamentId ?? this.filamentId,
      usedGrams: usedGrams ?? this.usedGrams,
      supportGrams: supportGrams ?? this.supportGrams,
      isAMSSlot: isAMSSlot ?? this.isAMSSlot,
      filamentName: filamentName ?? this.filamentName,
      colorHex: colorHex ?? this.colorHex,
      costPerKg: costPerKg ?? this.costPerKg,
    );
  }
}
