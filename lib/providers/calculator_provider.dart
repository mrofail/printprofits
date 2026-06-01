import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/printer_profile.dart';
import '../models/filament_profile.dart';
import '../models/platform_fee.dart';
import '../models/calculation_result.dart';
import '../services/makerworld_service.dart';

class FilamentSlotInput {
  final FilamentProfile? filament;
  final double usedGrams;
  final double supportGrams;

  /// The color/material as extracted from MakerWorld (independent of the
  /// matched profile), so the results page can show the true model colors.
  final String? extractedColorHex;
  final String? extractedColorName;

  const FilamentSlotInput({
    this.filament,
    this.usedGrams = 0,
    this.supportGrams = 0,
    this.extractedColorHex,
    this.extractedColorName,
  });

  FilamentSlotInput copyWith({
    FilamentProfile? filament,
    double? usedGrams,
    double? supportGrams,
    String? extractedColorHex,
    String? extractedColorName,
  }) {
    return FilamentSlotInput(
      filament: filament ?? this.filament,
      usedGrams: usedGrams ?? this.usedGrams,
      supportGrams: supportGrams ?? this.supportGrams,
      extractedColorHex: extractedColorHex ?? this.extractedColorHex,
      extractedColorName: extractedColorName ?? this.extractedColorName,
    );
  }
}

class CalculatorFormState {
  final PrinterProfile? selectedPrinter;
  final List<FilamentSlotInput> filamentSlots;
  final int rawSlicedMinutes;
  final bool useCorrection;
  final double electricityRate;
  final double failureRate;
  final double postProcessingCost;
  final double packagingCost;
  final bool laborEnabled;
  final int laborMinutes;
  final double laborRate;
  final List<PlatformFee> selectedPlatforms;
  final double shippingCost;
  final double taxPercent;
  final double desiredMarginPercent;
  final int quantity;
  final String modelName;
  final String profileName;
  final String makerWorldUrl;
  final String thumbnailUrl;
  final String makerWorldSummary;
  final CalculationResult? result;
  final bool hasDivisionByZeroError;
  final bool isLoadingMakerWorld;
  final String? makerWorldError;

  const CalculatorFormState({
    this.selectedPrinter,
    this.filamentSlots = const [FilamentSlotInput()],
    this.rawSlicedMinutes = 0,
    this.useCorrection = true,
    this.electricityRate = 0.16,
    this.failureRate = 2.0,
    this.postProcessingCost = 0,
    this.packagingCost = 0,
    this.laborEnabled = false,
    this.laborMinutes = 0,
    this.laborRate = 15,
    this.selectedPlatforms = const [],
    this.shippingCost = 0,
    this.taxPercent = 0,
    this.desiredMarginPercent = 40,
    this.quantity = 1,
    this.modelName = '',
    this.profileName = '',
    this.makerWorldUrl = '',
    this.thumbnailUrl = '',
    this.makerWorldSummary = '',
    this.result,
    this.hasDivisionByZeroError = false,
    this.isLoadingMakerWorld = false,
    this.makerWorldError,
  });

  CalculatorFormState copyWith({
    PrinterProfile? selectedPrinter,
    bool clearPrinter = false,
    List<FilamentSlotInput>? filamentSlots,
    int? rawSlicedMinutes,
    bool? useCorrection,
    double? electricityRate,
    double? failureRate,
    double? postProcessingCost,
    double? packagingCost,
    bool? laborEnabled,
    int? laborMinutes,
    double? laborRate,
    List<PlatformFee>? selectedPlatforms,
    double? shippingCost,
    double? taxPercent,
    double? desiredMarginPercent,
    int? quantity,
    String? modelName,
    String? profileName,
    String? makerWorldUrl,
    String? thumbnailUrl,
    String? makerWorldSummary,
    CalculationResult? result,
    bool clearResult = false,
    bool? hasDivisionByZeroError,
    bool? isLoadingMakerWorld,
    String? makerWorldError,
    bool clearMakerWorldError = false,
  }) {
    return CalculatorFormState(
      selectedPrinter: clearPrinter ? null : (selectedPrinter ?? this.selectedPrinter),
      filamentSlots: filamentSlots ?? this.filamentSlots,
      rawSlicedMinutes: rawSlicedMinutes ?? this.rawSlicedMinutes,
      useCorrection: useCorrection ?? this.useCorrection,
      electricityRate: electricityRate ?? this.electricityRate,
      failureRate: failureRate ?? this.failureRate,
      postProcessingCost: postProcessingCost ?? this.postProcessingCost,
      packagingCost: packagingCost ?? this.packagingCost,
      laborEnabled: laborEnabled ?? this.laborEnabled,
      laborMinutes: laborMinutes ?? this.laborMinutes,
      laborRate: laborRate ?? this.laborRate,
      selectedPlatforms: selectedPlatforms ?? this.selectedPlatforms,
      shippingCost: shippingCost ?? this.shippingCost,
      taxPercent: taxPercent ?? this.taxPercent,
      desiredMarginPercent: desiredMarginPercent ?? this.desiredMarginPercent,
      quantity: quantity ?? this.quantity,
      modelName: modelName ?? this.modelName,
      profileName: profileName ?? this.profileName,
      makerWorldUrl: makerWorldUrl ?? this.makerWorldUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      makerWorldSummary: makerWorldSummary ?? this.makerWorldSummary,
      result: clearResult ? null : (result ?? this.result),
      hasDivisionByZeroError: hasDivisionByZeroError ?? this.hasDivisionByZeroError,
      isLoadingMakerWorld: isLoadingMakerWorld ?? this.isLoadingMakerWorld,
      makerWorldError: clearMakerWorldError ? null : (makerWorldError ?? this.makerWorldError),
    );
  }

