import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/printer_profile.dart';
import '../../providers/printer_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/calculator_provider.dart';
import '../../theme/app_colors.dart';

class OnboardingPrinterScreen extends ConsumerStatefulWidget {
  const OnboardingPrinterScreen({super.key});

  @override
  ConsumerState<OnboardingPrinterScreen> createState() =>
      _OnboardingPrinterScreenState();
}

class _OnboardingPrinterScreenState
    extends ConsumerState<OnboardingPrinterScreen> {
  PrinterProfile? _selected;

  void _finish() {
    if (_selected != null) {
      ref.read(calculatorProvider.notifier).setPrinter(_selected);
    }
    ref.read(settingsProvider.notifier).completeOnboarding(
          currency: ref.read(settingsProvider).currency,
          electricityRate: ref.read(settingsProvider).electricityRate,
        );
    // Go straight to the main app. Using '/home' (always MainShell) instead of
    // '/' avoids the bounce where the '/' route closure re-resolved
    // onboardingComplete at the wrong time and re-showed onboarding.
    Navigator.of(context).pushNamedAndRemoveUntil('/home', (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final printers = ref.watch(printerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your First Printer'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Step 3 of 3',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: AppColors.primary)),
              const SizedBox(height: 8),
              Text('Select your printer',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('You can add more printers later in the Inventory tab.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6))),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.builder(
                  itemCount: printers.length,
                  itemBuilder: (ctx, i) {
                    final p = printers[i];
                    final isSelected = _selected?.id == p.id;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        onTap: () => setState(() => _selected = p),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary.withOpacity(0.15)
                                : theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.print,
                              color: isSelected
                                  ? AppColors.primary
                                  : theme.colorScheme.onSurface.withOpacity(0.5)),
                        ),
                        title: Text(p.name,
                            style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w400)),
                        subtitle: Text(
                            '${p.avgWattage.toInt()}W avg · ${p.hasAMS ? "AMS" : "No AMS"}',
                            style: theme.textTheme.bodySmall),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle,
                                color: AppColors.primary)
                            : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _finish,
                      child: const Text('Skip'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _finish,
                      child: const Text('Start Calculating'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
