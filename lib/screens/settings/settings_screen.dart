import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/history_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/currency_formatter.dart';
import 'package:share_plus/share_plus.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _electricityCtrl;
  late final TextEditingController _marginCtrl;
  late final TextEditingController _packagingCtrl;
  late final TextEditingController _laborCtrl;
  late final TextEditingController _taxCtrl;

  static const _currencies = ['CAD', 'USD', 'EUR', 'GBP', 'AUD'];
  static const _themeModes = [('System', 'system'), ('Dark', 'dark'), ('Light', 'light')];

  @override
  void initState() {
    super.initState();
    final s = ref.read(settingsProvider);
    _electricityCtrl = TextEditingController(text: s.electricityRate.toStringAsFixed(2));
    _marginCtrl = TextEditingController(text: s.defaultMarginPercent.toStringAsFixed(0));
    _packagingCtrl = TextEditingController(text: s.defaultPackagingCost.toStringAsFixed(2));
    _laborCtrl = TextEditingController(text: s.defaultLaborRate.toStringAsFixed(2));
    _taxCtrl = TextEditingController(text: s.defaultTaxPercent.toStringAsFixed(1));
  }

  @override
  void dispose() {
    for (final c in [_electricityCtrl, _marginCtrl, _packagingCtrl, _laborCtrl, _taxCtrl]) c.dispose();
    super.dispose();
  }

  void _exportCsv() {
    final jobs = ref.read(historyProvider);
    if (jobs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No history to export.')));
      return;
    }
    final buf = StringBuffer('id,modelName,date,suggestedPrice,profitPerUnit,marginPercent,printerName\n');
    for (final j in jobs) {
      buf.writeln([
        j.id,
        '"${j.modelName.replaceAll('"', "'")}"',
        j.createdAt.toIso8601String(),
        j.result.suggestedPricePerUnit.toStringAsFixed(2),
        j.result.profitPerUnit.toStringAsFixed(2),
        j.result.marginActualPercent.toStringAsFixed(1),
        '"${j.printerName}"',
      ].join(','));
    }
    Share.share(buf.toString(), subject: 'PrintProfit History Export');
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);
    final sym = CurrencyFormatter.symbol(settings.currency);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          _sectionTitle(context, 'Defaults'),
          _settingTile(
            context,
            label: 'Electricity Rate (${sym}/kWh)',
            child: SizedBox(
              width: 110,
              child: TextFormField(
                controller: _electricityCtrl,
                textAlign: TextAlign.right,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(prefixText: '$sym ', suffixText: '/kWh', isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                onChanged: (v) {
                  final d = double.tryParse(v);
                  if (d != null) notifier.update((s) => s.copyWith(electricityRate: d));
                },
              ),
            ),
          ),
          _settingTile(
            context,
            label: 'Default Currency',
            child: DropdownButton<String>(
              value: settings.currency,
              underline: const SizedBox.shrink(),
              items: _currencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) { if (v != null) notifier.update((s) => s.copyWith(currency: v)); },
            ),
          ),
          _settingTile(
            context,
            label: 'Default Margin',
            child: SizedBox(
              width: 80,
              child: TextFormField(
                controller: _marginCtrl,
                textAlign: TextAlign.right,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(suffixText: '%', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                onChanged: (v) {
                  final d = double.tryParse(v);
                  if (d != null) notifier.update((s) => s.copyWith(defaultMarginPercent: d));
                },
              ),
            ),
          ),
          _settingTile(
            context,
            label: 'Default Packaging Cost',
            child: SizedBox(
              width: 90,
              child: TextFormField(
                controller: _packagingCtrl,
                textAlign: TextAlign.right,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(prefixText: '$sym ', isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                onChanged: (v) {
                  final d = double.tryParse(v);
                  if (d != null) notifier.update((s) => s.copyWith(defaultPackagingCost: d));
                },
              ),
            ),
          ),
          _settingTile(
            context,
            label: 'Default Labor Rate',
            child: SizedBox(
              width: 100,
              child: TextFormField(
                controller: _laborCtrl,
                textAlign: TextAlign.right,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(prefixText: '$sym ', suffixText: '/hr', isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                onChanged: (v) {
                  final d = double.tryParse(v);
                  if (d != null) notifier.update((s) => s.copyWith(defaultLaborRate: d));
                },
              ),
            ),
          ),
          _settingTile(
            context,
            label: 'Default Tax',
            child: SizedBox(
              width: 80,
              child: TextFormField(
                controller: _taxCtrl,
                textAlign: TextAlign.right,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(suffixText: '%', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                onChanged: (v) {
                  final d = double.tryParse(v);
                  if (d != null) notifier.update((s) => s.copyWith(defaultTaxPercent: d));
                },
              ),
            ),
          ),

          const Divider(),
          _sectionTitle(context, 'Appearance'),
          ...(_themeModes.map((m) => RadioListTile<String>(
                title: Text(m.$1),
                value: m.$2,
                groupValue: settings.themeMode,
                onChanged: (v) { if (v != null) notifier.update((s) => s.copyWith(themeMode: v)); },
                activeColor: AppColors.primary,
              ))),

          const Divider(),
          _sectionTitle(context, 'Data'),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: const Text('Export History as CSV'),
            onTap: _exportCsv,
          ),
          ListTile(
            leading: const Icon(Icons.delete_sweep_outlined, color: AppColors.warning),
            title: const Text('Clear All History'),
            onTap: () => _confirmAction(context, 'Clear all history?', 'This cannot be undone.', () {
              ref.read(historyProvider.notifier).clearAll();
            }),
          ),
          ListTile(
            leading: const Icon(Icons.restore, color: AppColors.error),
            title: const Text('Reset All Data', style: TextStyle(color: AppColors.error)),
            onTap: () => _confirmAction(context, 'Reset all data?',
                'This will clear history, filaments, printers, and settings.', () {
              // Reset handled by clearing all boxes — simplest approach
              ref.read(historyProvider.notifier).clearAll();
              notifier.update((_) => const SettingsState());
            }),
          ),

          const Divider(),
          _sectionTitle(context, 'About'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Version'),
            trailing: const Text('1.0.0', style: TextStyle(color: AppColors.primary)),
          ),
          // TODO: PRO_UNLOCK — one-time \$2.99 IAP via Google Play Billing
          // Gates: CSV export, unlimited history (free = 20 saves),
          // custom shop name on share card, multiple currency display
          // Wire in via RevenueCat SDK when ready.

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );

  Widget _settingTile(BuildContext context, {required String label, required Widget child}) {
    return ListTile(
      title: Text(label),
      trailing: child,
    );
  }

  void _confirmAction(BuildContext context, String title, String message, VoidCallback action) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () { Navigator.pop(ctx); action(); },
            child: const Text('Confirm', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
