import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/url_parser.dart';

class MakerWorldInputField extends StatefulWidget {
  final String initialUrl;
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;
  final String? loadedModelName;

  /// Full trust-building summary, e.g. "MagSafe Station · 165g · 4.75h · 3 colors".
  /// Falls back to [loadedModelName] when null.
  final String? loadedSummary;
  final void Function(String url) onSubmitted;
  final VoidCallback? onClear;

  const MakerWorldInputField({
    super.key,
    this.initialUrl = '',
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
    this.loadedModelName,
    this.loadedSummary,
    required this.onSubmitted,
    this.onClear,
  });

  @override
  State<MakerWorldInputField> createState() => _MakerWorldInputFieldState();
}

class _MakerWorldInputFieldState extends State<MakerWorldInputField> {
  late final TextEditingController _ctrl;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialUrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 800), () {
      final url = value.trim();
      if (url.isNotEmpty &&
          (UrlParser.isMakerWorldUrl(url) || UrlParser.isThingiverseUrl(url))) {
        widget.onSubmitted(url);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _ctrl,
          decoration: InputDecoration(
            labelText: 'MakerWorld / Thingiverse URL (optional)',
            hintText: 'https://makerworld.com/en/models/...',
            prefixIcon: const Icon(Icons.link),
            suffixIcon: widget.isLoading
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : widget.isSuccess
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _ctrl.clear();
                          widget.onClear?.call();
                        },
                      )
                    : null,
          ),
          onChanged: _onChanged,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.go,
          onFieldSubmitted: (v) {
            _debounce?.cancel();
            if (v.trim().isNotEmpty) widget.onSubmitted(v.trim());
          },
        ),
        if (widget.isSuccess &&
            (widget.loadedSummary ?? widget.loadedModelName) != null) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_outline, size: 14, color: AppColors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Loaded: ${widget.loadedSummary ?? widget.loadedModelName}',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (widget.errorMessage != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.info_outline, size: 14, color: AppColors.error),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.errorMessage!,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: AppColors.error),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
