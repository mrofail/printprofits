import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import 'onboarding_printer_screen.dart';

class OnboardingSetupScreen extends ConsumerStatefulWidget {
  const OnboardingSetupScreen({super.key});

  @override
  ConsumerState<OnboardingSetupScreen> createState() => _OnboardingSetupScreenState();
}

class _OnboardingSetupScreenState extends ConsumerState<OnboardingSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedCurrency = 'USD';
  double _electricityRate = 0.16;
  final _rateCtrl = TextEditingController(text: '0.16');

  static const _regionPresets = [
    ('Canada', 0.13),
    ('USA', 0.16),
    ('UK', 0.34),
    ('Germany', 0.40),
    ('Australia', 0.29),
  ];

  static const _currencies = ['CAD', 'USD', 'EUR', 'GBP', 'AUD'];

  @override
  void dispose() {
    _rateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Setup'),
        leading: const BackButton(),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Step 2 of 3', style: theme.textTheme.bodySmall?.copyWith(color: AppColors.primary)),
              const SizedBox(height: 8),
              Text('Configure your defaults', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('These can be changed at any time in Settings.', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6))),
              const SizedBox(height: 32),

              // Electricity rate
              Text('Electricity Rate', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text('Select your region or enter a custom rate:', style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _regionPresets.map((preset) {
                  final isSelected = _electricityRate == preset.$2;
                  return ChoiceChip(
                    label: Text('${preset.$1} (${preset.$2})'),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() {
                        _electricityRate = preset.$2;
                        _rateCtrl.text = preset.$2.toString();
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _rateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Rate (\$/kWh)',
                  prefixText: '\$ ',
                  suffixText: '/kWh',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (v) {
                  final d = double.tryParse(v);
                  if (d != null) setState(() => _electricityRate = d);
                },
              ),
              const SizedBox(height: 28),

              // Currency
              Text('Default Currency', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCurrency,
                decoration: const InputDecoration(labelText: 'Currency'),
                items: _currencies
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCurrency = v ?? 'USD'),
              ),

              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {
                  ref.read(settingsProvider.notifier).update((s) => s.copyWith(
                        currency: _selectedCurrency,
                        electricityRate: _electricityRate,
                      ));
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const OnboardingPrinterScreen()),
                  );
                },
                child: const Text('Next'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
