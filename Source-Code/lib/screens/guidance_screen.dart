import 'package:material_ui/material_ui.dart';

import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';

class _GuidanceTopic {
  const _GuidanceTopic({
    required this.id,
    required this.label,
    required this.title,
    required this.summary,
    required this.icon,
    required this.checklist,
    required this.nextSteps,
  });

  final String id;
  final String label;
  final String title;
  final String summary;
  final IconData icon;
  final List<String> checklist;
  final List<String> nextSteps;
}

const _topics = [
  _GuidanceTopic(
    id: 'vendor-contract',
    label: 'Vendor contract',
    title: 'Reviewing a vendor contract',
    summary: 'Use this reading path when a supplier sends a contract for goods or services.',
    icon: Icons.description_outlined,
    checklist: [
      'Identify the parties, services, and contract term.',
      'Check deliverables, acceptance, and payment triggers.',
      'Flag renewal, termination, and liability clauses.',
      'Note deadlines, notices, and required approvals.',
    ],
    nextSteps: [
      'Read the scope and deliverables first, then check what counts as accepted work.',
      'Match each payment term to a clear milestone, invoice, or service level.',
      'Mark notice periods and auto-renewal dates in a calendar before signing.',
      'Ask about unclear obligations, liability caps, or indemnities in writing before you commit.',
    ],
  ),
  _GuidanceTopic(
    id: 'public-service-notice',
    label: 'Public notice',
    title: 'Understanding a public service notice',
    summary: 'Work out who issued the notice, what it asks for, and which deadlines or rights are affected.',
    icon: Icons.mark_email_unread_outlined,
    checklist: [
      'Note the sender, notice type, and date received.',
      'Find the action requested and the deadline.',
      'Check the notice against your agreement or records.',
      'Keep a copy of the notice and any response.',
    ],
    nextSteps: [
      'Read once for the headline request, then again for dates and referenced documents.',
      'Confirm whether it is informational, a request for action, or a formal enforcement step.',
      'Compare the facts and figures with your contract, invoices, or prior correspondence.',
      'Respond in writing by the stated deadline and ask for clarification if anything is unclear.',
    ],
  ),
  _GuidanceTopic(
    id: 'unclear-obligations',
    label: 'Unclear obligations',
    title: 'Spotting unclear obligations',
    summary: 'Read for vague duties, missing owners, and open-ended discretion that could shift risk to you.',
    icon: Icons.manage_search_outlined,
    checklist: [
      'Highlight vague words like reasonable, promptly, or as needed.',
      'Check who must perform each duty and by when.',
      'Look for missing standards, owners, or approval steps.',
      'Note any unilateral right to change scope or price.',
    ],
    nextSteps: [
      'Turn each vague obligation into a plain question: who, what, when, and how is it measured?',
      'Check whether standards or service levels are defined elsewhere in the contract.',
      'Flag one-sided variation, suspension, or approval rights for clarification.',
      'Ask for written wording that fixes the duty, deadline, and consequence of delay.',
    ],
  ),
  _GuidanceTopic(
    id: 'termination-disputes',
    label: 'Termination & disputes',
    title: 'Reviewing termination & dispute terms',
    summary: 'Check how the contract can end, what notice is needed, and how disagreements are escalated.',
    icon: Icons.handshake_outlined,
    checklist: [
      'Find termination rights, notice periods, and cure windows.',
      'Check what happens to payments, data, and ongoing work.',
      'Note dispute stages such as escalation or mediation.',
      'Save the clauses on liability caps and survival.',
    ],
    nextSteps: [
      'Trace each termination route and note whether cause, notice, or payment is required.',
      'Read exit, handover, and survival clauses together so you know what continues after ending.',
      'Map dispute deadlines and required steps before taking a claim to a court or tribunal.',
      'Seek advice early if a termination notice or dispute deadline is close.',
    ],
  ),
];

class GuidanceScreen extends StatefulWidget {
  const GuidanceScreen({super.key});

  @override
  State<GuidanceScreen> createState() => _GuidanceScreenState();
}

