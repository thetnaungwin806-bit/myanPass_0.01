import 'package:flutter/material.dart';

import '../models/citizen_case.dart';
import '../theme/app_theme.dart';

/// Uncluttered Review Queue showing cases filtered by verification status
/// so officers can handle exceptions requiring human judgment.
class CaseQueueScreen extends StatefulWidget {
  const CaseQueueScreen({
    super.key,
    required this.cases,
    required this.onSelectCase,
    this.selectedCaseId,
  });

  final List<CitizenCase> cases;
  final ValueChanged<CitizenCase> onSelectCase;
  final String? selectedCaseId;

  @override
  State<CaseQueueScreen> createState() => _CaseQueueScreenState();
}

class _CaseQueueScreenState extends State<CaseQueueScreen> {
  CaseStatus? _statusFilter;

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final allCases = widget.cases;
    final filtered = _statusFilter == null
        ? allCases
        : allCases.where((c) => c.status == _statusFilter).toList();

    final flaggedCount =
        allCases.where((c) => c.status == CaseStatus.flagged).length;
    final pendingCount =
        allCases.where((c) => c.status == CaseStatus.pending).length;
    final verifiedCount =
        allCases.where((c) => c.status == CaseStatus.verified).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Review Queue',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                  ),
                  const Spacer(),
                  Text(
                    '${filtered.length} '
                    '${filtered.length == 1 ? 'case' : 'cases'}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Select any case to inspect the scanned document, AI anomaly flags, and Family Tree.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text('All (${allCases.length})'),
                    selected: _statusFilter == null,
                    onSelected: (_) => setState(() => _statusFilter = null),
                  ),
                  ChoiceChip(
                    label: Text('Flagged for Review ($flaggedCount)'),
                    selected: _statusFilter == CaseStatus.flagged,
                    onSelected: (_) =>
                        setState(() => _statusFilter = CaseStatus.flagged),
                  ),
                  ChoiceChip(
                    label: Text('Pending ($pendingCount)'),
                    selected: _statusFilter == CaseStatus.pending,
                    onSelected: (_) =>
                        setState(() => _statusFilter = CaseStatus.pending),
                  ),
                  ChoiceChip(
                    label: Text('Verified ($verifiedCount)'),
                    selected: _statusFilter == CaseStatus.verified,
                    onSelected: (_) =>
                        setState(() => _statusFilter = CaseStatus.verified),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      'No cases in this status.',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 768) {
                      return _buildDesktopTable(filtered);
                    }
                    return _buildMobileList(filtered);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopTable(List<CitizenCase> visibleCases) {
    return SizedBox(
      width: double.infinity,
      child: DataTable(
        showCheckboxColumn: false,
        headingRowColor: WidgetStateProperty.all(AppTheme.surfaceSubtle),
        columnSpacing: 20,
        columns: const [
          DataColumn(label: Text('Case ID')),
          DataColumn(label: Text('Applicant (MM / EN)')),
          DataColumn(label: Text('Document')),
          DataColumn(label: Text('Submitted')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Action')),
        ],
        rows: visibleCases.map((c) {
          final isSelected = c.caseId == widget.selectedCaseId;
          final badge = AppTheme.statusBadgeStyle(c.status.label).buildBadge();

          return DataRow(
            selected: isSelected,
            onSelectChanged: (_) => widget.onSelectCase(c),
            cells: [
              DataCell(
                Text(
                  c.caseId,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
              DataCell(
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.applicantNameMm,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      c.applicantNameEn,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(
                Chip(
                  label: Text(c.documentType.shortLabel),
                  visualDensity: VisualDensity.compact,
                ),
              ),
              DataCell(Text(_formatDate(c.submittedDate))),
              DataCell(badge),
              DataCell(
                TextButton.icon(
                  onPressed: () => widget.onSelectCase(c),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('Review'),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMobileList(List<CitizenCase> visibleCases) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: visibleCases.length,
      separatorBuilder: (_, _) => const Divider(height: 16),
      itemBuilder: (context, index) {
        final c = visibleCases[index];
        final badge = AppTheme.statusBadgeStyle(c.status.label).buildBadge();

        return InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => widget.onSelectCase(c),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.caseId,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                    ),
                    badge,
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${c.applicantNameMm} • ${c.applicantNameEn}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Chip(
                      label: Text(c.documentType.shortLabel),
                      visualDensity: VisualDensity.compact,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Submitted ${_formatDate(c.submittedDate)}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: AppTheme.textSecondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
