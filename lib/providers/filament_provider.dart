import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/filament_profile.dart';

const _uuid = Uuid();

List<FilamentProfile> _preloadedFilaments() => [
      FilamentProfile(id: _uuid.v4(), brand: 'Bambu', material: 'PLA', colorName: 'White', colorHex: 'F5F5F5', costPerKg: 24.99, remainingGrams: 1000, density: 1.24),
      FilamentProfile(id: _uuid.v4(), brand: 'Bambu', material: 'PETG', colorName: 'Black', colorHex: '222222', costPerKg: 27.99, remainingGrams: 1000, density: 1.27),
      FilamentProfile(id: _uuid.v4(), brand: 'Bambu', material: 'PLA', colorName: 'Matte Black', colorHex: '1A1A1A', costPerKg: 26.99, remainingGrams: 1000, density: 1.24),
      FilamentProfile(id: _uuid.v4(), brand: 'eSUN', material: 'PLA+', colorName: 'White', colorHex: 'EFEFEF', costPerKg: 19.99, remainingGrams: 1000, density: 1.24),
      FilamentProfile(id: _uuid.v4(), brand: 'eSUN', material: 'PETG', colorName: 'Transparent', colorHex: 'D0E8FF', costPerKg: 21.99, remainingGrams: 1000, density: 1.27),
      FilamentProfile(id: _uuid.v4(), brand: 'Polymaker', material: 'PLA', colorName: 'Army Green', colorHex: '4E5E3A', costPerKg: 22.99, remainingGrams: 1000, density: 1.24),
      FilamentProfile(id: _uuid.v4(), brand: 'Hatchbox', material: 'PLA', colorName: 'Red', colorHex: 'CC2200', costPerKg: 21.99, remainingGrams: 1000, density: 1.24),
      FilamentProfile(id: _uuid.v4(), brand: 'Overture', material: 'PLA', colorName: 'Blue', colorHex: '1565C0', costPerKg: 18.99, remainingGrams: 1000, density: 1.24),
      FilamentProfile(id: _uuid.v4(), brand: 'Generic', material: 'PLA', colorName: 'Natural', colorHex: 'EDE0CA', costPerKg: 18.00, remainingGrams: 1000, density: 1.24),
    ];

class FilamentNotifier extends StateNotifier<List<FilamentProfile>> {
  FilamentNotifier(this._box) : super([]) {
    if (_box.isEmpty) {
      _box.addAll(_preloadedFilaments());
    }
    state = _box.values.toList();
  }

  final Box<FilamentProfile> _box;

  void add(FilamentProfile filament) {
    _box.add(filament);
    state = _box.values.toList();
  }

  void update(int index, FilamentProfile filament) {
    _box.putAt(index, filament);
    state = _box.values.toList();
  }

  void delete(int index) {
    _box.deleteAt(index);
    state = _box.values.toList();
  }

  void decrementGrams(String id, double grams) {
    final list = _box.values.toList();
    final idx = list.indexWhere((f) => f.id == id);
    if (idx == -1) return;
    final updated = list[idx].copyWith(
      remainingGrams: (list[idx].remainingGrams - grams).clamp(0, double.infinity),
    );
    _box.putAt(idx, updated);
    state = _box.values.toList();
  }

  FilamentProfile? findById(String id) {
    try {
      return state.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }
}

final filamentProvider = StateNotifierProvider<FilamentNotifier, List<FilamentProfile>>(
  (ref) => FilamentNotifier(Hive.box<FilamentProfile>('filaments')),
);