  int get correctedPrintMinutes {
    if (selectedPrinter == null || !useCorrection) return rawSlicedMinutes;
    return (rawSlicedMinutes * selectedPrinter!.printTimeCorrectionFactor).round();
  }
}

class CalculatorNotifier extends StateNotifier<CalculatorFormState> {
  CalculatorNotifier() : super(const CalculatorFormState());

  void setPrinter(PrinterProfile? printer) {
    state = state.copyWith(
      selectedPrinter: printer,
      failureRate: printer?.defaultFailureRatePercent ?? state.failureRate,
    );
  }

  void setModelName(String name) => state = state.copyWith(modelName: name);

  void setProfileName(String name) => state = state.copyWith(profileName: name);

  void setMakerWorldUrl(String url) => state = state.copyWith(makerWorldUrl: url);

  void setThumbnailUrl(String url) => state = state.copyWith(thumbnailUrl: url);

  void setMakerWorldSummary(String summary) =>
      state = state.copyWith(makerWorldSummary: summary);

  void setMakerWorldLoading(bool loading) =>
      state = state.copyWith(isLoadingMakerWorld: loading);

  void setMakerWorldError(String? error) {
    if (error == null) {
      state = state.copyWith(clearMakerWorldError: true);
    } else {
      state = state.copyWith(makerWorldError: error);
    }
  }

  void setRawSlicedMinutes(int minutes) =>
      state = state.copyWith(rawSlicedMinutes: minutes);

  void setUseCorrection(bool use) => state = state.copyWith(useCorrection: use);

  void setElectricityRate(double rate) =>
      state = state.copyWith(electricityRate: rate);

  void setFailureRate(double rate) => state = state.copyWith(failureRate: rate);

  void setPostProcessingCost(double cost) =>
      state = state.copyWith(postProcessingCost: cost);

  void setPackagingCost(double cost) => state = state.copyWith(packagingCost: cost);

  void setLaborEnabled(bool enabled) => state = state.copyWith(laborEnabled: enabled);

  void setLaborMinutes(int minutes) => state = state.copyWith(laborMinutes: minutes);

  void setLaborRate(double rate) => state = state.copyWith(laborRate: rate);

  void setShippingCost(double cost) => state = state.copyWith(shippingCost: cost);

  void setTaxPercent(double pct) => state = state.copyWith(taxPercent: pct);

  void setDesiredMargin(double pct) => state = state.copyWith(desiredMarginPercent: pct);

  void setQuantity(int qty) => state = state.copyWith(quantity: qty.clamp(1, 9999));

  void updateFilamentSlot(int index, FilamentSlotInput slot) {
    final slots = [...state.filamentSlots];
    if (index < slots.length) slots[index] = slot;
    state = state.copyWith(filamentSlots: slots);
  }

