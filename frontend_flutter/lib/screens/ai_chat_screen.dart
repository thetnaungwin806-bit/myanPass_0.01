import 'package:flutter/material.dart';

import '../models/citizen_case.dart';
import '../models/hierarchy_models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cross_check_card.dart';
import '../widgets/hierarchy_diagram_card.dart';

/// Represents a single message in the MyanPass AI Assistant conversation.
class _ChatMessage {
  const _ChatMessage({
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.caseIds = const [],
    this.hierarchy,
    this.crossCheck,
  });

  final bool isUser;
  final String text;
  final DateTime timestamp;
  final List<String> caseIds;
  final HierarchyResponse? hierarchy;
  final CrossCheckResponse? crossCheck;
}

/// Conversational AI Chat-first workspace for Immigration & Population (လဝက)
/// officers to search records, inspect mismatches, verify family lineage, and
/// approve or reject cases in Burmese and English.
class AiChatScreen extends StatefulWidget {
  const AiChatScreen({
    super.key,
    required this.cases,
    required this.apiService,
    required this.isApprovingOfficer,
    required this.onUpdateStatus,
    required this.onAddCase,
    required this.onOpenCaseDetails,
  });

  final List<CitizenCase> cases;
  final MyanPassApiService apiService;
  final bool isApprovingOfficer;
  final Future<void> Function(
    String caseId,
    CaseStatus status, {
    String? note,
  }) onUpdateStatus;
  final Future<CitizenCase> Function(CitizenCase newCase) onAddCase;
  final ValueChanged<CitizenCase> onOpenCaseDetails;

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<_ChatMessage> _messages = [];
  bool _isTyping = false;

  static const List<String> _quickSuggestions = [
    '1-degree relation for NRC 12/MRK(N)123456',
    'Show the profession hierarchy of HH-DEMO-1001',
    'Show the city hierarchy of HH-DEMO-1001',
    'Cross-check 2-degree for Household HH-DEMO-1001',
    'ကွဲလွဲချက်ရှိနေတဲ့ လျှောက်လွှာတွေ စစ်ပြပေးပါ',
  ];

