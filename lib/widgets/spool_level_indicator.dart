import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class SpoolLevelIndicator extends StatelessWidget {
  final double remainingGrams;
  final double spoolWeightGrams;

  const SpoolLevelIndicator({
    super.key,
    required this.remainingGrams,
    required this.spoolWeightGrams,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = (remainingGrams / spoolWeightGrams).clamp(0.0, 1.0);
    final isLow = remainingGrams < 100;
    final color = isLow ? AppColors.error : AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${remainingGrams.toStringAsFixed(0)} g remaining',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isLow ? AppColors.error : null,
                    fontWeight: isLow ? FontWeight.w600 : FontWeight.w400,
                  ),
            ),
            if (isLow)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.warning_amber_rounded, size: 12, color: AppColors.error),
                  const SizedBox(width: 2),
                  Text(
                    'Low',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.error, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor: color.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
