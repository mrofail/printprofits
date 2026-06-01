import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/print_job.dart';

class HistoryNotifier extends StateNotifier<List<PrintJob>> {
  HistoryNotifier(this._box) : super([]) {
    final jobs = _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    state = jobs;
  }

  final Box<PrintJob> _box;

  void add(PrintJob job) {
    _box.add(job);
    state = [job, ...state];
  }

  void delete(String id) {
    try {
      final job = state.firstWhere((j) => j.id == id);
      job.delete(); // HiveObject.delete() uses the object's own key — safe regardless of sort order
      state = state.where((j) => j.id != id).toList();
    } catch (_) {}
  }

  void clearAll() {
    _box.clear();
    state = [];
  }
}

final historyProvider = StateNotifierProvider<HistoryNotifier, List<PrintJob>>(
  (ref) => HistoryNotifier(Hive.box<PrintJob>('jobs')),
);
