import 'package:flutter/material.dart';
import '../models/calculation_result.dart';
import '../theme/app_colors.dart';

class InsightChipRow extends StatelessWidget {
  final CalculationResult result;
  final int printTimeMinutes;
  final double totalFilamentGrams;
  final double purgeWasteGrams;

  const InsightChipRow({
    super.key,
    required this.result,
    required this.printTimeMinutes,
    required this.totalFilamentGrams,
    required this.purgeWasteGrams,
  });

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];

    chips.add(_buildChip(
      context,
      icon: Icons.recycling,
      label: 'Recoup spool in ${result.spoolRecoupUnits} sales',
      color: AppColors.primary,
    ));

    chips.add(_buildChip(
      context,
      icon: Icons.show_chart,
      label: 'Break even at ${result.breakEvenUnits} units',
      color: AppColors.secondary,
    ));

    if (result.marginActualPercent < 20) {
      chips.add(_buildChip(
        context,
        icon: Icons.warning_amber_rounded,
        label: 'Low margin warning',
        color: AppColors.warning,
      ));
    }

    if (printTimeMinutes > 480) {
      chips.add(_buildChip(
        context,
        icon: Icons.schedule,
        label: 'Long print — consider batch runs',
        color: Colors.blue.shade400,
      ));
    }

    if (totalFilamentGrams > 0 &&
        (purgeWasteGrams / totalFilamentGrams) > 0.15) {
      chips.add(_buildChip(
        context,
        icon: Icons.delete_sweep_outlined,
        label: 'High purge waste (${((purgeWasteGrams / totalFilamentGrams) * 100).toStringAsFixed(0)}%)',
        color: Colors.orange.shade400,
      ));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: chips
            .expand((chip) => [chip, const SizedBox(width: 8)])
            .toList()
          ..removeLast(),
      ),
    );
  }

  Widget _buildChip(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
          ),
        ],
      ),
    );
  }
}