  /// Builds one filament slot per extracted color, pre-filling the used grams
  /// and auto-matching each color to a saved [FilamentProfile]:
  ///   1. same material + nearest color, 2. same material, 3. last-used, 4. first.
  /// Slots are capped at 4 (the AMS limit the rest of the UI assumes).
  void populateFromMakerWorld(
    MakerWorldData data,
    List<FilamentProfile> available,
    String? lastFilamentId,
  ) {
    if (data.filaments.isEmpty) return;

    final fallback = _firstWhereOrNull(available, (f) => f.id == lastFilamentId) ??
        (available.isNotEmpty ? available.first : null);

    // Take all extracted colors (capped at the 16-slot AMS max) so the total
    // weight and per-color breakdown are correct — multi-color models routinely
    // exceed 4 colors (e.g. the 10-color Thanos test model).
    final slots = <FilamentSlotInput>[];
    for (final f in data.filaments.take(16)) {
      slots.add(FilamentSlotInput(
        filament: _matchFilament(f, available) ?? fallback,
        usedGrams: f.weightGrams ?? 0,
        extractedColorHex: f.colorHex,
        extractedColorName: f.colorName,
      ));
    }
    state = state.copyWith(filamentSlots: slots);
  }

  FilamentProfile? _matchFilament(
      MakerWorldFilament f, List<FilamentProfile> available) {
    if (available.isEmpty) return null;
    final material = (f.material ?? '').toLowerCase();
    final sameMaterial =
        available.where((p) => p.material.toLowerCase() == material).toList();
    if (sameMaterial.isEmpty) return null;

    final hex = f.colorHex;
    if (hex == null) return sameMaterial.first;

    FilamentProfile? best;
    double bestDist = double.infinity;
    for (final p in sameMaterial) {
      final d = _hexDistance(hex, p.colorHex);
      if (d < bestDist) {
        bestDist = d;
        best = p;
      }
    }
    return best ?? sameMaterial.first;
  }

  void addFilamentSlot() {
    if (state.filamentSlots.length >= 4) return;
    state = state.copyWith(filamentSlots: [...state.filamentSlots, const FilamentSlotInput()]);
  }

  void removeFilamentSlot(int index) {
    if (state.filamentSlots.length <= 1) return;
    final slots = [...state.filamentSlots]..removeAt(index);
    state = state.copyWith(filamentSlots: slots);
  }

  void togglePlatform(PlatformFee platform) {
    final current = state.selectedPlatforms;
    final exists = current.any((p) => p.platform == platform.platform);
    final updated = exists
        ? current.where((p) => p.platform != platform.platform).toList()
        : [...current, platform];
    state = state.copyWith(selectedPlatforms: updated);
  }

  void setResult(CalculationResult result) {
    state = state.copyWith(result: result, hasDivisionByZeroError: false);
  }

  void setDivisionByZeroError() {
    state = state.copyWith(hasDivisionByZeroError: true, clearResult: true);
  }

  void clearResult() => state = state.copyWith(clearResult: true);

  void reset() => state = const CalculatorFormState();

  void applyDefaults({
    required double electricityRate,
    required double defaultMarginPercent,
    required double defaultPackagingCost,
    required double defaultLaborRate,
    required double defaultTaxPercent,
  }) {
    state = state.copyWith(
      electricityRate: electricityRate,
      desiredMarginPercent: defaultMarginPercent,
      packagingCost: defaultPackagingCost,
      laborRate: defaultLaborRate,
      taxPercent: defaultTaxPercent,
    );
  }
}

final calculatorProvider =
    StateNotifierProvider<CalculatorNotifier, CalculatorFormState>(
  (ref) => CalculatorNotifier(),
);

T? _firstWhereOrNull<T>(Iterable<T> items, bool Function(T) test) {
  for (final item in items) {
    if (test(item)) return item;
  }
  return null;
}

/// Parses a hex color (with or without leading '#', 3 or 6 digits) to 0xRRGGBB,
/// or null if it can't be parsed.
int? _parseHex(String hex) {
  var h = hex.trim().replaceFirst('#', '');
  if (h.length == 3) {
    h = h.split('').map((c) => '$c$c').join();
  }
  if (h.length != 6) return null;
  return int.tryParse(h, radix: 16);
}

/// Euclidean RGB distance between two hex colors; large value if either is
/// unparseable so it loses to any valid match.
double _hexDistance(String a, String b) {
  final ca = _parseHex(a);
  final cb = _parseHex(b);
  if (ca == null || cb == null) return double.maxFinite;
  final dr = ((ca >> 16) & 0xFF) - ((cb >> 16) & 0xFF);
  final dg = ((ca >> 8) & 0xFF) - ((cb >> 8) & 0xFF);
  final db = (ca & 0xFF) - (cb & 0xFF);
  return (dr * dr + dg * dg + db * db).toDouble();
}
