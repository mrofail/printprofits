import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/print_job.dart';
import '../../providers/history_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/history_list_card.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _query = '';
  String? _filterPrinter;

  @override
  Widget build(BuildContext context) {
    final jobs = ref.watch(historyProvider);
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    final filtered = jobs.where((j) {
      if (_query.isNotEmpty &&
          !j.modelName.toLowerCase().contains(_query.toLowerCase())) return false;
      if (_filterPrinter != null && j.printerName != _filterPrinter) return false;
      return true;
    }).toList();

    final printerNames = jobs.map((j) => j.printerName).toSet().toList()..sort();

    // Show review banner after 5 saves
    final jobCount = settings.savedJobCount;
    final showReviewBanner = jobCount >= 5 && jobCount < 6;

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search by model name',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() => _query = ''),
                      )
                    : null,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter chips
          if (printerNames.length > 1)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _filterPrinter == null,
                    onSelected: (_) => setState(() => _filterPrinter = null),
                  ),
                  const SizedBox(width: 8),
                  ...printerNames.map((name) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(name),
                          selected: _filterPrinter == name,
                          onSelected: (_) => setState(() => _filterPrinter = name),
                        ),
                      )),
                ],
              ),
            ),

          if (showReviewBanner)
            _ReviewBanner(
              onDismiss: () => ref.read(settingsProvider.notifier).incrementJobCount(),
            ),

          Expanded(
            child: filtered.isEmpty
                ? _emptyState(context, jobs.isEmpty)
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) => HistoryListCard(
                      job: filtered[i],
                      currency: settings.currency,
                      onTap: () => _openJob(context, filtered[i]),
                      onDelete: () =>
                          ref.read(historyProvider.notifier).delete(filtered[i].id),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _openJob(BuildContext context, PrintJob job) {
    // TODO: open ResultsScreen in read-only mode with job data
    // For now navigate back showing toast
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Viewing: ${job.modelName}')),
    );
  }

  Widget _emptyState(BuildContext context, bool isEmpty) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.history, size: 40, color: theme.colorScheme.onSurface.withOpacity(0.3)),
          ),
          const SizedBox(height: 16),
          Text(
            isEmpty ? 'No saved prints yet.' : 'No results for "$_query"',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          if (isEmpty)
            Text(
              'Run your first calculation and save it.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5)),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}

class _ReviewBanner extends StatefulWidget {
  final VoidCallback onDismiss;
  const _ReviewBanner({required this.onDismiss});

  @override
  State<_ReviewBanner> createState() => _ReviewBannerState();
}

class _ReviewBannerState extends State<_ReviewBanner> {
  bool _visible = true;

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_outline, color: AppColors.primary, size: 18),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Enjoying PrintProfit? Leave a review — it helps a lot.',
              style: TextStyle(fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text('Rate Now', style: TextStyle(fontSize: 12)),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 16),
            onPressed: () {
              setState(() => _visible = false);
              widget.onDismiss();
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
