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
    id: 'renting',
    label: 'Renting',
    title: 'Repairs, deposits & lease problems',
    summary: 'Use this checklist when a repair is being ignored, a deposit is withheld, or a lease term feels unclear.',
    icon: Icons.home_work_outlined,
    checklist: [
      'Read your lease and any notices carefully.',
      'Photograph or record the issue with dates.',
      'Send a written repair or refund request.',
      'Keep copies of replies, receipts, and messages.',
    ],
    nextSteps: [
      'Check local notice rules and repair deadlines for your area.',
      'Put your request in writing and keep proof of delivery.',
      'Ask your local tenant advice service or housing authority for help.',
      'Get legal advice before withholding rent or ending a lease early.',
    ],
  ),
  _GuidanceTopic(
    id: 'work',
    label: 'Work',
    title: 'Pay, hours & workplace concerns',
    summary: 'Organise the facts first, then use the right internal and public channels for a workplace issue.',
    icon: Icons.badge_outlined,
    checklist: [
      'Keep your contract, payslips, and written policies.',
      'Record dates, hours, and what was said.',
      'Review the workplace complaint procedure.',
      'Report safety concerns to the right person in writing.',
    ],
    nextSteps: [
      'Raise the issue informally with your manager or HR.',
      'Submit a written complaint following the company policy.',
      'Contact your labour office or workplace regulator if unresolved.',
      'Speak with a workplace adviser before resigning or making a claim.',
    ],
  ),
  _GuidanceTopic(
    id: 'consumer',
    label: 'Consumer',
    title: 'Refunds, cancellations & faulty goods',
    summary: 'Know what you agreed to, what went wrong, and how to ask for a fair remedy without losing your rights.',
    icon: Icons.shopping_bag_outlined,
    checklist: [
      'Save the order confirmation, receipt, and product listing.',
      'Note the delivery date and any promised terms.',
      'Contact the seller in writing with a clear request.',
      'Check the returns policy and your local consumer rights.',
    ],
    nextSteps: [
      'Ask the seller for a repair, replacement, or refund in writing.',
      'Give a reasonable deadline for the seller to respond.',
      'Use your card provider’s dispute process if payment is protected.',
      'Contact your local consumer protection office for guidance.',
    ],
  ),
  _GuidanceTopic(
    id: 'notices',
    label: 'Notices',
    title: 'Official letters & legal deadlines',
    summary: 'A notice can start a clock. Identify who sent it, what they want, and the exact date you must act.',
    icon: Icons.mark_email_unread_outlined,
    checklist: [
      'Note the date the notice was sent and received.',
      'Identify the sender, claim, and deadline.',
      'Keep the original letter and envelope.',
      'Check whether the notice matches your agreement.',
    ],
    nextSteps: [
      'Write down every deadline in a calendar.',
      'Reply in writing if you dispute or need more information.',
      'Contact the relevant authority or legal aid service promptly.',
      'Do not ignore a court or official notice — seek advice early.',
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
                  'General guidance',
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
                  'Your situation, step by step',
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Pick a topic for a practical checklist and lawful next steps. You can tick items off as you go.',
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: _topics.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final topic = _topics[index];
                return ChoiceChip(
                  avatar: Icon(topic.icon, size: 18),
                  label: Text(topic.label),
                  selected: _selectedTopic == index,
                  onSelected: (_) => setState(() => _selectedTopic = index),
                );
              },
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
                                  'Your checklist',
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
                  Text('Lawful next steps', style: textTheme.titleMedium),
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
