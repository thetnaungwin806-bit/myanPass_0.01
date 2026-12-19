import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../models/citizen_case.dart';
import '../models/clerk_models.dart';
import '../models/hierarchy_models.dart';
import '../theme/app_theme.dart';
import '../widgets/cross_check_card.dart';
import '../widgets/hierarchy_diagram_card.dart';
import '../widgets/status_badge.dart';

class _ChatMessage {
  const _ChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    this.caseIds = const [],
    this.hierarchy,
    this.crossCheck,
  });

  final String id;
  final bool isUser;
  final String text;
  final List<String> caseIds;
  final HierarchyResponse? hierarchy;
  final CrossCheckResponse? crossCheck;
}

/// Panel 2: AI လက်ထောက် (Conversational Burmese & English Clerk Assistant).
/// Zero officer Approve/Reject buttons — strictly Clerk Pre-Check & Draft actions.
class AiChatScreen extends StatefulWidget {
  const AiChatScreen({
    super.key,
    required this.controller,
  });

  final ClerkAppController controller;

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final ValueNotifier<List<_ChatMessage>> _messages = ValueNotifier(const []);
  final ValueNotifier<bool> _isTyping = ValueNotifier(false);
  int _msgSeq = 1;

  static const List<String> _quickPrompts = [
    '၁-ဆင့် ဆွေစဉ်မျိုးဆက် (12/MRK(N)123456)',
    'အလုပ်အကိုင်အလိုက် ဇယား (HH-DEMO-1001)',
    'နေရပ်မြို့အလိုက် ဇယား (HH-DEMO-1001)',
    'ကွဲလွဲချက် ၂-ဆင့် စစ်ဆေးရန် (HH-DEMO-1001)',
    'ထပ်နေသော မှတ်ပုံတင်များ ရှာရန်',
  ];

