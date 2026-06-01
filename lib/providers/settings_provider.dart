import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SettingsState {
  final String currency;
  final double electricityRate;
  final double defaultMarginPercent;
  final double defaultPackagingCost;
  final double defaultLaborRate;
  final double defaultTaxPercent;
  final String themeMode; // 'dark', 'light', 'system'
  final bool onboardingComplete;
  final int savedJobCount;
  final String? lastPrinterId;
  final String? lastFilamentId;

  const SettingsState({
    this.currency = 'USD',
    this.electricityRate = 0.16,
    this.defaultMarginPercent = 40,
    this.defaultPackagingCost = 0,
    this.defaultLaborRate = 15,
    this.defaultTaxPercent = 0,
    this.themeMode = 'dark',
    this.onboardingComplete = false,
    this.savedJobCount = 0,
    this.lastPrinterId,
    this.lastFilamentId,
  });

  SettingsState copyWith({
    String? currency,
    double? electricityRate,
    double? defaultMarginPercent,
    double? defaultPackagingCost,
    double? defaultLaborRate,
    double? defaultTaxPercent,
    String? themeMode,
    bool? onboardingComplete,
    int? savedJobCount,
    String? lastPrinterId,
    String? lastFilamentId,
  }) {
    return SettingsState(
      currency: currency ?? this.currency,
      electricityRate: electricityRate ?? this.electricityRate,
      defaultMarginPercent: defaultMarginPercent ?? this.defaultMarginPercent,
      defaultPackagingCost: defaultPackagingCost ?? this.defaultPackagingCost,
      defaultLaborRate: defaultLaborRate ?? this.defaultLaborRate,
      defaultTaxPercent: defaultTaxPercent ?? this.defaultTaxPercent,
      themeMode: themeMode ?? this.themeMode,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      savedJobCount: savedJobCount ?? this.savedJobCount,
      lastPrinterId: lastPrinterId ?? this.lastPrinterId,
      lastFilamentId: lastFilamentId ?? this.lastFilamentId,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier(this._box) : super(_load(_box));

  final Box _box;

  static SettingsState _load(Box box) => SettingsState(
        currency: box.get('currency', defaultValue: 'USD') as String,
        electricityRate: (box.get('electricityRate', defaultValue: 0.16) as num).toDouble(),
        defaultMarginPercent: (box.get('defaultMarginPercent', defaultValue: 40.0) as num).toDouble(),
        defaultPackagingCost: (box.get('defaultPackagingCost', defaultValue: 0.0) as num).toDouble(),
        defaultLaborRate: (box.get('defaultLaborRate', defaultValue: 15.0) as num).toDouble(),
        defaultTaxPercent: (box.get('defaultTaxPercent', defaultValue: 0.0) as num).toDouble(),
        themeMode: box.get('themeMode', defaultValue: 'dark') as String,
        onboardingComplete: box.get('onboardingComplete', defaultValue: false) as bool,
        savedJobCount: (box.get('savedJobCount', defaultValue: 0) as num).toInt(),
        lastPrinterId: box.get('lastPrinterId') as String?,
        lastFilamentId: box.get('lastFilamentId') as String?,
      );

  void _persist(SettingsState s) {
    _box.put('currency', s.currency);
    _box.put('electricityRate', s.electricityRate);
    _box.put('defaultMarginPercent', s.defaultMarginPercent);
    _box.put('defaultPackagingCost', s.defaultPackagingCost);
    _box.put('defaultLaborRate', s.defaultLaborRate);
    _box.put('defaultTaxPercent', s.defaultTaxPercent);
    _box.put('themeMode', s.themeMode);
    _box.put('onboardingComplete', s.onboardingComplete);
    _box.put('savedJobCount', s.savedJobCount);
    _box.put('lastPrinterId', s.lastPrinterId);
    _box.put('lastFilamentId', s.lastFilamentId);
  }

  void update(SettingsState Function(SettingsState current) fn) {
    state = fn(state);
    _persist(state);
  }

  void completeOnboarding({
    required String currency,
    required double electricityRate,
  }) {
    update((s) => s.copyWith(
          onboardingComplete: true,
          currency: currency,
          electricityRate: electricityRate,
        ));
  }

  void incrementJobCount() {
    update((s) => s.copyWith(savedJobCount: s.savedJobCount + 1));
  }

  void setLastPrinter(String? id) {
    update((s) => s.copyWith(lastPrinterId: id));
  }

  void setLastFilament(String? id) {
    update((s) => s.copyWith(lastFilamentId: id));
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) => SettingsNotifier(Hive.box('settings')),
);
