import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/printer_profile.dart';
import '../../providers/printer_provider.dart';
import '../../utils/validators.dart';

class AddPrinterScreen extends ConsumerStatefulWidget {
  final PrinterProfile? editing;
  final int? editIndex;

  const AddPrinterScreen({super.key, this.editing, this.editIndex});

  @override
  ConsumerState<AddPrinterScreen> createState() => _AddPrinterScreenState();
}

class _AddPrinterScreenState extends ConsumerState<AddPrinterScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _avgWCtrl;
  late final TextEditingController _peakWCtrl;
  late final TextEditingController _purgeCtrl;
  late final TextEditingController _failureCtrl;
  late final TextEditingController _correctionCtrl;
  late final TextEditingController _notesCtrl;
  late bool _hasAMS;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _avgWCtrl = TextEditingController(text: (e?.avgWattage ?? 220).toStringAsFixed(0));
    _peakWCtrl = TextEditingController(text: (e?.peakWattage ?? 350).toStringAsFixed(0));
    _purgeCtrl = TextEditingController(text: (e?.purgeWastePerColorChangeGrams ?? 0).toStringAsFixed(0));
    _failureCtrl = TextEditingController(text: (e?.defaultFailureRatePercent ?? 2).toStringAsFixed(1));
    _correctionCtrl = TextEditingController(text: (e?.printTimeCorrectionFactor ?? 1.05).toStringAsFixed(2));
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _hasAMS = e?.hasAMS ?? false;
  }

  @override
  void dispose() {
    for (final c in [_nameCtrl, _avgWCtrl, _peakWCtrl, _purgeCtrl, _failureCtrl, _correctionCtrl, _notesCtrl]) c.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final printer = PrinterProfile(
      id: widget.editing?.id ?? const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      avgWattage: double.parse(_avgWCtrl.text),
      peakWattage: double.parse(_peakWCtrl.text),
      hasAMS: _hasAMS,
      purgeWastePerColorChangeGrams: _hasAMS ? (double.tryParse(_purgeCtrl.text) ?? 0) : 0,
      defaultFailureRatePercent: double.parse(_failureCtrl.text),
      printTimeCorrectionFactor: double.parse(_correctionCtrl.text),
      notes: _notesCtrl.text.trim(),
    );

    if (widget.editing != null && widget.editIndex != null) {
      ref.read(printerProvider.notifier).update(widget.editIndex!, printer);
    } else {
      ref.read(printerProvider.notifier).add(printer);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editing == null ? 'Add Printer' : 'Edit Printer'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Printer Name', prefixIcon: Icon(Icons.print)),
              validator: Validators.nonEmpty,
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _avgWCtrl,
                  decoration: const InputDecoration(labelText: 'Avg Wattage', suffixText: 'W'),
                  keyboardType: TextInputType.number,
                  validator: Validators.positiveDouble,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _peakWCtrl,
                  decoration: const InputDecoration(labelText: 'Peak Wattage', suffixText: 'W'),
                  keyboardType: TextInputType.number,
                  validator: Validators.positiveDouble,
                ),
              ),
            ]),
            const SizedBox(height: 16),
            SwitchListTile(
              value: _hasAMS,
              onChanged: (v) => setState(() => _hasAMS = v),
              title: const Text('Has AMS / Multi-material'),
              subtitle: const Text('Enables purge waste calculation'),
              contentPadding: EdgeInsets.zero,
            ),
            if (_hasAMS) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _purgeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Purge waste per color change',
                  suffixText: 'g',
                  helperText: 'Typical: 18g for Bambu AMS',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: Validators.nonNegativeDouble,
              ),
            ],
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _failureCtrl,
                  decoration: const InputDecoration(labelText: 'Failure rate', suffixText: '%'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: Validators.percentRange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _correctionCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Time correction',
                    helperText: '1.05 = +5%',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: Validators.positiveDouble,
                ),
              ),
            ]),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 28),
            ElevatedButton(onPressed: _save, child: const Text('Save Printer')),
          ],
        ),
      ),
    );
  }
}