  @override
  void initState() {
    super.initState();
    _messages.value = [
      const _ChatMessage(
        id: 'MSG-0',
        isUser: false,
        text:
            'မင်္ဂလာပါ။ MyanPass စာရေး AI လက်ထောက် ဖြစ်ပါသည်။\n'
            'ဆွေစဉ်မျိုးဆက်၊ အလုပ်အကိုင်/နေရပ်မြို့ ဇယားများနှင့် ကွဲလွဲချက် ၂-ဆင့် '
            'တိုက်ဆိုင်စစ်ဆေးမှုများကို မေးမြန်းနိုင်ပါသည်။ စာရွက်စာတမ်း ပူးတွဲစစ်ဆေးလိုပါက '
            'ကလစ် (Paperclip) ခလုတ်ကို နှိပ်ပါ။',
      ),
    ];
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _messages.dispose();
    _isTyping.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendQuery([String? preset]) async {
    final text = (preset ?? _inputController.text).trim();
    if (text.isEmpty || _isTyping.value) return;
    if (preset == null) _inputController.clear();

    _messages.value = [
      ..._messages.value,
      _ChatMessage(id: 'MSG-${_msgSeq++}', isUser: true, text: text),
    ];
    _isTyping.value = true;
    _scrollToBottom();

    widget.controller.logActivity('AI', 'AI လက်ထောက်သို့ မေးမြန်းချက်', text);

    try {
      final lower = text.toLowerCase();
      final isCrossCheck = lower.contains('cross-check') ||
          lower.contains('cross check') ||
          text.contains('တိုက်ဆိုင်စစ်ဆေး') ||
          text.contains('၂-ဆင့် စစ်');
      final isHierarchy = !isCrossCheck &&
          (lower.contains('hierarchy') ||
              lower.contains('relation') ||
              lower.contains('profession') ||
              lower.contains('city') ||
              text.contains('ဆွေစဉ်မျိုးဆက်') ||
              text.contains('အလုပ်အကိုင်') ||
              text.contains('နေရပ်မြို့'));

      if (isCrossCheck) {
        final nrcMatch =
            RegExp(r'\d{1,2}/[A-Za-z]+\([A-Za-z]+\)\d+').firstMatch(text);
        final hhMatch =
            RegExp(r'HH-[A-Z0-9-]+', caseSensitive: false).firstMatch(text);
        final degree = (lower.contains('2-degree') || text.contains('၂-ဆင့်'))
            ? 2
            : 1;
        final cc = await widget.controller.apiService.crossCheck(
          nrc: nrcMatch?.group(0),
          householdSerial: hhMatch?.group(0)?.toUpperCase(),
          degree: degree,
        );
        _messages.value = [
          ..._messages.value,
          _ChatMessage(
            id: 'MSG-${_msgSeq++}',
            isUser: false,
            text: cc.summary,
            crossCheck: cc,
          ),
        ];
      } else if (isHierarchy) {
        final hierarchy = await widget.controller.apiService.nlHierarchy(text);
        _messages.value = [
          ..._messages.value,
          _ChatMessage(
            id: 'MSG-${_msgSeq++}',
            isUser: false,
            text: hierarchy.summary,
            hierarchy: hierarchy,
          ),
        ];
      } else {
        final result =
            await widget.controller.apiService.naturalLanguageQuery(text);
        _messages.value = [
          ..._messages.value,
          _ChatMessage(
            id: 'MSG-${_msgSeq++}',
            isUser: false,
            text: result.answer,
            caseIds: result.matchedCases.map((c) => c.caseId).toList(),
          ),
        ];
      }
    } finally {
      _isTyping.value = false;
      _scrollToBottom();
    }
  }

  Future<void> _simulateDropDocument() async {
    if (_isTyping.value) return;
    _messages.value = [
      ..._messages.value,
      _ChatMessage(
        id: 'MSG-${_msgSeq++}',
        isUser: true,
        text: '[စာရွက်စာတမ်း ပူးတွဲစစ်ဆေးမှု] Form 66/6 နမူနာကို AI ဖြင့် ဖတ်ရှုစစ်ဆေးပေးပါ။',
      ),
    ];
    _isTyping.value = true;
    _scrollToBottom();

    final saved = await widget.controller.createRecord(
      applicantNameMm: 'ကိုဖြိုးမင်းသူ (နမူနာ)',
      applicantNameEn: 'Ko Phyo Min Thu (Demo Scan)',
      fatherNameMm: 'ဦးသန်းထွန်း',
      nrc: '9/CHANMYA(N)000841',
      dob: '1996-06-14',
      township: 'Chanmyathazi, Mandalay',
      documentType: DocumentType.householdList,
      householdSerial: 'HH-DEMO-55190',
      profession: 'Accountant',
      currentCity: 'Mandalay',
      originCity: 'Sagaing',
    );

    _messages.value = [
      ..._messages.value,
      _ChatMessage(
        id: 'MSG-${_msgSeq++}',
        isUser: false,
        text:
            'OpenCV + OCR စာဖတ်မှု ပြီးစီးပါသည်။ ${saved.caseId} အဖြစ် သိမ်းဆည်းပြီး အောက်တွင် ကြည့်ရှုနိုင်ပါသည်။',
        caseIds: [saved.caseId],
      ),
    ];
    _isTyping.value = false;
    _scrollToBottom();
  }

  void _saveNoteDraft(String title, String note, String nrc) {
    final draft = ClerkDraft(
      id: 'DRF-${DateTime.now().millisecondsSinceEpoch % 100000}',
      title: title,
      documentType: DocumentType.householdList,
      nameMm: title,
      nameEn: '',
      fatherNameMm: '',
      motherNameMm: '',
      nrc: nrc,
      dob: '',
      township: '',
      profession: '',
      originCity: '',
      currentCity: '',
      householdSerial: 'HH-DEMO-1001',
      eIdUid: '',
      note: note,
      updatedAt: DateTime.now(),
      source: 'AI Assistant Chat',
    );
    widget.controller.saveDraft(draft);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('မူကြမ်းအဖြစ် Panel 8 သို့ သိမ်းဆည်းပြီးပါသည်။'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Column(
      children: [
        // Messages List (rebuilds only when messages/typing changes)
        Expanded(
          child: ListenableBuilder(
            listenable: Listenable.merge([
              _messages,
              _isTyping,
              widget.controller.cases,
            ]),
            builder: (context, _) {
              final msgs = _messages.value;
              final typing = _isTyping.value;
              final liveCases = widget.controller.cases.value;

              return ListView.builder(
                controller: _scrollController,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                itemCount: msgs.length + (typing ? 1 : 0),
                itemBuilder: (context, index) {
                  if (typing && index == msgs.length) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: p.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'မှတ်တမ်းများကို AI ဖြင့် စစ်ဆေးနေပါသည်...',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final msg = msgs[index];
                  if (msg.isUser) {
                    return Align(
                      key: ValueKey(msg.id),
                      alignment: Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12, left: 40),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: p.sidebarBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: p.sidebarBorder),
                        ),
                        child: Text(
                          msg.text,
                          style: TextStyle(
                            color: p.sidebarText,
                            fontSize: 14.5,
                            height: 1.45,
                          ),
                        ),
                      ),
                    );
                  }

                  final matched = msg.caseIds
                      .map((id) {
                        for (final c in liveCases) {
                          if (c.caseId == id) return c;
                        }
                        return null;
                      })
                      .whereType<CitizenCase>()
                      .toList();

                  return Align(
                    key: ValueKey(msg.id),
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16, right: 24),
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: p.border),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: p.goldSoftBg,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: p.goldAccent),
                                  ),
                                  child: Icon(
                                    Icons.account_balance,
                                    size: 16,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    msg.text,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      height: 1.5,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (msg.hierarchy != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: HierarchyDiagramCard(
                                response: msg.hierarchy!,
                                onInspectHousehold: () =>
                                    _sendQuery(
                                  'ကွဲလွဲချက် ၂-ဆင့် စစ်ဆေးရန် (HH-DEMO-1001)',
                                ),
                              ),
                            ),
                          if (msg.crossCheck != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: CrossCheckCard(
                                response: msg.crossCheck!,
                                onSaveDraft: () => _saveNoteDraft(
                                  'တိုက်ဆိုင်စစ်ဆေးချက် — ${msg.crossCheck!.householdSerial ?? "HH-DEMO-1001"}',
                                  msg.crossCheck!.summary,
                                  msg.crossCheck!.rootPersonNrc ?? '',
                                ),
                              ),
                            ),
                          ...matched.map(
                            (c) => Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: _ClerkChatCaseCard(
                                citizenCase: c,
                                onOpenPrecheck: () => widget.controller
                                    .openCaseInPrecheck(c.caseId),
                                onSaveDraft: () => _saveNoteDraft(
                                  'AI မှတ်ချက် — ${c.caseId}',
                                  c.aiSummary,
                                  c.fieldValue('nrc'),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),

        // Quick-Prompt Chips & Input Bar (Typing does NOT rebuild sidebar/shell)
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(top: BorderSide(color: p.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _quickPrompts
                        .map(
                          (q) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              avatar: Icon(
                                Icons.auto_awesome,
                                size: 14,
                                color: p.goldAccent,
                              ),
                              label: Text(q),
                              onPressed: () => _sendQuery(q),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 480;
                    return Row(
                      children: [
                        IconButton.outlined(
                          tooltip: 'စာရွက်စာတမ်း ပူးတွဲစစ်ဆေးရန် (Scan Drop)',
                          onPressed: _simulateDropDocument,
                          icon: const Icon(Icons.attach_file),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _sendQuery(),
                            decoration: InputDecoration(
                              hintText: compact
                                  ? 'NRC / အိမ်ထောင်စု မေးပါ...'
                                  : 'NRC၊ အိမ်ထောင်စုအမှတ်စဉ် (သို့) မြန်မာ/အင်္ဂလိပ်ဖြင့် မေးမြန်းပါ...',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (compact)
                          IconButton.filled(
                            tooltip: 'ပို့မည်',
                            onPressed: () => _sendQuery(),
                            icon: const Icon(Icons.send_rounded, size: 19),
                          )
                        else
                          FilledButton.icon(
                            onPressed: () => _sendQuery(),
                            icon: const Icon(Icons.send_rounded, size: 18),
                            label: const Text('မေးမြန်းမည်'),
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

class _ClerkChatCaseCard extends StatelessWidget {
  const _ClerkChatCaseCard({
    required this.citizenCase,
    required this.onOpenPrecheck,
    required this.onSaveDraft,
  });

  final CitizenCase citizenCase;
  final VoidCallback onOpenPrecheck;
  final VoidCallback onSaveDraft;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  citizenCase.caseId,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Chip(
                  label: Text(citizenCase.documentType.shortLabel),
                  visualDensity: VisualDensity.compact,
                ),
                StatusBadge(status: citizenCase.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${citizenCase.applicantNameMm} • ${citizenCase.applicantNameEn}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              citizenCase.aiSummary,
              style: TextStyle(fontSize: 13.5, color: p.textSecondary),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: onOpenPrecheck,
                  icon: const Icon(Icons.fact_check_outlined, size: 16),
                  label: const Text('အသေးစိတ်စစ်ရန်'),
                ),
                OutlinedButton.icon(
                  onPressed: onSaveDraft,
                  icon: const Icon(Icons.bookmark_add_outlined, size: 16),
                  label: const Text('မူကြမ်းအဖြစ်သိမ်းရန်'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
