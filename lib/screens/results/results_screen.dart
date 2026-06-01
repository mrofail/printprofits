import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/print_job.dart';
import '../../models/filament_slot.dart';
import '../../providers/calculator_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/share_card_service.dart';
import '../../services/spool_tracker_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/cost_breakdown_chart.dart';
import '../../widgets/insight_chip_row.dart';
import '../../widgets/color_swatch.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:uuid/uuid.dart';

class ResultsScreen extends ConsumerWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calculatorProvider);
    final settings = ref.watch(settingsProvider);
    final result = state.result;
    final theme = Theme.of(context);
    final currency = settings.currency;
    final sym = CurrencyFormatter.symbol(currency);

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Results')),
        body: const Center(child: Text('No calculation result. Go back and calculate.')),
      );
    }

    final totalFilamentGrams = state.filamentSlots.fold<double>(
      0, (sum, s) => sum + s.usedGrams + s.supportGrams);

    return Scaffold(
      appBar: AppBar(
        title: Text(state.modelName.isNotEmpty ? state.modelName : 'Results'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit inputs',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: ListView(
        children: [
          // ── Thumbnail / header ──────────────────────────────────────
          if (state.thumbnailUrl.isNotEmpty)
            AspectRatio(
              aspectRatio: 16 / 7,
              child: CachedNetworkImage(
                imageUrl: state.thumbnailUrl,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── What was extracted ─────────────────────────────────
                if (state.makerWorldUrl.isNotEmpty ||
                    state.filamentSlots.any((s) => s.extractedColorHex != null))
                  ...[
                  _extractedCard(context, state, sym, totalFilamentGrams),
                  const SizedBox(height: 16),
                ],

                // ── Cost breakdown card ────────────────────────────────
                _card(
                  context,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cost Breakdown',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      _lineItem(context, 'Filament', result.filamentCost, sym),
                      if (result.purgeWasteCost > 0)
                        _lineItem(context, 'Purge waste (AMS)', result.purgeWasteCost, sym),
                      if (result.supportWasteCost > 0)
                        _lineItem(context, 'Support material', result.supportWasteCost, sym),
                      _lineItem(context, 'Electricity', result.electricityCost, sym),
                      if (result.failureBuffer > 0)
                        _lineItem(context, 'Failure buffer', result.failureBuffer, sym),
                      if (result.laborCost > 0)
                        _lineItem(context, 'Labor', result.laborCost, sym),
                      if (result.postProcessingCost > 0)
                        _lineItem(context, 'Post-processing', result.postProcessingCost, sym),
                      if (result.packagingCost > 0)
                        _lineItem(context, 'Packaging', result.packagingCost, sym),
                      if (result.platformFeeTotal > 0)
                        _lineItem(context, 'Platform fees', result.platformFeeTotal, sym),
                      if (result.shippingCost > 0)
                        _lineItem(context, 'Shipping', result.shippingCost, sym),
                      const Divider(height: 20),
                      _lineItem(context, 'TOTAL COST', result.totalCost, sym, bold: true),
                      const SizedBox(height: 12),
                      _priceHighlight(context, 'SUGGESTED PRICE', result.suggestedPricePerUnit, currency, AppColors.primary),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _priceHighlight(context, 'PROFIT / UNIT', result.profitPerUnit, currency, AppColors.secondary),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: (result.marginActualPercent >= 20 ? AppColors.primary : AppColors.warning).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${result.marginActualPercent.toStringAsFixed(1)}% margin',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: result.marginActualPercent >= 20
                                    ? AppColors.primary
                                    : AppColors.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── Pie chart ──────────────────────────────────────────
                _card(
                  context,
                  child: CostBreakdownChart(result: result, currency: currency),
                ),
                const SizedBox(height: 16),

                // ── Insight chips ──────────────────────────────────────
                InsightChipRow(
                  result: result,
                  printTimeMinutes: state.rawSlicedMinutes,
                  totalFilamentGrams: totalFilamentGrams,
                  purgeWasteGrams: result.purgeWasteCost > 0
                      ? totalFilamentGrams * 0.1
                      : 0,
                ),
                const SizedBox(height: 16),

                // ── Bulk section ───────────────────────────────────────
                if (state.quantity > 1)
                  _card(
                    context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bulk: ${state.quantity} units',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        _lineItem(context, 'Total production cost', result.bulkTotalCost, sym),
                        _lineItem(context, 'Total revenue at suggested price', result.bulkSuggestedRevenue, sym),
                        _lineItem(
                          context,
                          'Total profit',
                          result.bulkSuggestedRevenue - result.bulkTotalCost,
                          sym,
                          bold: true,
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 20),

                // ── Action buttons ─────────────────────────────────────
                ElevatedButton.icon(
                  onPressed: () async {
                    HapticFeedback.mediumImpact();
                    try {
                      await ShareCardService.shareResult(
                        context: context,
                        result: result,
                        modelName: state.modelName,
                        printerName: state.selectedPrinter?.name ?? 'Unknown Printer',
                        currency: currency,
                      );
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Share failed: $e')));
                      }
                    }
                  },
                  icon: const Icon(Icons.share),
                  label: const Text('Share'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    _saveToHistory(context, ref);
                  },
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save to History'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Edit Inputs'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          ref.read(calculatorProvider.notifier).reset();
                          Navigator.pop(context);
                        },
                        child: const Text('New Calculation'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _saveToHistory(BuildContext context, WidgetRef ref) {
    final state = ref.read(calculatorProvider);
    final result = state.result;
    if (result == null) return;

    final slots = state.filamentSlots
        .where((s) => s.filament != null)
        .map((s) => FilamentSlot(
              filamentId: s.filament!.id,
              usedGrams: s.usedGrams,
              supportGrams: s.supportGrams,
              isAMSSlot: state.selectedPrinter?.hasAMS ?? false,
              filamentName: s.filament!.displayName,
              colorHex: s.filament!.colorHex,
              costPerKg: s.filament!.costPerKg,
            ))
        .toList();

    final job = PrintJob(
      id: const Uuid().v4(),
      modelName: state.modelName.isNotEmpty ? state.modelName : 'Unnamed Print',
      makerWorldUrl: state.makerWorldUrl,
      thumbnailUrl: state.thumbnailUrl,
      printerId: state.selectedPrinter?.id ?? '',
      printerName: state.selectedPrinter?.name ?? 'Unknown',
      filamentSlots: slots,
      printTimeMinutes: state.correctedPrintMinutes,
      rawSlicedTimeMinutes: state.rawSlicedMinutes,
      electricityCostPerKwh: state.electricityRate,
      failureRatePercent: state.failureRate,
      postProcessingCost: state.postProcessingCost,
      packagingCost: state.packagingCost,
      laborMinutes: state.laborMinutes,
      laborRatePerHour: state.laborRate,
      platformFees: state.selectedPlatforms,
      shippingCost: state.shippingCost,
      taxPercent: state.taxPercent,
      desiredMarginPercent: state.desiredMarginPercent,
      quantityToProduce: state.quantity,
      createdAt: DateTime.now(),
      result: result,
    );

    ref.read(historyProvider.notifier).add(job);
    SpoolTrackerService().decrementSpools(job);
    ref.read(settingsProvider.notifier).incrementJobCount();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Saved to history'),
        backgroundColor: AppColors.primary,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Widget _extractedCard(BuildContext context, CalculatorFormState state,
      String sym, double totalGrams) {
    final theme = Theme.of(context);
    return _card(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Extracted from link',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (state.modelName.isNotEmpty)
            Text(state.modelName,
                style: theme.textTheme.bodyLarge
                    ?.copyWith(fontWeight: FontWeight.w600)),
          if (state.profileName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('Profile: ${state.profileName}',
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6))),
            ),
          const Divider(height: 20),
          // Per-color breakdown: swatch + grams + that color's cost.
          ...state.filamentSlots.map((s) {
            final hex = s.extractedColorHex ?? s.filament?.colorHex ?? '888888';
            final costPerKg = s.filament?.costPerKg ?? 0;
            final cost = s.usedGrams / 1000.0 * costPerKg;
            final label = s.filament?.displayName ??
                s.extractedColorName ??
                s.extractedColorHex ??
                'Unmatched color';
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  FilamentColorSwatch(colorHex: hex, size: 16),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(label,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium),
                  ),
                  Text('${s.usedGrams.toStringAsFixed(0)}g',
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7))),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 64,
                    child: Text('$sym${cost.toStringAsFixed(2)}',
                        textAlign: TextAlign.right,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            );
          }),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${totalGrams.toStringAsFixed(0)} g total',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              Text(CurrencyFormatter.formatMinutes(state.rawSlicedMinutes),
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }

  Widget _lineItem(BuildContext context, String label, double value, String sym,
      {bool bold = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              color: bold ? theme.colorScheme.onSurface : theme.colorScheme.onSurface.withOpacity(0.75),
            ),
          ),
          Text(
            '$sym${value.toStringAsFixed(2)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceHighlight(BuildContext context, String label, double value,
      String currency, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1),
        ),
        Text(
          CurrencyFormatter.formatCompact(value, currency),
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: color),
        ),
      ],
    );
  }
}
