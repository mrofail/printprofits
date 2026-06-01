import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/filament_profile.dart';
import '../../providers/filament_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/color_swatch.dart';
import '../../widgets/spool_level_indicator.dart';
import 'add_filament_screen.dart';

class FilamentsScreen extends ConsumerWidget {
  const FilamentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filaments = ref.watch(filamentProvider);
    final theme = Theme.of(context);

    if (filaments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.colorize, size: 48, color: theme.colorScheme.onSurface.withOpacity(0.3)),
            const SizedBox(height: 12),
            const Text('No filaments yet'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      itemCount: filaments.length,
      itemBuilder: (ctx, i) {
        final f = filaments[i];
        return _FilamentCard(
          filament: f,
          index: i,
          onEdit: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddFilamentScreen(editing: f, editIndex: i)),
          ),
          onDelete: () => _confirmDelete(context, ref, f.displayName, i),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String name, int idx) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Filament'),
        content: Text('Delete "$name"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(filamentProvider.notifier).delete(idx);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _FilamentCard extends StatelessWidget {
  final FilamentProfile filament;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _FilamentCard({
    required this.filament,
    required this.index,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onEdit,
        onLongPress: () => showModalBottomSheet(
          context: context,
          builder: (_) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit'),
                  onTap: () { Navigator.pop(context); onEdit(); },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: AppColors.error),
                  title: const Text('Delete', style: TextStyle(color: AppColors.error)),
                  onTap: () { Navigator.pop(context); onDelete(); },
                ),
              ],
            ),
          ),
        ),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FilamentColorSwatch(colorHex: filament.colorHex, size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(filament.brand, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
                    Text('${filament.material} — ${filament.colorName}',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text('\$${filament.costPerKg.toStringAsFixed(2)}/kg · ${filament.density} g/cm³',
                        style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    SpoolLevelIndicator(
                      remainingGrams: filament.remainingGrams,
                      spoolWeightGrams: filament.spoolWeightGrams,
                    ),
                  ],
                ),
              ),
              if (filament.isSupport)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('SUP', style: theme.textTheme.bodySmall?.copyWith(fontSize: 10, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