class _GuidanceScreenState extends State<GuidanceScreen>
    with AutomaticKeepAliveClientMixin<GuidanceScreen> {
  int _selectedTopic = 0;
  final Map<int, Set<int>> _checkedByTopic = {
    0: {0, 1},
  };

  @override
  void initState() {
    super.initState();
    _restoreChecklists();
  }

  @override
  bool get wantKeepAlive => true;

  _GuidanceTopic get _topic => _topics[_selectedTopic];

  Set<int> get _checked =>
      _checkedByTopic.putIfAbsent(_selectedTopic, () => {});

  Future<void> _restoreChecklists() async {
    final storage = await LocalStorageService.getInstance();
    final states = await storage.getChecklistStates();
    if (!mounted) return;
    final topicIndexById = {
      for (var index = 0; index < _topics.length; index++)
        _topics[index].id: index,
    };
    setState(() {
      for (final entry in states.entries) {
        final topicIndex = topicIndexById[entry.key];
        if (topicIndex == null) continue;
        final itemCount = _topics[topicIndex].checklist.length;
        _checkedByTopic[topicIndex] = entry.value
            .map(int.tryParse)
            .whereType<int>()
            .where((index) => index >= 0 && index < itemCount)
            .toSet();
      }
    });
  }

  Future<void> _persistChecklist(int topicIndex, Set<int> checked) async {
    final storage = await LocalStorageService.getInstance();
    await storage.setChecklistState(
      _topics[topicIndex].id,
      checked.map((index) => index.toString()),
    );
  }

  void _toggleItem(int index) {
    setState(() {
      if (!_checked.add(index)) {
        _checked.remove(index);
      }
    });
    final snapshot = Set<int>.from(_checked);
    _persistChecklist(_selectedTopic, snapshot);
  }

  void _resetChecklist() {
    setState(() {
      _checked.clear();
    });
    _persistChecklist(_selectedTopic, const <int>{});
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final total = _topic.checklist.length;
    final completed = _checked.length;
    final progress = total == 0 ? 0.0 : completed / total;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Guidance'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  'Reading guidance',
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onTertiaryContainer,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        key: const ValueKey('guidance-list'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose your contract situation',
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Pick the situation that matches your document, then follow a reading checklist and step-by-step guidance.',
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  for (var index = 0; index < _topics.length; index++) ...[
                    if (index > 0) const SizedBox(width: AppSpacing.sm),
                    ChoiceChip(
                      avatar: Icon(_topics[index].icon, size: 18),
                      label: Text(_topics[index].label),
                      selected: _selectedTopic == index,
                      onSelected: (_) => setState(() => _selectedTopic = index),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.04, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Column(
                key: ValueKey('guidance-topic-$_selectedTopic'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.sm,
                                  ),
                                ),
                                child: Icon(
                                  _topic.icon,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _topic.title,
                                      style: textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _topic.summary,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Reading checklist',
                                  style: textTheme.titleSmall,
                                ),
                              ),
                              Text(
                                '$completed of $total done',
                                style: textTheme.labelSmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ...List.generate(_topic.checklist.length, (index) {
                            final isChecked = _checked.contains(index);
                            return CheckboxListTile(
                              key: ValueKey(
                                'guidance-check-$_selectedTopic-$index',
                              ),
                              value: isChecked,
                              onChanged: (_) => _toggleItem(index),
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              title: Text(
                                _topic.checklist[index],
                                style: textTheme.bodyMedium?.copyWith(
                                  decoration: isChecked
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: isChecked
                                      ? colorScheme.onSurfaceVariant
                                      : colorScheme.onSurface,
                                ),
                              ),
                            );
                          }),
                          if (completed > 0) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: _resetChecklist,
                                icon: const Icon(Icons.restart_alt, size: 18),
                                label: const Text('Reset checklist'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Step-by-step reading guidance',
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...List.generate(_topic.nextSteps.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: colorScheme.secondaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${index + 1}',
                                style: textTheme.labelMedium?.copyWith(
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                _topic.nextSteps[index],
                                style: textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              0,
            ),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: colorScheme.onTertiaryContainer,
                    size: 22,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Clausewise provides general legal education, not legal advice. Rules differ by place and situation. For urgent or high-stakes matters, contact a licensed lawyer or local legal aid service.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onTertiaryContainer,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
