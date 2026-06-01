import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/filament_profile.dart';
import '../../providers/filament_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators.dart';
import '../../widgets/color_swatch.dart';

class AddFilamentScreen extends ConsumerStatefulWidget {
  final FilamentProfile? editing;
  final int? editIndex;

  const AddFilamentScreen({super.key, this.editing, this.editIndex});

  @override
  ConsumerState<AddFilamentScreen> createState() => _AddFilamentScreenState();
}

class _AddFilamentScreenState extends ConsumerState<AddFilamentScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _brandCtrl;
  late final TextEditingController _colorNameCtrl;
  late final TextEditingController _costCtrl;
  late final TextEditingController _spoolCtrl;
  late final TextEditingController _remainingCtrl;
  late final TextEditingController _densityCtrl;
  late final TextEditingController _notesCtrl;
  late String _material;
  late String _colorHex;
  late bool _isSupport;

  static const _materials = ['PLA', 'PLA+', 'PETG', 'ABS', 'ASA', 'TPU', 'PA', 'PC', 'PLA-CF', 'PETG-CF', 'PVA', 'HIPS', 'Other'];

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _brandCtrl = TextEditingController(text: e?.brand ?? '');
    _colorNameCtrl = TextEditingController(text: e?.colorName ?? '');
    _costCtrl = TextEditingController(text: e?.costPerKg.toStringAsFixed(2) ?? '');
    _spoolCtrl = TextEditingController(text: (e?.spoolWeightGrams ?? 1000).toStringAsFixed(0));
    _remainingCtrl = TextEditingController(text: (e?.remainingGrams ?? 1000).toStringAsFixed(0));
    _densityCtrl = TextEditingController(text: (e?.density ?? 1.24).toStringAsFixed(2));
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _material = e?.material ?? 'PLA';
    _colorHex = e?.colorHex ?? 'FFFFFF';
    _isSupport = e?.isSupport ?? false;
  }

  @override
  void dispose() {
    for (final c in [_brandCtrl, _colorNameCtrl, _costCtrl, _spoolCtrl, _remainingCtrl, _densityCtrl, _notesCtrl]) c.dispose();
    super.dispose();
  }

  void _pickColor() {
    Color current = Color(int.parse('FF${_colorHex.replaceAll('#', '')}', radix: 16));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pick Color'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: current,
            onColorChanged: (c) => current = c,
            labelTypes: const [],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _colorHex = current.value.toRadixString(16).substring(2).toUpperCase();
              });
              Navigator.pop(ctx);
            },
            child: const Text('Select'),
          ),
        ],
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final filament = FilamentProfile(
      id: widget.editing?.id ?? const Uuid().v4(),
      brand: _brandCtrl.text.trim(),
      material: _material,
      colorName: _colorNameCtrl.text.trim(),
      colorHex: _colorHex,
      costPerKg: double.parse(_costCtrl.text),
      spoolWeightGrams: double.parse(_spoolCtrl.text),
      remainingGrams: double.parse(_remainingCtrl.text),
      density: double.parse(_densityCtrl.text),
      isSupport: _isSupport,
      notes: _notesCtrl.text.trim(),
    );

    if (widget.editing != null && widget.editIndex != null) {
      ref.read(filamentProvider.notifier).update(widget.editIndex!, filament);
    } else {
      ref.read(filamentProvider.notifier).add(filament);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editing == null ? 'Add Filament' : 'Edit Filament'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Color picker row
            Row(
              children: [
                GestureDetector(
                  onTap: _pickColor,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Color(int.parse('FF${_colorHex}', radix: 16)),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: const Icon(Icons.colorize, color: Colors.white, size: 24),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _colorNameCtrl,
                    decoration: const InputDecoration(labelText: 'Color Name'),
                    validator: Validators.nonEmpty,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _brandCtrl,
              decoration: const InputDecoration(labelText: 'Brand'),
              validator: Validators.nonEmpty,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _material,
              decoration: const InputDecoration(labelText: 'Material'),
              items: _materials
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() {
                  _material = v;
                  _densityCtrl.text = FilamentProfile.densityForMaterial(v).toStringAsFixed(2);
                });
              },
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _costCtrl,
                  decoration: const InputDecoration(labelText: 'Cost / kg', prefixText: '\$ '),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: Validators.positiveDouble,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _densityCtrl,
                  decoration: const InputDecoration(labelText: 'Density', suffixText: 'g/cm³'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: Validators.positiveDouble,
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _spoolCtrl,
                  decoration: const InputDecoration(labelText: 'Spool weight', suffixText: 'g'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: Validators.positiveDouble,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _remainingCtrl,
                  decoration: const InputDecoration(labelText: 'Remaining', suffixText: 'g'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: Validators.nonNegativeDouble,
                ),
              ),
            ]),
            const SizedBox(height: 12),
            SwitchListTile(
              value: _isSupport,
              onChanged: (v) => setState(() => _isSupport = v),
              title: const Text('Support / interface material'),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 28),
            ElevatedButton(onPressed: _save, child: const Text('Save Filament')),
          ],
        ),
      ),
    );
  }
}
