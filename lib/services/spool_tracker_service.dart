import 'package:hive_flutter/hive_flutter.dart';
import '../models/filament_profile.dart';
import '../models/print_job.dart';

class SpoolTrackerService {
  void decrementSpools(PrintJob job) {
    final box = Hive.box<FilamentProfile>('filaments');
    final filaments = box.values.toList();

    for (final slot in job.filamentSlots) {
      final idx = filaments.indexWhere((f) => f.id == slot.filamentId);
      if (idx == -1) continue;

      final f = filaments[idx];
      final totalUsed = slot.usedGrams + slot.supportGrams;
      final updated = f.copyWith(
        remainingGrams: (f.remainingGrams - totalUsed).clamp(0, double.infinity),
      );
      box.putAt(idx, updated);
    }
  }
}