  @override
  void initState() {
    super.initState();
    _messages.add(
      _ChatMessage(
        isUser: false,
        timestamp: DateTime.now(),
        text:
            'မင်္ဂလာပါ။ MyanPass AI Assistant ဖြစ်ပါတယ်။\n'
            'မှတ်ပုံတင် (NRC)၊ အိမ်ထောင်စုစာရင်း (ပုံစံ ၆၆/၆) နှင့် ပတ်စပို့ '
            'အချက်အလက်များကို မြန်မာ သို့မဟုတ် အင်္ဂလိပ်ဘာသာဖြင့် မေးမြန်းစစ်ဆေးနိုင်ပါတယ်။\n\n'
            'Ask me to check flagged mismatches, find duplicate NRCs, inspect '
            'family lineage, or tap the paperclip icon to scan & verify a document.',
      ),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendQuery([String? preset]) async {
    final text = (preset ?? _inputController.text).trim();
    if (text.isEmpty || _isTyping) return;

    if (preset == null) {
      _inputController.clear();
    }

    setState(() {
      _messages.add(
        _ChatMessage(
          isUser: true,
          text: text,
          timestamp: DateTime.now(),
        ),
      );
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      final lower = text.toLowerCase();
      final isCrossCheck = lower.contains('cross-check') ||
          lower.contains('cross check') ||
          lower.contains('crosscheck');
      final isHierarchy = !isCrossCheck &&
          (lower.contains('hierarchy') ||
              lower.contains('relation') ||
              lower.contains('profession') ||
              lower.contains('city') ||
              lower.contains('origin') ||
              lower.contains('degree') ||
              text.contains('ဆွေမျိုး') ||
              text.contains('အလုပ်အကိုင်') ||
              text.contains('မြို့'));

      if (isCrossCheck) {
        final nrcMatch =
            RegExp(r'\d{1,2}/[A-Za-z]+\([A-Za-z]+\)\d+').firstMatch(text);
        final hhMatch =
            RegExp(r'HH-[A-Z0-9-]+', caseSensitive: false).firstMatch(text);
        final degree = (lower.contains('2-degree') || lower.contains('2 degree'))
            ? 2
            : 1;
        final cc = await widget.apiService.crossCheck(
          nrc: nrcMatch?.group(0),
          householdSerial: hhMatch?.group(0)?.toUpperCase(),
          degree: degree,
        );
        if (!mounted) return;
        setState(() {
          _isTyping = false;
          _messages.add(
            _ChatMessage(
              isUser: false,
              text: cc.summary,
              timestamp: DateTime.now(),
              crossCheck: cc,
            ),
          );
        });
      } else if (isHierarchy) {
        final hierarchy = await widget.apiService.nlHierarchy(text);
        if (!mounted) return;
        setState(() {
          _isTyping = false;
          _messages.add(
            _ChatMessage(
              isUser: false,
              text: hierarchy.summary,
              timestamp: DateTime.now(),
              hierarchy: hierarchy,
            ),
          );
        });
      } else {
        final result = await widget.apiService.naturalLanguageQuery(text);
        if (!mounted) return;
        setState(() {
          _isTyping = false;
          _messages.add(
            _ChatMessage(
              isUser: false,
              text: result.answer,
              timestamp: DateTime.now(),
              caseIds: result.matchedCases.map((c) => c.caseId).toList(),
            ),
          );
        });
      }
      _scrollToBottom();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add(
          _ChatMessage(
            isUser: false,
            text: 'Sorry, I could not process that request. Please try again.',
            timestamp: DateTime.now(),
          ),
        );
      });
      _scrollToBottom();
    }
  }

  Future<void> _simulateDocumentScanInChat() async {
    if (_isTyping) return;

    final docType = await showModalBottomSheet<DocumentType>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Scan / Upload Document for AI Verification',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryNavy,
                    ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Select a synthetic demo document to simulate OpenCV + OCR extraction directly in chat:',
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 14),
              ListTile(
                leading: const Icon(Icons.badge_outlined, color: AppTheme.primaryNavy),
                title: const Text('National Registration Card (NRC)'),
                subtitle: const Text('Simulates Burmese/English NRC OCR scan'),
                onTap: () => Navigator.pop(context, DocumentType.nrc),
              ),
              ListTile(
                leading: const Icon(
                  Icons.family_restroom_outlined,
                  color: AppTheme.accentTeal,
                ),
                title: const Text('Household List (Form 66/6)'),
                subtitle: const Text('Simulates household ledger & lineage check'),
                onTap: () => Navigator.pop(context, DocumentType.householdList),
              ),
              ListTile(
                leading: const Icon(Icons.book_outlined, color: AppTheme.primaryNavy),
                title: const Text('Myanmar Passport (MRZ)'),
                subtitle: const Text('Simulates passport MRZ vs. NRC cross-check'),
                onTap: () => Navigator.pop(context, DocumentType.passport),
              ),
            ],
          ),
        ),
      ),
    );

    if (docType == null || !mounted) return;

    final nextNum = widget.cases.length + 1;
    final caseId = 'MP-DEMO-2027-${nextNum.toString().padLeft(3, '0')}';

    setState(() {
      _messages.add(
        _ChatMessage(
          isUser: true,
          text:
              '[Uploaded ${docType.displayName} scan] Please extract fields and verify against registry.',
          timestamp: DateTime.now(),
        ),
      );
      _isTyping = true;
    });
    _scrollToBottom();

    final newCase = _buildSyntheticScannedCase(caseId, docType);
    final saved = await widget.onAddCase(newCase);

    if (!mounted) return;
    setState(() {
      _isTyping = false;
      _messages.add(
        _ChatMessage(
          isUser: false,
          text:
              'Completed OpenCV alignment & AI OCR extraction for ${docType.shortLabel}. '
              'Here is the verification summary for ${saved.caseId}:',
          timestamp: DateTime.now(),
          caseIds: [saved.caseId],
        ),
      );
    });
    _scrollToBottom();
  }

  CitizenCase _buildSyntheticScannedCase(String caseId, DocumentType type) {
    switch (type) {
      case DocumentType.nrc:
        return CitizenCase(
          caseId: caseId,
          applicantNameMm: 'မသီတာဝင်း (နမူနာ)',
          applicantNameEn: 'Ma Thida Win (Demo Scan)',
          documentType: DocumentType.nrc,
          status: CaseStatus.pending,
          submittedDate: DateTime.now(),
          isDemoFixture: true,
          aiSummary:
              'Uploaded NRC scan extracted cleanly (mean confidence 0.96). '
              'Ready for Approving Officer sign-off.',
          extractedFields: const [
            ExtractedField(
              label: 'NRC Number',
              value: '12/MAYAKA(N)000774',
              confidence: 0.97,
            ),
            ExtractedField(
              label: 'Full Name (MM)',
              value: 'မသီတာဝင်း',
              confidence: 0.96,
            ),
            ExtractedField(
              label: 'Father Name (MM)',
              value: 'ဦးဝင်းမြင့်',
              confidence: 0.95,
            ),
          ],
          familyMembers: const [
            FamilyMember(
              id: 'FM-SCAN-01',
              nameMm: 'ဦးဝင်းမြင့်',
              nameEn: 'U Win Myint',
              nrc: '12/MAYAKA(N)000201',
              relationship: 'Father',
            ),
          ],
        );
      case DocumentType.householdList:
        return CitizenCase(
          caseId: caseId,
          applicantNameMm: 'ကိုဖြိုးမင်းသူ (နမူနာ)',
          applicantNameEn: 'Ko Phyo Min Thu (Demo Scan)',
          documentType: DocumentType.householdList,
          status: CaseStatus.flagged,
          submittedDate: DateTime.now(),
          isDemoFixture: true,
          aiSummary:
              'Flagged from uploaded Form 66/6 scan: father\'s name spelling '
              'differs slightly from linked NRC registry.',
          extractedFields: const [
            ExtractedField(
              label: 'Form 66/6 Serial',
              value: 'HH-DEMO-55190',
              confidence: 0.94,
            ),
            ExtractedField(
              label: 'Father Name (MM)',
              value: 'ဦးသန်းထွန်း',
              confidence: 0.85,
              isMismatch: true,
              mismatchNote:
                  'Linked NRC lists father as "ဦးသန်းထွဋ်" (U Than Htut).',
            ),
          ],
          familyMembers: const [
            FamilyMember(
              id: 'FM-SCAN-02',
              nameMm: 'ဦးသန်းထွဋ်',
              nameEn: 'U Than Htut',
              nrc: '9/CHANMYA(N)000332',
              relationship: 'Father',
            ),
          ],
        );
      case DocumentType.passport:
        return CitizenCase(
          caseId: caseId,
          applicantNameMm: 'မစုမြတ်နိုး (နမူနာ)',
          applicantNameEn: 'Ma Su Myat Noe (Demo Scan)',
          documentType: DocumentType.passport,
          status: CaseStatus.pending,
          submittedDate: DateTime.now(),
          isDemoFixture: true,
          aiSummary:
              'Uploaded Passport MRZ checksum valid. Cross-referenced with NRC '
              '12/BAHAN(N)000615.',
          extractedFields: const [
            ExtractedField(
              label: 'Passport Number',
              value: 'MDEMO781204',
              confidence: 0.99,
            ),
            ExtractedField(
              label: 'NRC Reference',
              value: '12/BAHAN(N)000615',
              confidence: 0.96,
            ),
          ],
          familyMembers: const [],
        );
    }
  }

  CitizenCase? _findLiveCase(String caseId) {
    for (final c in widget.cases) {
      if (c.caseId == caseId) return c;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Message History
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            itemCount: _messages.length + (_isTyping ? 1 : 0),
            itemBuilder: (context, index) {
              if (_isTyping && index == _messages.length) {
                return const _TypingIndicatorBubble();
              }

              final msg = _messages[index];
              if (msg.isUser) {
                return _UserChatBubble(text: msg.text);
              }

              final matchedCases = msg.caseIds
                  .map(_findLiveCase)
                  .whereType<CitizenCase>()
                  .toList();

              return _AiResponseBlock(
                text: msg.text,
                matchedCases: matchedCases,
                hierarchy: msg.hierarchy,
                crossCheck: msg.crossCheck,
                isApprovingOfficer: widget.isApprovingOfficer,
                onApprove: (c) => widget.onUpdateStatus(
                  c.caseId,
                  CaseStatus.verified,
                  note: 'Approved via AI Chat',
                ),
                onReject: (c) => widget.onUpdateStatus(
                  c.caseId,
                  CaseStatus.flagged,
                  note: 'Flagged via AI Chat',
                ),
                onOpenDetails: widget.onOpenCaseDetails,
              );
            },
          ),
        ),

        // Quick Suggestions + Input Bar (keyboard-safe on mobile)
        SafeArea(
          top: false,
          child: Container(
            decoration: const BoxDecoration(
              color: AppTheme.surfaceWhite,
              border: Border(top: BorderSide(color: AppTheme.borderSlate)),
            ),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _quickSuggestions
                        .map(
                          (q) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              avatar: const Icon(
                                Icons.auto_awesome,
                                size: 14,
                                color: AppTheme.accentTeal,
                              ),
                              label: Text(q),
                              onPressed: _isTyping ? null : () => _sendQuery(q),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxWidth < 480;
                    return Row(
                      children: [
                        IconButton.outlined(
                          tooltip: 'Scan / Upload Document for AI Verification',
                          onPressed:
                              _isTyping ? null : _simulateDocumentScanInChat,
                          icon: const Icon(Icons.attach_file),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _sendQuery(),
                            decoration: InputDecoration(
                              hintText: isCompact
                                  ? 'Ask in MM or EN...'
                                  : 'မေးမြန်းလိုသည်ကို ရိုက်ထည့်ပါ (သို့) Ask in English...',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (isCompact)
                          IconButton.filled(
                            tooltip: 'Send',
                            style: IconButton.styleFrom(
                              backgroundColor: AppTheme.accentTeal,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _isTyping ? null : () => _sendQuery(),
                            icon: const Icon(Icons.send_rounded, size: 20),
                          )
                        else
                          FilledButton.icon(
                            onPressed: _isTyping ? null : () => _sendQuery(),
                            icon: const Icon(Icons.send_rounded, size: 18),
                            label: const Text('Send'),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _UserChatBubble extends StatelessWidget {
  const _UserChatBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14, left: 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.primaryNavy,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(4),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _TypingIndicatorBubble extends StatelessWidget {
  const _TypingIndicatorBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderSlate),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.accentTeal,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'MyanPass AI is checking records...',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiResponseBlock extends StatelessWidget {
  const _AiResponseBlock({
    required this.text,
    required this.matchedCases,
    this.hierarchy,
    this.crossCheck,
    required this.isApprovingOfficer,
    required this.onApprove,
    required this.onReject,
    required this.onOpenDetails,
  });

  final String text;
  final List<CitizenCase> matchedCases;
  final HierarchyResponse? hierarchy;
  final CrossCheckResponse? crossCheck;
  final bool isApprovingOfficer;
  final ValueChanged<CitizenCase> onApprove;
  final ValueChanged<CitizenCase> onReject;
  final ValueChanged<CitizenCase> onOpenDetails;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 18, right: 32),
        constraints: const BoxConstraints(maxWidth: 780),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AI text bubble
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.surfaceWhite,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                  bottomLeft: Radius.circular(4),
                ),
                border: Border.all(color: AppTheme.borderSlate),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.verifiedBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      size: 16,
                      color: AppTheme.accentTeal,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Dynamic Hierarchy Diagram Card inside Chat
            if (hierarchy != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: HierarchyDiagramCard(response: hierarchy!),
              ),

            // Multi-Degree Cross-Check Alert Card inside Chat
            if (crossCheck != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: CrossCheckCard(response: crossCheck!),
              ),

            // Rich Interactive Case Cards inside Chat
            ...matchedCases.map(
              (c) => Padding(
                padding: const EdgeInsets.only(top: 10),
                child: _ChatCaseCard(
                  citizenCase: c,
                  isApprovingOfficer: isApprovingOfficer,
                  onApprove: () => onApprove(c),
                  onReject: () => onReject(c),
                  onOpenDetails: () => onOpenDetails(c),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatCaseCard extends StatelessWidget {
  const _ChatCaseCard({
    required this.citizenCase,
    required this.isApprovingOfficer,
    required this.onApprove,
    required this.onReject,
    required this.onOpenDetails,
  });

  final CitizenCase citizenCase;
  final bool isApprovingOfficer;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final badge =
        AppTheme.statusBadgeStyle(citizenCase.status.label).buildBadge();
    final mismatches =
        citizenCase.extractedFields.where((f) => f.isMismatch).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Case Summary Header
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  citizenCase.caseId,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
                Chip(
                  label: Text(citizenCase.documentType.shortLabel),
                  visualDensity: VisualDensity.compact,
                ),
                badge,
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${citizenCase.applicantNameMm} • ${citizenCase.applicantNameEn}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              citizenCase.aiSummary,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
            ),

            // Mismatch Warning Alert Card
            if (mismatches.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.flaggedBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.flaggedBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 16,
                          color: AppTheme.flaggedFg,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Mismatch Alert',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.flaggedFg,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ...mismatches.map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '• ${m.label}: ${m.mismatchNote ?? m.value}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Linked Family Members Card
            if (citizenCase.familyMembers.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceSubtle,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.borderSlate),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.account_tree_outlined,
                          size: 15,
                          color: AppTheme.accentTeal,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Linked Family Members',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ...citizenCase.familyMembers.map(
                      (fm) => Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          '• ${fm.relationship}: ${fm.nameMm} (${fm.nameEn}) — ${fm.nrc}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Quick Actions inside Chat
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (isApprovingOfficer) ...[
                  FilledButton.icon(
                    onPressed: onApprove,
                    icon: const Icon(Icons.check_circle_outline, size: 16),
                    label: const Text('Approve'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.flaggedFg,
                      side: const BorderSide(color: AppTheme.flaggedBorder),
                    ),
                    icon: const Icon(Icons.cancel_outlined, size: 16),
                    label: const Text('Reject'),
                  ),
                ] else ...[
                  const Tooltip(
                    message:
                        'Switch Role Toggle to Approving Officer to approve or reject.',
                    child: Chip(
                      avatar: Icon(Icons.lock_outline, size: 14),
                      label: Text('Clerk (Read-Only)'),
                    ),
                  ),
                ],
                TextButton.icon(
                  onPressed: onOpenDetails,
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('Open Verification View'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
