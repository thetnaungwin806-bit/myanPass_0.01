import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../models/citizen_case.dart';
import '../models/hierarchy_models.dart';
import '../theme/app_theme.dart';
import '../widgets/cross_check_card.dart';
import '../widgets/hierarchy_diagram_card.dart';
import '../widgets/status_badge.dart';

class _Msg {
  const _Msg({
    required this.id,
    required this.isUser,
    required this.text,
    this.hierarchy,
    this.crossCheck,
    this.cases = const [],
  });

  final String id;
  final bool isUser;
  final String text;
  final HierarchyResponse? hierarchy;
  final CrossCheckResponse? crossCheck;
  final List<CitizenCase> cases;
}

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key, required this.controller});

  final ClerkAppController controller;

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final ValueNotifier<List<_Msg>> _messages = ValueNotifier(const []);
  final ValueNotifier<bool> _typing = ValueNotifier(false);
  int _seq = 1;

  static const _suggestions = [
    '၁-ဆင့် ဆွေစဉ်မျိုးဆက် စစ်ရန်',
    'အလုပ်အကိုင် ဇယားကြည့်ရန်',
    'ကွဲလွဲချက် ၂-ဆင့် စစ်ရန်',
  ];

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    _messages.dispose();
    _typing.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _typing.value) return;
    if (preset == null) _input.clear();

    _messages.value = [
      ..._messages.value,
      _Msg(id: 'm${_seq++}', isUser: true, text: text),
    ];
    _typing.value = true;
    _scrollToEnd();

    try {
      final lower = text.toLowerCase();
      final isCrossCheck = text.contains('ကွဲလွဲချက်') ||
          lower.contains('cross-check') ||
          lower.contains('cross check');
      final isHierarchy = !isCrossCheck &&
          (text.contains('ဆွေစဉ်မျိုးဆက်') ||
              text.contains('အလုပ်အကိုင်') ||
              text.contains('နေရပ်') ||
              lower.contains('hierarchy') ||
              lower.contains('relation'));

      if (isCrossCheck) {
        final degree =
            (text.contains('၂-ဆင့်') || lower.contains('2-degree')) ? 2 : 1;
        final cc = await widget.controller.apiService.crossCheck(
          householdSerial: 'HH-DEMO-1001',
          degree: degree,
        );
        _messages.value = [
          ..._messages.value,
          _Msg(
            id: 'm${_seq++}',
            isUser: false,
            text: cc.summary,
            crossCheck: cc,
          ),
        ];
      } else if (isHierarchy) {
        final h = await widget.controller.apiService.nlHierarchy(text);
        _messages.value = [
          ..._messages.value,
          _Msg(
            id: 'm${_seq++}',
            isUser: false,
            text: h.summary,
            hierarchy: h,
          ),
        ];
      } else {
        final res =
            await widget.controller.apiService.naturalLanguageQuery(text);
        _messages.value = [
          ..._messages.value,
          _Msg(
            id: 'm${_seq++}',
            isUser: false,
            text: res.answer,
            cases: res.matchedCases,
          ),
        ];
      }
    } finally {
      _typing.value = false;
      _scrollToEnd();
    }
  }

  Future<void> _attachSample() async {
    if (_typing.value) return;
    _messages.value = [
      ..._messages.value,
      _Msg(
        id: 'm${_seq++}',
        isUser: true,
        text: 'ပုံစံ ၆၆/၆ နမူနာ စစ်ဆေးပေးပါ',
      ),
    ];
    _typing.value = true;
    _scrollToEnd();

    final saved = await widget.controller.createRecord(
      applicantNameMm: 'ကိုဖြိုးမင်းသူ',
      applicantNameEn: 'Ko Phyo Min Thu',
      fatherNameMm: 'ဦးသန်းထွန်း',
      nrc: '9/CHANMYA(N)000841',
      dob: '1996-06-14',
      township: 'Mandalay',
      documentType: DocumentType.householdList,
      householdSerial: 'HH-DEMO-55190',
      profession: 'Accountant',
      currentCity: 'Mandalay',
    );
    _messages.value = [
      ..._messages.value,
      _Msg(
        id: 'm${_seq++}',
        isUser: false,
        text: 'စာဖတ်ပြီး ${saved.caseId} အဖြစ် သိမ်းဆည်းပြီးပါသည်။',
        cases: [saved],
      ),
    ];
    _typing.value = false;
    _scrollToEnd();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Column(
      children: [
        Expanded(
          child: ListenableBuilder(
            listenable: Listenable.merge([_messages, _typing]),
            builder: (context, _) {
              final list = _messages.value;
              final isTyping = _typing.value;

              if (list.isEmpty) {
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'ဘာကူညီပေးရမလဲ?',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: p.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.center,
                            children: _suggestions
                                .map(
                                  (s) => OutlinedButton(
                                    onPressed: () => _send(s),
                                    style: OutlinedButton.styleFrom(
                                      shape: const StadiumBorder(),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 10,
                                      ),
                                    ),
                                    child: Text(s),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return ListView.builder(
                controller: _scroll,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                itemCount: list.length + (isTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (isTyping && index == list.length) {
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 780),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              'စစ်ဆေးနေပါသည်...',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: p.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  final m = list[index];
                  return Center(
                    key: ValueKey(m.id),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 780),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: m.isUser
                            ? Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.subtleSurface,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Text(
                                    m.text,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m.text,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      height: 1.55,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                  if (m.hierarchy != null) ...[
                                    const SizedBox(height: 10),
                                    HierarchyDiagramCard(
                                      response: m.hierarchy!,
                                      onViewDetails: () => widget.controller
                                          .openInGraph('HH-DEMO-1001'),
                                    ),
                                  ],
                                  if (m.crossCheck != null) ...[
                                    const SizedBox(height: 10),
                                    CrossCheckCard(
                                      response: m.crossCheck!,
                                      onViewDetails: () => widget.controller
                                          .openInCrossCheck(
                                        m.crossCheck!.householdSerial ??
                                            'HH-DEMO-1001',
                                      ),
                                    ),
                                  ],
                                  if (m.cases.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    ...m.cases.map(
                                      (c) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 8),
                                        child: Card(
                                          child: ListTile(
                                            title: Text(
                                              c.applicantNameMm,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            subtitle: Text(
                                              c.fieldValue('nrc',
                                                  fallback: c.caseId),
                                            ),
                                            trailing:
                                                StatusBadge(status: c.status),
                                            onTap: () => widget.controller
                                                .openInCrossCheck(
                                              c.fieldValue(
                                                'nrc',
                                                fallback: c.caseId,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'စာရွက်စာတမ်း တင်ရန်',
                        onPressed: _attachSample,
                        icon: Icon(
                          Icons.attach_file,
                          size: 20,
                          color: p.textSecondary,
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _input,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: const InputDecoration(
                            hintText: 'မေးမြန်းလိုသည်ကို ရိုက်ထည့်ပါ...',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton.filled(
                        onPressed: () => _send(),
                        style: IconButton.styleFrom(
                          backgroundColor: p.accent,
                          foregroundColor:
                              Theme.of(context).colorScheme.onPrimary,
                        ),
                        icon: const Icon(Icons.arrow_upward, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
