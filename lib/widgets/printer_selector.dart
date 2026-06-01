import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/printer_profile.dart';
import '../providers/printer_provider.dart';

class PrinterSelector extends ConsumerWidget {
  final PrinterProfile? selectedPrinter;
  final void Function(PrinterProfile?) onChanged;
  final VoidCallback? onAddPrinter;

  const PrinterSelector({
    super.key,
    required this.selectedPrinter,
    required this.onChanged,
    this.onAddPrinter,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final printers = ref.watch(printerProvider);

    return DropdownButtonFormField<String>(
      value: selectedPrinter?.id,
      isExpanded: true, // items use Expanded; without this the menu shrink-wraps
      // to unbounded width and the Row's Expanded throws during layout.
      decoration: const InputDecoration(
        labelText: 'Printer',
        prefixIcon: Icon(Icons.print),
      ),
      items: [
        ...printers.map((p) => DropdownMenuItem<String>(
              value: p.id,
              child: Row(
                children: [
                  Expanded(child: Text(p.name, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 8),
                  Text(
                    '${p.avgWattage.toInt()}W',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                        ),
                  ),
                ],
              ),
            )),
        DropdownMenuItem<String>(
          value: '__add__',
          child: Row(
            children: [
              const Icon(Icons.add_circle_outline, size: 18),
              const SizedBox(width: 8),
              Text('Add Printer', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
            ],
          ),
        ),
      ],
      onChanged: (id) {
        if (id == '__add__') {
          onAddPrinter?.call();
          return;
        }
        final printer = id != null
            ? printers.firstWhere((p) => p.id == id, orElse: () => printers.first)
            : null;
        onChanged(printer);
      },
    );
  }
}
