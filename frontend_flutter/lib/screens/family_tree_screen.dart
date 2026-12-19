import 'package:flutter/material.dart';

import '../models/citizen_case.dart';
import '../theme/app_theme.dart';

/// Visual card layout of the selected case's household members and
/// parent–child lineage links, highlighting any missing lineage anomalies.
class FamilyTreeScreen extends StatelessWidget {
  const FamilyTreeScreen({
    super.key,
    required this.selectedCase,
    required this.allCases,
    required this.onSelectCase,
  });

  final CitizenCase selectedCase;
  final List<CitizenCase> allCases;
  final ValueChanged<CitizenCase> onSelectCase;

  bool _isParentRole(String relationship) {
    final lower = relationship.toLowerCase();
    return lower.contains('father') ||
        lower.contains('mother') ||
        lower.contains('parent') ||
        lower.contains('guardian');
  }

  @override
  Widget build(BuildContext context) {
    final parents = selectedCase.familyMembers
        .where((m) => _isParentRole(m.relationship))
        .toList();
    final others = selectedCase.familyMembers
        .where((m) => !_isParentRole(m.relationship))
        .toList();

    final hasMissingLineage = selectedCase.familyMembers.isEmpty ||
        selectedCase.extractedFields.any(
          (f) =>
              f.isMismatch &&
              (f.label.toLowerCase().contains('lineage') ||
                  (f.mismatchNote?.toLowerCase().contains('lineage') ?? false)),
        );

    return Column(
      children: [
        // Top Header & Case Selector
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Household Lineage & Family Tree',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                  ),
                  const Text(
                    'Cross-referenced from Form 66/6 & NRC parent records',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: 320,
                child: DropdownButtonFormField<String>(
                  initialValue: selectedCase.caseId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Selected Case',
                    isDense: true,
                  ),
                  items: allCases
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
                    final match = allCases.firstWhere(
                      (c) => c.caseId == caseId,
                    );
                    onSelectCase(match);
                  },
                ),
              ),
            ],
          ),
        ),

        // Lineage Canvas
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 880),
                child: Column(
                  children: [
                    if (hasMissingLineage) ...[
                      _MissingLineageAlert(citizenCase: selectedCase),
                      const SizedBox(height: 24),
                    ],

                    // Parent / Guardian Tier
                    if (parents.isNotEmpty) ...[
                      const _TierLabel(label: 'Parents / Household Head'),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        alignment: WrapAlignment.center,
                        children: parents
                            .map((m) => _FamilyMemberCard(member: m))
                            .toList(),
                      ),
                      const _VerticalConnector(),
                    ],

                    // Primary Applicant Node
                    const _TierLabel(label: 'Primary Applicant'),
                    const SizedBox(height: 12),
                    _ApplicantLineageCard(citizenCase: selectedCase),

                    // Spouse / Dependents Tier
                    if (others.isNotEmpty) ...[
                      const _VerticalConnector(),
                      const _TierLabel(label: 'Spouse / Household Members'),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        alignment: WrapAlignment.center,
                        children: others
                            .map((m) => _FamilyMemberCard(member: m))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MissingLineageAlert extends StatelessWidget {
  const _MissingLineageAlert({required this.citizenCase});

  final CitizenCase citizenCase;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.flaggedBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.flaggedBorder, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.account_tree_outlined,
            color: AppTheme.flaggedFg,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Missing Family Lineage Link Detected',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.flaggedFg,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  citizenCase.aiSummary,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TierLabel extends StatelessWidget {
  const _TierLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
        color: AppTheme.textSecondary,
      ),
    );
  }
}

class _VerticalConnector extends StatelessWidget {
  const _VerticalConnector();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Container(
            width: 2,
            height: 22,
            color: AppTheme.accentTeal,
          ),
          const Icon(
            Icons.arrow_drop_down,
            color: AppTheme.accentTeal,
            size: 22,
          ),
        ],
      ),
    );
  }
}

class _ApplicantLineageCard extends StatelessWidget {
  const _ApplicantLineageCard({required this.citizenCase});

  final CitizenCase citizenCase;

  @override
  Widget build(BuildContext context) {
    final badge =
        AppTheme.statusBadgeStyle(citizenCase.status.label).buildBadge();

    return Container(
      width: 340,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primaryNavy, width: 2),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                citizenCase.caseId,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryNavy,
                ),
              ),
              badge,
            ],
          ),
          const SizedBox(height: 12),
          const CircleAvatar(
            radius: 24,
            backgroundColor: AppTheme.primaryNavy,
            child: Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            citizenCase.applicantNameMm,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            citizenCase.applicantNameEn,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Chip(
            label: Text(citizenCase.documentType.displayName),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _FamilyMemberCard extends StatelessWidget {
  const _FamilyMemberCard({required this.member});

  final FamilyMember member;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 270,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.verifiedBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      member.relationship,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.verifiedFg,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    member.id,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                member.nameMm,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                member.nameEn,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              const Divider(height: 18),
              Row(
                children: [
                  const Icon(
                    Icons.badge_outlined,
                    size: 15,
                    color: AppTheme.accentTeal,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      member.nrc,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryNavy,
                      ),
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
