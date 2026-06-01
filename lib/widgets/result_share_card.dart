import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/calculation_result.dart';
import '../theme/app_colors.dart';
import '../utils/currency_formatter.dart';

// DM Sans text style helper for the share card (no BuildContext required)
TextStyle _dmSans({double size = 14, FontWeight weight = FontWeight.w400, Color color = Colors.white}) =>
    GoogleFonts.dmSans(fontSize: size, fontWeight: weight, color: color);

/// Self-contained export widget. Must NOT use Theme.of(context) or MediaQuery.
/// All styling is hard-coded for a consistent dark-mode share card.
class ResultShareCard extends StatelessWidget {
  final CalculationResult result;
  final String modelName;
  final String printerName;
  final String currency;

  const ResultShareCard({
    super.key,
    required this.result,
    required this.modelName,
    required this.printerName,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF0F0F0F);
    const card = Color(0xFF1A1A1A);
    const textPrimary = Colors.white;
    const textDim = Color(0xFF888888);
    const green = AppColors.primary;
    const orange = AppColors.secondary;

    return SizedBox(
      width: 400,
      child: Material(
        color: bg,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      modelName.isNotEmpty ? modelName : 'Print Job',
                      style: _dmSans(size: 18, weight: FontWeight.w700, color: textPrimary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: green.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: green.withOpacity(0.4)),
                    ),
                    child: const Text(
                      'PrintProfit',
                      style: TextStyle(
                        color: green,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                printerName,
                style: _dmSans(size: 12, color: textDim),
              ),
              const SizedBox(height: 16),
              // Key stats grid
              Container(
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _statColumn('Total Cost',
                        CurrencyFormatter.formatCompact(result.totalCost, currency),
                        textPrimary, textDim),
                    _divider(),
                    _statColumn(
                        'Suggested Price',
                        CurrencyFormatter.formatCompact(result.suggestedPricePerUnit, currency),
                        green,
                        textDim),
                    _divider(),
                    _statColumn('Profit',
                        CurrencyFormatter.formatCompact(result.profitPerUnit, currency),
                        orange, textDim),
                    _divider(),
                    _statColumn('Margin',
                        '${result.marginActualPercent.toStringAsFixed(1)}%',
                        result.marginActualPercent >= 20 ? green : AppColors.warning,
                        textDim),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Cost breakdown
              Container(
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'COST BREAKDOWN',
                      style: _dmSans(size: 10, weight: FontWeight.w700, color: textDim),
                    ),
                    const SizedBox(height: 8),
                    if (result.filamentCost > 0)
                      _lineItem('Filament', result.filamentCost, currency, textPrimary, textDim),
                    if (result.electricityCost > 0)
                      _lineItem('Electricity', result.electricityCost, currency, textPrimary, textDim),
                    if (result.laborCost > 0)
                      _lineItem('Labor', result.laborCost, currency, textPrimary, textDim),
                    if (result.failureBuffer > 0)
                      _lineItem('Failure Buffer', result.failureBuffer, currency, textPrimary, textDim),
                    if (result.platformFeeTotal > 0)
                      _lineItem('Platform Fees', result.platformFeeTotal, currency, textPrimary, textDim),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Timestamp
              Text(
                'Generated ${DateFormat('MMM d, y HH:mm').format(DateTime.now())} · PrintProfit',
                style: _dmSans(size: 10, color: textDim),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statColumn(String label, String value, Color valueColor, Color labelColor) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: _dmSans(size: 14, weight: FontWeight.w700, color: valueColor)),
          const SizedBox(height: 2),
          Text(label,
              style: _dmSans(size: 9, color: labelColor),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 32,
        color: Colors.white.withOpacity(0.08),
        margin: const EdgeInsets.symmetric(horizontal: 4),
      );

  Widget _lineItem(
      String label, double value, String currency, Color textColor, Color dimColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: _dmSans(size: 11, color: dimColor)),
          Text(CurrencyFormatter.formatCompact(value, currency), style: _dmSans(size: 11, color: textColor)),
        ],
      ),
    );
  }
}
