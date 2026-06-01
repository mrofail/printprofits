import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/platform_fee.dart';
import '../../providers/calculator_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/filament_provider.dart';
import '../../providers/printer_provider.dart';
import '../../services/calculator_service.dart';
import '../../services/makerworld_service.dart';
import '../../utils/url_parser.dart';
import '../../widgets/filament_slot_card.dart';
import '../../widgets/makerworld_input_field.dart';
import '../../widgets/printer_selector.dart';
import '../../widgets/section_header.dart';
import '../../theme/app_colors.dart';
import '../../utils/currency_formatter.dart';
import '../results/results_screen.dart';

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  final _makerWorldService = MakerWorldService();
  final _scrollCtrl = ScrollController();
  final _modelNameCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();
  final _minutesCtrl = TextEditingController();
  final _electricityCtrl = TextEditingController();
  final _failureCtrl = TextEditingController();
  final _postProcCtrl = TextEditingController();
  final _packagingCtrl = TextEditingController();
  final _laborMinCtrl = TextEditingController();
  final _laborRateCtrl = TextEditingController();
  final _shippingCtrl = TextEditingController();
  final _taxCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController();

  // Manual entry (filament slots, grams, print time, model name) is hidden by
  // default; revealed automatically when extraction fails or the user opts in.
  bool _manualExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncFromState());
  }

  void _syncFromState() {
    final settings = ref.read(settingsProvider);
    final notifier = ref.read(calculatorProvider.notifier);
    notifier.applyDefaults(
      electricityRate: settings.electricityRate,
      defaultMarginPercent: settings.defaultMarginPercent,
      defaultPackagingCost: settings.defaultPackagingCost,
      defaultLaborRate: settings.defaultLaborRate,
      defaultTaxPercent: settings.defaultTaxPercent,
    );

    // Pre-select the last-used printer so a returning user is one paste away.
    final current = ref.read(calculatorProvider);
    if (current.selectedPrinter == null && settings.lastPrinterId != null) {
      final printer = ref.read(printerProvider.notifier).findById(settings.lastPrinterId!);
      if (printer != null) notifier.setPrinter(printer);
    }

    // Seed the single empty slot with the last-used filament.
    if (settings.lastFilamentId != null) {
      final filament = ref.read(filamentProvider.notifier).findById(settings.lastFilamentId!);
      final slots = ref.read(calculatorProvider).filamentSlots;
      if (filament != null &&
          slots.length == 1 &&
          slots.first.filament == null &&
          slots.first.usedGrams == 0) {
        notifier.updateFilamentSlot(0, slots.first.copyWith(filament: filament));
      }
    }

    final state = ref.read(calculatorProvider);
    _modelNameCtrl.text = state.modelName;
    _hoursCtrl.text = (state.rawSlicedMinutes ~/ 60).toString();
    _minutesCtrl.text = (state.rawSlicedMinutes % 60).toString();
    _electricityCtrl.text = state.electricityRate.toStringAsFixed(2);
    _failureCtrl.text = state.failureRate.toStringAsFixed(1);
    _postProcCtrl.text = state.postProcessingCost.toStringAsFixed(2);
    _packagingCtrl.text = state.packagingCost.toStringAsFixed(2);
    _laborMinCtrl.text = state.laborMinutes.toString();
    _laborRateCtrl.text = state.laborRate.toStringAsFixed(2);
    _shippingCtrl.text = state.shippingCost.toStringAsFixed(2);
    _taxCtrl.text = state.taxPercent.toStringAsFixed(1);
    _quantityCtrl.text = state.quantity.toString();
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _modelNameCtrl.dispose();
    _hoursCtrl.dispose();
    _minutesCtrl.dispose();
    _electricityCtrl.dispose();
    _failureCtrl.dispose();
    _postProcCtrl.dispose();
    _packagingCtrl.dispose();
    _laborMinCtrl.dispose();
    _laborRateCtrl.dispose();
    _shippingCtrl.dispose();
    _taxCtrl.dispose();
    _quantityCtrl.dispose();
    super.dispose();
  }

  void _updatePrintTime() {
    final h = int.tryParse(_hoursCtrl.text) ?? 0;
    final m = int.tryParse(_minutesCtrl.text) ?? 0;
    ref.read(calculatorProvider.notifier).setRawSlicedMinutes(h * 60 + m);
  }

  /// Builds the trust-building chip text, e.g.
  /// "MagSafe Station · 165g · 4.8h · 3 colors". Null parts are omitted so we
  /// never display a fabricated value.
  String _buildSummary(MakerWorldData data) {
    final parts = <String>[];
    if (data.modelName != null && data.modelName!.isNotEmpty) {
      parts.add(data.modelName!);
    }
    if (data.totalWeightGrams != null) {
      parts.add('${data.totalWeightGrams!.toStringAsFixed(0)}g');
    }
    if (data.printTimeMinutes != null && data.printTimeMinutes! > 0) {
      parts.add('${(data.printTimeMinutes! / 60).toStringAsFixed(1)}h');
    }
    if (data.colorCount != null) {
      parts.add('${data.colorCount} color${data.colorCount == 1 ? '' : 's'}');
    }
    return parts.join(' · ');
  }

  Future<void> _fetchMakerWorld(String url) async {
    final notifier = ref.read(calculatorProvider.notifier);
    notifier.setMakerWorldLoading(true);
    notifier.setMakerWorldError(null);

    try {
      final source = UrlParser.detectSource(url);
      if (source == ModelSource.makerWorld) {
        final data = await _makerWorldService.fetchMakerWorld(url);
        final name = data.modelName ?? '';
        notifier.setModelName(name);
        notifier.setProfileName(data.profileName ?? '');
        notifier.setThumbnailUrl(data.thumbnailUrl ?? '');
        notifier.setMakerWorldUrl(url);
        notifier.setMakerWorldSummary(_buildSummary(data));
        _modelNameCtrl.text = name;

        // Auto-populate filament slots + auto-match to saved profiles.
        final available = ref.read(filamentProvider);
        final lastFilamentId = ref.read(settingsProvider).lastFilamentId;
        notifier.populateFromMakerWorld(data, available, lastFilamentId);

        // Only set print time when we actually got one; otherwise leave the
        // field empty for manual entry rather than zeroing it.
        if (data.printTimeMinutes != null && data.printTimeMinutes! > 0) {
          notifier.setRawSlicedMinutes(data.printTimeMinutes!);
          _hoursCtrl.text = (data.printTimeMinutes! ~/ 60).toString();
          _minutesCtrl.text = (data.printTimeMinutes! % 60).toString();
        }

        // Happy path: extraction succeeded → keep manual entry collapsed.
        // If we got no usable filament data, reveal manual entry to fix it.
        final gotFilament = data.filaments.any((f) => (f.weightGrams ?? 0) > 0);
        if (mounted) setState(() => _manualExpanded = !gotFilament);
      } else if (source == ModelSource.thingiverse) {
        final data = await _makerWorldService.fetchThingiverse(url);
        notifier.setModelName(data.modelName);
        notifier.setThumbnailUrl(data.thumbnailUrl);
        notifier.setMakerWorldUrl(url);
        notifier.setMakerWorldSummary(data.modelName);
        _modelNameCtrl.text = data.modelName;
        // Thingiverse has no filament data → manual entry needed.
        if (mounted) setState(() => _manualExpanded = true);
      }
    } catch (e) {
      notifier.setMakerWorldError(e.toString().replaceFirst('Exception: ', ''));
      // Extraction failed → reveal manual fields so the user can proceed.
      if (mounted) setState(() => _manualExpanded = true);
    } finally {
      notifier.setMakerWorldLoading(false);
    }
  }

  /// Sum of (used + support) grams × cost/kg across assigned slots.
  double _filamentCost(CalculatorFormState state) {
    double total = 0;
    for (final slot in state.filamentSlots) {
      final f = slot.filament;
      if (f == null) continue;
      total += (slot.usedGrams + slot.supportGrams) / 1000.0 * f.costPerKg;
    }
    return total;
  }

  void _calculate() {
    final state = ref.read(calculatorProvider);

    // Honest pricing guard: never show a price built on zero filament cost.
    if (_filamentCost(state) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Add filament cost to see pricing'),
        duration: Duration(seconds: 3),
      ));
      return;
    }

    HapticFeedback.mediumImpact();

    // Remember last-used printer + filament for next session.
    final settings = ref.read(settingsProvider.notifier);
    if (state.selectedPrinter != null) {
      settings.setLastPrinter(state.selectedPrinter!.id);
    }
    final firstFilament =
        state.filamentSlots.firstWhere((s) => s.filament != null,
            orElse: () => const FilamentSlotInput());
    if (firstFilament.filament != null) {
      settings.setLastFilament(firstFilament.filament!.id);
    }

    try {
      final input = CalculationInput(
        printer: state.selectedPrinter,
        filamentSlots: state.filamentSlots,
        rawPrintTimeMinutes: state.rawSlicedMinutes,
        useCorrection: state.useCorrection,
        electricityRatePerKwh: state.electricityRate,
        failureRatePercent: state.failureRate,
        postProcessingCost: state.postProcessingCost,
        packagingCost: state.packagingCost,
        laborEnabled: state.laborEnabled,
        laborMinutes: state.laborMinutes,
        laborRatePerHour: state.laborRate,
        platforms: state.selectedPlatforms,
        shippingCost: state.shippingCost,
        taxPercent: state.taxPercent,
        desiredMarginPercent: state.desiredMarginPercent,
        quantityToProduce: state.quantity,
      );

      final result = calculatorService.calculate(input);
      ref.read(calculatorProvider.notifier).setResult(result);

      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ResultsScreen()),
      );
    } on ArgumentError catch (e) {
      ref.read(calculatorProvider.notifier).setDivisionByZeroError();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.message.toString()),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 5),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(calculatorProvider);
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);
    final sym = CurrencyFormatter.symbol(settings.currency);
    final hasFilamentCost = _filamentCost(state) > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PrintProfit'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset form',
            onPressed: () {
              ref.read(calculatorProvider.notifier).reset();
              _syncFromState();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            controller: _scrollCtrl,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            children: [
              // ── Model link (PRIMARY input: paste → Calculate) ─────────
              SectionHeader(
                title: 'Paste model link',
                child: MakerWorldInputField(
                  initialUrl: state.makerWorldUrl,
                  isLoading: state.isLoadingMakerWorld,
                  isSuccess: state.thumbnailUrl.isNotEmpty ||
                      state.makerWorldSummary.isNotEmpty,
                  errorMessage: state.makerWorldError,
                  loadedModelName: state.modelName.isNotEmpty ? state.modelName : null,
                  loadedSummary: state.makerWorldSummary.isNotEmpty
                      ? state.makerWorldSummary
                      : null,
                  onSubmitted: _fetchMakerWorld,
                  onClear: () {
                    ref.read(calculatorProvider.notifier)
                      ..setMakerWorldUrl('')
                      ..setThumbnailUrl('')
                      ..setModelName('')
                      ..setProfileName('')
                      ..setMakerWorldSummary('')
                      ..setMakerWorldError(null);
                    _modelNameCtrl.clear();
                    setState(() => _manualExpanded = false);
                  },
                ),
              ),
              const SizedBox(height: 20),

              // ── Printer selector ──────────────────────────────────────
              PrinterSelector(
                selectedPrinter: state.selectedPrinter,
                onChanged: (p) {
                  ref.read(calculatorProvider.notifier).setPrinter(p);
                  if (p != null) {
                    ref.read(settingsProvider.notifier).setLastPrinter(p.id);
                  }
                },
                onAddPrinter: () => Navigator.pushNamed(context, '/add-printer'),
              ),
              const SizedBox(height: 20),

              // ── Profit margin (kept visible: one tap to a price) ──────
              SectionHeader(
                title: 'Profit Margin',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Desired profit margin',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w500)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${state.desiredMarginPercent.toStringAsFixed(0)}%',
                            style: const TextStyle(
                                color: AppColors.primary, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: state.desiredMarginPercent.clamp(0, 200),
                      min: 0,
                      max: 200,
                      divisions: 40,
                      onChanged: (v) =>
                          ref.read(calculatorProvider.notifier).setDesiredMargin(v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ── Manual entry / adjust (collapsed; auto-opens on failure) ─
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  // Re-keyed on the flag so initiallyExpanded re-applies when
                  // extraction fails (auto-reveal) or succeeds (auto-collapse).
                  key: ValueKey('manual_$_manualExpanded'),
                  initiallyExpanded: _manualExpanded,
                  title: const Text('Manual entry / adjust'),
                  subtitle: Text(
                    'Filament, grams, print time, model name',
                    style: theme.textTheme.bodySmall,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    _buildModelName(),
                    const SizedBox(height: 8),
                    _buildFilament(theme, state),
                    const SizedBox(height: 8),
                    _buildPrintTime(theme, state),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ── Advanced (collapsed by default) ───────────────────────
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  title: const Text('Advanced'),
                  subtitle: Text(
                    'Costs, labor, platforms, tax, shipping',
                    style: theme.textTheme.bodySmall,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    _buildCosts(theme, sym),
                    const SizedBox(height: 16),
                    _buildSelling(theme, sym, state),
                  ],
                ),
              ),
            ],
          ),
          // ── Sticky Calculate button ────────────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 12, offset: const Offset(0, -4))],
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!hasFilamentCost) ...[
                    Text(
                      'Add filament cost to see pricing',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: AppColors.error, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                  ],
                  ElevatedButton(
                    onPressed: _calculate,
                    child: const Text('Calculate'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModelName() {
    return TextFormField(
      controller: _modelNameCtrl,
      decoration: const InputDecoration(
        labelText: 'Model Name',
        prefixIcon: Icon(Icons.label_outline),
      ),
      onChanged: (v) => ref.read(calculatorProvider.notifier).setModelName(v),
    );
  }

  Widget _buildFilament(ThemeData theme, CalculatorFormState state) {
    return SectionHeader(
      title: 'Filament',
      trailing: state.filamentSlots.length < 16
          ? TextButton.icon(
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Slot', style: TextStyle(fontSize: 12)),
              onPressed: () =>
                  ref.read(calculatorProvider.notifier).addFilamentSlot(),
            )
          : null,
      child: Column(
        children: [
          ...state.filamentSlots.asMap().entries.map((e) => FilamentSlotCard(
                key: ValueKey('slot_${e.key}'),
                index: e.key,
                slot: e.value,
                hasAMS: state.selectedPrinter?.hasAMS ?? false,
                onChanged: (slot) => ref
                    .read(calculatorProvider.notifier)
                    .updateFilamentSlot(e.key, slot),
                onRemove: state.filamentSlots.length > 1
                    ? () => ref.read(calculatorProvider.notifier).removeFilamentSlot(e.key)
                    : null,
              )),
          if ((state.selectedPrinter?.hasAMS ?? false) &&
              state.filamentSlots.where((s) => s.filament != null).length > 1)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 14, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '~${((state.filamentSlots.where((s) => s.filament != null).length - 1) * (state.selectedPrinter?.purgeWastePerColorChangeGrams ?? 18)).toStringAsFixed(0)}g purge waste added (AMS color changes)',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPrintTime(ThemeData theme, CalculatorFormState state) {
    return SectionHeader(
      title: 'Print Time',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _hoursCtrl,
                  decoration: const InputDecoration(labelText: 'Hours', suffixText: 'h'),
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _updatePrintTime(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _minutesCtrl,
                  decoration: const InputDecoration(labelText: 'Minutes', suffixText: 'm'),
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _updatePrintTime(),
                ),
              ),
            ],
          ),
          if (state.selectedPrinter != null) ...[
            const SizedBox(height: 10),
            SwitchListTile(
              value: state.useCorrection,
              onChanged: (v) =>
                  ref.read(calculatorProvider.notifier).setUseCorrection(v),
              title: const Text('Apply printer time correction'),
              subtitle: Text(
                state.useCorrection
                    ? 'Corrected: ${CurrencyFormatter.formatMinutes(state.correctedPrintMinutes)} (+${((state.selectedPrinter!.printTimeCorrectionFactor - 1) * 100).toStringAsFixed(0)}%)'
                    : 'Using raw slicer time',
                style: theme.textTheme.bodySmall,
              ),
              contentPadding: EdgeInsets.zero,
              dense: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCosts(ThemeData theme, String sym) {
    return SectionHeader(
      title: 'Costs',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _electricityCtrl,
                  decoration: InputDecoration(
                    labelText: 'Electricity rate',
                    prefixText: '$sym ',
                    suffixText: '/kWh',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (v) {
                    final d = double.tryParse(v);
                    if (d != null) ref.read(calculatorProvider.notifier).setElectricityRate(d);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _failureCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Failure rate',
                    suffixText: '%',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (v) {
                    final d = double.tryParse(v);
                    if (d != null) ref.read(calculatorProvider.notifier).setFailureRate(d);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _postProcCtrl,
                  decoration: InputDecoration(
                    labelText: 'Post-processing',
                    prefixText: '$sym ',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (v) {
                    final d = double.tryParse(v) ?? 0;
                    ref.read(calculatorProvider.notifier).setPostProcessingCost(d);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _packagingCtrl,
                  decoration: InputDecoration(
                    labelText: 'Packaging',
                    prefixText: '$sym ',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (v) {
                    final d = double.tryParse(v) ?? 0;
                    ref.read(calculatorProvider.notifier).setPackagingCost(d);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Consumer(builder: (context, ref, _) {
            final state = ref.watch(calculatorProvider);
            return Column(
              children: [
                SwitchListTile(
                  value: state.laborEnabled,
                  onChanged: (v) =>
                      ref.read(calculatorProvider.notifier).setLaborEnabled(v),
                  title: const Text('Include labor cost'),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                ),
                if (state.laborEnabled) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _laborMinCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Labor time',
                            suffixText: 'min',
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (v) {
                            final n = int.tryParse(v) ?? 0;
                            ref.read(calculatorProvider.notifier).setLaborMinutes(n);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _laborRateCtrl,
                          decoration: InputDecoration(
                            labelText: 'Rate',
                            prefixText: '$sym ',
                            suffixText: '/hr',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (v) {
                            final d = double.tryParse(v) ?? 0;
                            ref.read(calculatorProvider.notifier).setLaborRate(d);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSelling(ThemeData theme, String sym, CalculatorFormState state) {
    return SectionHeader(
      title: 'Selling',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Platforms', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...PlatformFee.defaults().map((platform) {
            final isSelected = state.selectedPlatforms
                .any((p) => p.platform == platform.platform);
            return CheckboxListTile(
              value: isSelected,
              onChanged: (_) => ref
                  .read(calculatorProvider.notifier)
                  .togglePlatform(platform),
              title: Text(platform.platform),
              subtitle: Text(
                platform.feeDescription,
                style: theme.textTheme.bodySmall,
              ),
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
            );
          }),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _shippingCtrl,
                  decoration: InputDecoration(
                    labelText: 'Shipping',
                    prefixText: '$sym ',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (v) {
                    final d = double.tryParse(v) ?? 0;
                    ref.read(calculatorProvider.notifier).setShippingCost(d);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _taxCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Tax / HST',
                    suffixText: '%',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (v) {
                    final d = double.tryParse(v) ?? 0;
                    ref.read(calculatorProvider.notifier).setTaxPercent(d);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _quantityCtrl,
            decoration: const InputDecoration(
              labelText: 'Quantity to produce',
              helperText: 'For bulk pricing calculations',
            ),
            keyboardType: TextInputType.number,
            onChanged: (v) {
              final n = int.tryParse(v) ?? 1;
              ref.read(calculatorProvider.notifier).setQuantity(n);
            },
          ),
        ],
      ),
    );
  }
}
