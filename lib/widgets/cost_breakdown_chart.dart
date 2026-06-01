import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/calculation_result.dart';
import '../theme/app_colors.dart';
import '../utils/currency_formatter.dart';

class CostBreakdownChart extends StatefulWidget {
  final CalculationResult result;
  final String currency;

  const CostBreakdownChart({
    super.key,
    required this.result,
    required this.currency,
  });

  @override
  State<CostBreakdownChart> createState() => _CostBreakdownChartState();
}

class _CostBreakdownChartState extends State<CostBreakdownChart> {
  int? _touchedIndex;

  List<MapEntry<String, double>> get _nonZeroEntries {
    final result = widget.result;
    final all = <MapEntry<String, double>>[
      MapEntry('Filament', result.filamentCost),
      MapEntry('Purge Waste', result.purgeWasteCost),
      MapEntry('Support', result.supportWasteCost),
      MapEntry('Electricity', result.electricityCost),
      MapEntry('Failure Buffer', result.failureBuffer),
      MapEntry('Labor', result.laborCost),
      MapEntry('Post-Processing', result.postProcessingCost),
      MapEntry('Packaging', result.packagingCost),
      MapEntry('Platform Fees', result.platformFeeTotal),
      MapEntry('Shipping', result.shippingCost),
    ];
    return all.where((e) => e.value > 0.001).toList();
  }

  @override
  Widget build(BuildContext context) {
    final entries = _nonZeroEntries;
    if (entries.isEmpty) {
      return const SizedBox(height: 120, child: Center(child: Text('No cost data')));
    }

    final total = entries.fold(0.0, (sum, e) => sum + e.value);

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        response == null ||
                        response.touchedSection == null) {
                      _touchedIndex = -1;
                      return;
                    }
                    _touchedIndex =
                        response.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              borderData: FlBorderData(show: false),
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: entries.asMap().entries.map((entry) {
                final i = entry.key;
                final isTouched = i == _touchedIndex;
                final color =
                    AppColors.chartColors[i % AppColors.chartColors.length];
                final pct = total > 0 ? (entry.value.value / total) * 100 : 0;
                return PieChartSectionData(
                  color: color,
                  value: entry.value.value,
                  title: isTouched
                      ? '${CurrencyFormatter.formatCompact(entry.value.value, widget.currency)}\n${pct.toStringAsFixed(1)}%'
                      : '',
                  radius: isTouched ? 60 : 50,
                  titleStyle: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: entries.asMap().entries.map((entry) {
            final color =
                AppColors.chartColors[entry.key % AppColors.chartColors.length];
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 4),
                Text(
                  entry.value.key,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}
