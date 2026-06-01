import 'package:hive_flutter/hive_flutter.dart';

part 'filament_profile.g.dart';

@HiveType(typeId: 1)
class FilamentProfile extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String brand;

  @HiveField(2)
  String material;

  @HiveField(3)
  String colorName;

  @HiveField(4)
  String colorHex;

  @HiveField(5)
  double costPerKg;

  @HiveField(6)
  double spoolWeightGrams;

  @HiveField(7)
  double remainingGrams;

  @HiveField(8)
  double density;

  @HiveField(9)
  bool isSupport;

  @HiveField(10)
  String notes;

  FilamentProfile({
    required this.id,
    required this.brand,
    required this.material,
    required this.colorName,
    required this.colorHex,
    required this.costPerKg,
    this.spoolWeightGrams = 1000,
    required this.remainingGrams,
    required this.density,
    this.isSupport = false,
    this.notes = '',
  });

  String get displayName => '$brand $material — $colorName';

  FilamentProfile copyWith({
    String? id,
    String? brand,
    String? material,
    String? colorName,
    String? colorHex,
    double? costPerKg,
    double? spoolWeightGrams,
    double? remainingGrams,
    double? density,
    bool? isSupport,
    String? notes,
  }) {
    return FilamentProfile(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      material: material ?? this.material,
      colorName: colorName ?? this.colorName,
      colorHex: colorHex ?? this.colorHex,
      costPerKg: costPerKg ?? this.costPerKg,
      spoolWeightGrams: spoolWeightGrams ?? this.spoolWeightGrams,
      remainingGrams: remainingGrams ?? this.remainingGrams,
      density: density ?? this.density,
      isSupport: isSupport ?? this.isSupport,
      notes: notes ?? this.notes,
    );
  }

  static double densityForMaterial(String material) {
    const map = {
      'PLA': 1.24,
      'PETG': 1.27,
      'ABS': 1.05,
      'ASA': 1.07,
      'TPU': 1.21,
      'PA': 1.15,
      'PC': 1.20,
      'PLA-CF': 1.30,
      'PETG-CF': 1.32,
      'PVA': 1.23,
      'HIPS': 1.04,
    };
    return map[material] ?? 1.24;
  }
}
