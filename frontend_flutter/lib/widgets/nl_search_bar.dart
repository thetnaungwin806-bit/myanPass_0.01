import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Natural-language search bar for querying citizen digitization records
/// in Burmese or English via `MockApiService.naturalLanguageQuery`.
class NlSearchBar extends StatefulWidget {
  const NlSearchBar({
    super.key,
    required this.onSearch,
    required this.onClear,
    this.isLoading = false,
    this.activeAnswer,
  });

  final Future<void> Function(String query) onSearch;
  final VoidCallback onClear;
  final bool isLoading;
  final String? activeAnswer;

  @override
  State<NlSearchBar> createState() => _NlSearchBarState();
}

class _NlSearchBarState extends State<NlSearchBar> {
  final TextEditingController _controller = TextEditingController();

  static const List<String> _quickQueries = [
    'Flagged anomalies',
    'Passport',
    'Form 66/6',
    'Verified',
    'မအေးမြတ်သူ',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit([String? overrideQuery]) async {
    final text = (overrideQuery ?? _controller.text).trim();
    if (overrideQuery != null) {
      _controller.text = text;
    }
    if (text.isEmpty) {
      widget.onClear();
      return;
    }
    await widget.onSearch(text);
  }

  void _clear() {
    _controller.clear();
    widget.onClear();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.auto_awesome,
                  size: 18,
                  color: AppTheme.accentTeal,
                ),
                const SizedBox(width: 8),
                Text(
                  'AI Natural Language Record Search (EN / MM)',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryNavy,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      hintText:
                          'Ask in English or Burmese (e.g. "flagged anomalies", "12/KAMAYA", "မောင်မောင်ဇော်")...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _controller.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              onPressed: _clear,
                              icon: const Icon(Icons.close),
                            )
                          : null,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: widget.isLoading ? null : () => _submit(),
                  icon: widget.isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.manage_search, size: 18),
                  label: const Text('Query'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _quickQueries
                  .map(
                    (q) => ActionChip(
                      label: Text(q),
                      onPressed: widget.isLoading ? null : () => _submit(q),
                    ),
                  )
                  .toList(),
            ),
            if (widget.activeAnswer != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.verifiedBg.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.verifiedBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.insights_outlined,
                      size: 18,
                      color: AppTheme.verifiedFg,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.activeAnswer!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _clear,
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
