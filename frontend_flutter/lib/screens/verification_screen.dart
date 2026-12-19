import 'package:flutter/material.dart';

import '../models/citizen_case.dart';
import '../theme/app_theme.dart';
import 'family_tree_screen.dart';

/// Split-screen document verification view comparing the mock scanned document
/// against AI-extracted fields, confidence scores, anomaly flags, and an
/// integrated Family Tree lineage tab.
class VerificationScreen extends StatefulWidget {
  const VerificationScreen({
    super.key,
    required this.selectedCase,
    required this.allCases,
    required this.isApprovingOfficer,
    required this.onSelectCase,
    required this.onUpdateStatus,
    this.onBackToQueue,
    this.isUpdating = false,
  });

  final CitizenCase selectedCase;
  final List<CitizenCase> allCases;
  final bool isApprovingOfficer;
  final ValueChanged<CitizenCase> onSelectCase;
  final Future<void> Function(
    String caseId,
    CaseStatus status, {
    String? note,
  }) onUpdateStatus;
  final VoidCallback? onBackToQueue;
  final bool isUpdating;

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final TextEditingController _noteController = TextEditingController();
  bool _showFamilyTree = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submitDecision(CaseStatus status) async {
    final note = _noteController.text.trim();
    await widget.onUpdateStatus(
      widget.selectedCase.caseId,
      status,
      note: note.isEmpty ? null : note,
    );
    if (!mounted) return;
    _noteController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Case ${widget.selectedCase.caseId} updated to ${status.label}.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.selectedCase;
    final badge = AppTheme.statusBadgeStyle(current.status.label).buildBadge();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 768;

        return Column(
          children: [
            // Top Case Header & Switcher
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppTheme.surfaceWhite,
                border: Border(bottom: BorderSide(color: AppTheme.borderSlate)),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (widget.onBackToQueue != null)
                        IconButton(
                          tooltip: 'Back to Review Queue',
                          onPressed: widget.onBackToQueue,
                          icon: const Icon(Icons.arrow_back),
                        ),
                      Text(
                        current.caseId,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryNavy,
                            ),
                      ),
                      badge,
                    ],
                  ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (isDesktop)
                        SegmentedButton<bool>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: false,
                              icon: Icon(Icons.fact_check_outlined, size: 16),
                              label: Text('Verification'),
                            ),
                            ButtonSegment(
                              value: true,
                              icon: Icon(Icons.account_tree_outlined, size: 16),
                              label: Text('Family Tree'),
                            ),
                          ],
                          selected: {_showFamilyTree},
                          onSelectionChanged: (sel) {
                            if (sel.isNotEmpty) {
                              setState(() => _showFamilyTree = sel.first);
                            }
                          },
                        ),
                      SizedBox(
                        width: isDesktop ? 280 : double.infinity,
                        child: DropdownButtonFormField<String>(
                          initialValue: current.caseId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Active Case',
                            isDense: true,
                          ),
                          items: widget.allCases
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c.caseId,
                                  child: Text(
                                    '${c.caseId} — ${c.applicantNameEn}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (caseId) {
                            if (caseId == null) return;
                            final match = widget.allCases.firstWhere(
                              (c) => c.caseId == caseId,
                            );
                            widget.onSelectCase(match);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Body: Desktop Split-Screen vs Mobile TabBar
            Expanded(
              child: isDesktop
                  ? _buildDesktopBody(current)
                  : _buildMobileTabBody(current),
            ),

            // Officer Action Bar
            _VerificationActionBar(
              isApprovingOfficer: widget.isApprovingOfficer,
              isUpdating: widget.isUpdating,
              noteController: _noteController,
              onApprove: () => _submitDecision(CaseStatus.verified),
              onReject: () => _submitDecision(CaseStatus.flagged),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDesktopBody(CitizenCase current) {
    if (_showFamilyTree) {
      return FamilyTreeScreen(
        selectedCase: current,
        allCases: widget.allCases,
        onSelectCase: widget.onSelectCase,
      );
    }
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              child: _DocumentPreviewCard(citizenCase: current),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 6,
            child: SingleChildScrollView(
              child: _ExtractedDataPanel(citizenCase: current),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileTabBody(CitizenCase current) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            color: AppTheme.surfaceWhite,
            child: const TabBar(
              labelColor: AppTheme.primaryNavy,
              unselectedLabelColor: AppTheme.textSecondary,
              indicatorColor: AppTheme.accentTeal,
              tabs: [
                Tab(text: 'Document'),
                Tab(text: 'Extracted & Flags'),
                Tab(text: 'Family Tree'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _DocumentPreviewCard(citizenCase: current),
                ),
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _ExtractedDataPanel(citizenCase: current),
                ),
                FamilyTreeScreen(
                  selectedCase: current,
                  allCases: widget.allCases,
                  onSelectCase: widget.onSelectCase,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentPreviewCard extends StatelessWidget {
  const _DocumentPreviewCard({required this.citizenCase});

  final CitizenCase citizenCase;

  IconData _documentIcon(DocumentType type) {
    switch (type) {
      case DocumentType.nrc:
        return Icons.badge_outlined;
      case DocumentType.householdList:
        return Icons.family_restroom_outlined;
      case DocumentType.passport:
        return Icons.book_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _documentIcon(citizenCase.documentType),
                  color: AppTheme.primaryNavy,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Scanned Document Preview',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                  ),
                ),
                Chip(
                  label: Text(citizenCase.documentType.shortLabel),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Mock Document Canvas with Demo Fixture Watermark
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 340),
              decoration: BoxDecoration(
                color: AppTheme.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderSlate, width: 1.5),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Subtle diagonal watermark
                  Transform.rotate(
                    angle: -0.35,
                    child: Text(
                      'DEMO FIXTURE\nNO REAL PII',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3,
                        color: AppTheme.primaryNavy.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryNavy,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            citizenCase.documentType.displayName.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: 84,
                          height: 96,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.borderSlate),
                          ),
                          child: const Icon(
                            Icons.person_outline,
                            size: 46,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          citizenCase.applicantNameMm,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          citizenCase.applicantNameEn,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppTheme.borderSlate),
                          ),
                          child: Text(
                            'Case ID: ${citizenCase.caseId}  •  Synthetic Scan',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryNavy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExtractedDataPanel extends StatelessWidget {
  const _ExtractedDataPanel({required this.citizenCase});

  final CitizenCase citizenCase;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // AI Summary Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.psychology_outlined,
                      color: AppTheme.accentTeal,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'AI Verification Summary',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  citizenCase.aiSummary,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Extracted Fields Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'OCR Extracted Fields & Confidence',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryNavy,
                      ),
                ),
                const SizedBox(height: 12),
                ...citizenCase.extractedFields.map(
                  (field) => _ExtractedFieldTile(field: field),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ExtractedFieldTile extends StatelessWidget {
  const _ExtractedFieldTile({required this.field});

  final ExtractedField field;

  @override
  Widget build(BuildContext context) {
    final pct = (field.confidence * 100).round();
    final barColor = field.isMismatch
        ? AppTheme.flaggedFg
        : (field.confidence >= 0.9 ? AppTheme.accentTeal : AppTheme.pendingFg);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: field.isMismatch
            ? AppTheme.flaggedBg.withValues(alpha: 0.45)
            : AppTheme.surfaceSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: field.isMismatch ? AppTheme.flaggedBorder : AppTheme.borderSlate,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  field.label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              if (field.isMismatch)
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 15,
                      color: AppTheme.flaggedFg,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Mismatch',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.flaggedFg,
                      ),
                    ),
                  ],
                ),
              const SizedBox(width: 10),
              Text(
                '$pct% conf.',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: barColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            field.value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: field.confidence,
              minHeight: 6,
              backgroundColor: Colors.white,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          if (field.isMismatch && field.mismatchNote != null) ...[
            const SizedBox(height: 8),
            Text(
              field.mismatchNote!,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppTheme.flaggedFg,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _VerificationActionBar extends StatelessWidget {
  const _VerificationActionBar({
    required this.isApprovingOfficer,
    required this.isUpdating,
    required this.noteController,
    required this.onApprove,
    required this.onReject,
  });

  final bool isApprovingOfficer;
  final bool isUpdating;
  final TextEditingController noteController;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final canAct = isApprovingOfficer && !isUpdating;
    const clerkHint =
        'Switch Role Toggle to "Approving Officer" to approve or reject cases.';

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: AppTheme.surfaceWhite,
          border: Border(top: BorderSide(color: AppTheme.borderSlate)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isApprovingOfficer)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      size: 16,
                      color: AppTheme.pendingFg,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Clerk View (Read-Only): $clerkHint',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.pendingFg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: TextField(
                    controller: noteController,
                    enabled: canAct,
                    decoration: const InputDecoration(
                      hintText: 'Optional officer verification note...',
                      isDense: true,
                    ),
                  ),
                ),
              Tooltip(
                message: isApprovingOfficer
                    ? 'Mark this case as Verified'
                    : clerkHint,
                child: FilledButton.icon(
                  onPressed: canAct ? onApprove : null,
                  icon: isUpdating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline, size: 18),
                  label: const Text('Approve'),
                ),
              ),
              Tooltip(
                message: isApprovingOfficer
                    ? 'Reject / Flag this case for review'
                    : clerkHint,
                child: OutlinedButton.icon(
                  onPressed: canAct ? onReject : null,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.flaggedFg,
                    side: BorderSide(
                      color: canAct
                          ? AppTheme.flaggedFg
                          : AppTheme.borderSlate,
                    ),
                  ),
                  icon: const Icon(Icons.cancel_outlined, size: 18),
                  label: const Text('Reject / Flag'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    );
  }
}
