import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/printer_profile.dart';

const _uuid = Uuid();

List<PrinterProfile> _preloadedPrinters() => [
      PrinterProfile(id: _uuid.v4(), name: 'Bambu A1 Mini', avgWattage: 220, peakWattage: 350, hasAMS: true, purgeWastePerColorChangeGrams: 18, defaultFailureRatePercent: 2, printTimeCorrectionFactor: 1.05),
      PrinterProfile(id: _uuid.v4(), name: 'Bambu A1', avgWattage: 270, peakWattage: 400, hasAMS: true, purgeWastePerColorChangeGrams: 18, defaultFailureRatePercent: 2, printTimeCorrectionFactor: 1.05),
      PrinterProfile(id: _uuid.v4(), name: 'Bambu P1S', avgWattage: 350, peakWattage: 600, hasAMS: true, purgeWastePerColorChangeGrams: 18, defaultFailureRatePercent: 1, printTimeCorrectionFactor: 1.05),
      PrinterProfile(id: _uuid.v4(), name: 'Bambu X1C', avgWattage: 500, peakWattage: 1000, hasAMS: true, purgeWastePerColorChangeGrams: 18, defaultFailureRatePercent: 1, printTimeCorrectionFactor: 1.05),
      PrinterProfile(id: _uuid.v4(), name: 'Prusa MK4', avgWattage: 120, peakWattage: 150, hasAMS: false, purgeWastePerColorChangeGrams: 20, defaultFailureRatePercent: 2, printTimeCorrectionFactor: 1.08),
      PrinterProfile(id: _uuid.v4(), name: 'Prusa XL', avgWattage: 200, peakWattage: 250, hasAMS: false, purgeWastePerColorChangeGrams: 20, defaultFailureRatePercent: 2, printTimeCorrectionFactor: 1.08),
      PrinterProfile(id: _uuid.v4(), name: 'Ender 3 V2', avgWattage: 240, peakWattage: 270, hasAMS: false, purgeWastePerColorChangeGrams: 0, defaultFailureRatePercent: 8, printTimeCorrectionFactor: 1.10),
      PrinterProfile(id: _uuid.v4(), name: 'Ender 3 S1 Pro', avgWattage: 350, peakWattage: 380, hasAMS: false, purgeWastePerColorChangeGrams: 0, defaultFailureRatePercent: 6, printTimeCorrectionFactor: 1.10),
      PrinterProfile(id: _uuid.v4(), name: 'Voron 2.4', avgWattage: 400, peakWattage: 600, hasAMS: false, purgeWastePerColorChangeGrams: 0, defaultFailureRatePercent: 3, printTimeCorrectionFactor: 1.0),
    ];

class PrinterNotifier extends StateNotifier<List<PrinterProfile>> {
  PrinterNotifier(this._box) : super([]) {
    if (_box.isEmpty) {
      final defaults = _preloadedPrinters();
      _box.addAll(defaults);
    }
    state = _box.values.toList();
  }

  final Box<PrinterProfile> _box;

  void add(PrinterProfile printer) {
    _box.add(printer);
    state = _box.values.toList();
  }

  void update(int index, PrinterProfile printer) {
    _box.putAt(index, printer);
    state = _box.values.toList();
  }

  void delete(int index) {
    _box.deleteAt(index);
    state = _box.values.toList();
  }

  PrinterProfile? findById(String id) {
    try {
      return state.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}

final printerProvider = StateNotifierProvider<PrinterNotifier, List<PrinterProfile>>(
  (ref) => PrinterNotifier(Hive.box<PrinterProfile>('printers')),
);
