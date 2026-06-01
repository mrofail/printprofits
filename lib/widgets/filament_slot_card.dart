import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/filament_profile.dart';
import '../providers/filament_provider.dart';
import '../providers/calculator_provider.dart';
import 'color_swatch.dart';

class FilamentSlotCard extends ConsumerStatefulWidget {
  final int index;
  final FilamentSlotInput slot;
  final bool hasAMS;
  final VoidCallback? onRemove;
  final void Function(FilamentSlotInput) onChanged;

  const FilamentSlotCard({
    super.key,
    required this.index,
    required this.slot,
    required this.hasAMS,
    required this.onChanged,
    this.onRemove,
  });

  @override
  ConsumerState<FilamentSlotCard> createState() => _FilamentSlotCardState();
}

class _FilamentSlotCardState extends ConsumerState<FilamentSlotCard> {
  late final TextEditingController _gramsCtrl;
  late final TextEditingController _supportCtrl;
  bool _showSupport = false;

  @override
  void initState() {
    super.initState();
    _gramsCtrl = TextEditingController(
      text: widget.slot.usedGrams > 0 ? widget.slot.usedGrams.toStringAsFixed(1) : '',
    );
    _supportCtrl = TextEditingController(
      text: widget.slot.supportGrams > 0 ? widget.slot.supportGrams.toStringAsFixed(1) : '',
    );
    _showSupport = widget.slot.supportGrams > 0;
  }

  @override
  void didUpdateWidget(covariant FilamentSlotCard old) {
    super.didUpdateWidget(old);
    // When the slot is repopulated programmatically (e.g. MakerWorld import),
    // sync the controllers. Guard on value-changed so we never stomp the user's
    // cursor while they're typing (their own edits already match the field).
    final grams = widget.slot.usedGrams > 0
        ? widget.slot.usedGrams.toStringAsFixed(1)
        : '';
    if (grams != _gramsCtrl.text) _gramsCtrl.text = grams;

    final support = widget.slot.supportGrams > 0
        ? widget.slot.supportGrams.toStringAsFixed(1)
        : '';
    if (support != _supportCtrl.text) _supportCtrl.text = support;
    if (widget.slot.supportGrams > 0 && !_showSupport) {
      _showSupport = true;
    }
  }

  @override
  void dispose() {
    _gramsCtrl.dispose();
    _supportCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filaments = ref.watch(filamentProvider);
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (widget.hasAMS)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'AMS ${widget.index + 1}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                Expanded(
                  child: Text(
                    'Slot ${widget.index + 1}',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                if (widget.onRemove != null)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: widget.onRemove,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            // Filament picker
            DropdownButtonFormField<String>(
              value: widget.slot.filament?.id,
              isExpanded: true, // items use Expanded; required to avoid an
              // unbounded-width RenderFlex crash during layout.
              decoration: InputDecoration(
                labelText: 'Filament',
                prefixIcon: widget.slot.filament != null
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: FilamentColorSwatch(colorHex: widget.slot.filament!.colorHex),
                      )
                    : const Icon(Icons.colorize),
              ),
              items: filaments
                  .map((f) => DropdownMenuItem<String>(
                        value: f.id,
                        child: Row(
                          children: [
                            FilamentColorSwatch(colorHex: f.colorHex, size: 14),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(f.displayName, overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ),
                      ))
                  .toList(),
              onChanged: (id) {
                FilamentProfile? selected;
                if (id != null) {
                  selected = filaments.firstWhere((f) => f.id == id);
                }
                widget.onChanged(widget.slot.copyWith(filament: selected));
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _gramsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Used (g)',
                      suffixText: 'g',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (v) {
                      final g = double.tryParse(v) ?? 0;
                      widget.onChanged(widget.slot.copyWith(usedGrams: g));
                    },
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => setState(() => _showSupport = !_showSupport),
                  icon: Icon(_showSupport ? Icons.remove : Icons.add, size: 16),
                  label: const Text('Support', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            if (_showSupport) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: _supportCtrl,
                decoration: const InputDecoration(
                  labelText: 'Support material (g)',
                  suffixText: 'g',
                  helperText: 'Support material used for this slot',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (v) {
                  final g = double.tryParse(v) ?? 0;
                  widget.onChanged(widget.slot.copyWith(supportGrams: g));
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
