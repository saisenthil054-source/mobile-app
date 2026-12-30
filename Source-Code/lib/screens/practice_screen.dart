import 'package:material_ui/material_ui.dart';

import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';

class _ClauseExercise {
  const _ClauseExercise({
    required this.title,
    required this.clause,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String title;
  final String clause;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

const _exercises = [
  _ClauseExercise(
    title: 'Spot the notice concern',
    clause: '"The landlord may enter the premises at any time, without notice, for any reason."',
    question: 'What is the main concern with this clause?',
    options: [
      'It sets a clear schedule for routine repairs.',
      'It allows entry without notice or a stated purpose.',
      'It guarantees the tenant a rent reduction.',
      'It limits the landlord to emergency visits only.',
    ],
    correctIndex: 1,
    explanation: 'The clause gives unlimited access with no notice and no stated reason. Local housing rules often require reasonable notice and a specific purpose. Check your local law before accepting wording like this.',
  ),
  _ClauseExercise(
    title: 'Watch for hidden renewal terms',
    clause: '"This agreement renews automatically for another twelve months unless either party gives written notice at least ninety days before the end date."',
    question: 'What should a reader pay attention to?',
    options: [
      'The agreement never expires.',
      'Ninety days is longer than twelve months.',
      'The deadline to cancel comes well before the end date.',
      'Written notice is not allowed under the agreement.',
    ],
    correctIndex: 2,
    explanation: 'Automatic renewal is not automatically unfair, but the cancellation window matters. If you miss the 90-day deadline, you may be locked in for another term. Mark the notice date on your calendar.',
  ),
  _ClauseExercise(
    title: 'Evaluate a broad waiver',
    clause: '"By signing below, the customer waives all rights to dispute any charge or claim relating to this purchase."',
    question: 'Why is this clause risky for the customer?',
    options: [
      'It gives the customer extra refund rights.',
      'It prevents the company from changing prices.',
      'It may remove the customer’s ability to challenge a charge.',
      'It requires the customer to pay in cash.',
    ],
    correctIndex: 2,
    explanation: 'A broad waiver can strip away dispute and refund options. Some consumer protections cannot be waived at all. Treat sweeping language with caution and ask what specific rights you are giving up.',
  ),
];

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen>
    with AutomaticKeepAliveClientMixin<PracticeScreen> {
  int _exerciseIndex = 0;
  int? _selectedOption;
  final Set<int> _correctAnswers = {};

  @override
  void initState() {
    super.initState();
    _restorePracticeProgress();
  }

  @override
  bool get wantKeepAlive => true;

  _ClauseExercise get _exercise => _exercises[_exerciseIndex];

  Future<void> _restorePracticeProgress() async {
    final storage = await LocalStorageService.getInstance();
    final progress = await storage.getUserProgress();
    if (!mounted) return;
    final restored = <int>{};
    for (final entry in progress.entries) {
      if (!entry.key.startsWith('practice:')) continue;
      final index = int.tryParse(entry.key.substring('practice:'.length));
      if (index != null &&
          index >= 0 &&
          index < _exercises.length &&
          entry.value >= 1) {
        restored.add(index);
      }
    }
    setState(() {
      _correctAnswers
        ..clear()
        ..addAll(restored);
    });
  }

  Future<void> _persistAnswer(int exerciseIndex) async {
    final storage = await LocalStorageService.getInstance();
    await storage.updateUserProgress('practice:$exerciseIndex', 1);
  }

  void _selectOption(int optionIndex) {
    if (_selectedOption != null) return;
    setState(() {
      _selectedOption = optionIndex;
      if (optionIndex == _exercise.correctIndex) {
        _correctAnswers.add(_exerciseIndex);
      }
    });
    if (optionIndex == _exercise.correctIndex) {
      _persistAnswer(_exerciseIndex);
    }
  }

  void _nextExercise() {
    setState(() {
      _exerciseIndex = (_exerciseIndex + 1) % _exercises.length;
      _selectedOption = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isAnswered = _selectedOption != null;
    final isCorrect = _selectedOption == _exercise.correctIndex;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice'),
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
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  '${_correctAnswers.length}/${_exercises.length} correct',
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSecondaryContainer,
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
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.fact_check_outlined,
                    color: colorScheme.onSecondaryContainer,
                    size: 28,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Contract reading exercises',
                          style: textTheme.titleSmall?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Read each clause closely, then choose the best answer.',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Text(
                  'Clause ${_exerciseIndex + 1} of ${_exercises.length}',
                  style: textTheme.labelMedium,
                ),
                const Spacer(),
                Text(
                  '${_correctAnswers.length} mastered',
                  style: textTheme.labelSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: LinearProgressIndicator(
                value:
                    (_exerciseIndex + (isAnswered ? 1 : 0)) / _exercises.length,
                minHeight: 6,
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
              child: Card(
                key: ValueKey('exercise-$_exerciseIndex'),
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill,
                              ),
                            ),
                            child: Text(
                              _exercise.title,
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLow,
                          border: Border(
                            left: BorderSide(
                              color: colorScheme.primary,
                              width: 4,
                            ),
                          ),
                        ),
                        child: Text(
                          _exercise.clause,
                          style: textTheme.bodyLarge?.copyWith(
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(_exercise.question, style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      ...List.generate(_exercise.options.length, (index) {
                        final isSelected = _selectedOption == index;
                        final isAnswer = index == _exercise.correctIndex;
                        final showCorrect = isAnswered && isAnswer;
                        final showWrong = isAnswered && isSelected && !isAnswer;

                        Color background = colorScheme.surfaceContainerLowest;
                        Color border = colorScheme.outlineVariant;
                        Color foreground = colorScheme.onSurface;

                        if (showCorrect) {
                          background = colorScheme.secondaryContainer;
                          border = colorScheme.secondary;
                          foreground = colorScheme.onSecondaryContainer;
                        } else if (showWrong) {
                          background = colorScheme.errorContainer;
                          border = colorScheme.error;
                          foreground = colorScheme.onErrorContainer;
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Material(
                            color: background,
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                            child: InkWell(
                              key: ValueKey(
                                'practice-option-$_exerciseIndex-$index',
                              ),
                              onTap: () => _selectOption(index),
                              borderRadius: BorderRadius.circular(AppRadii.sm),
                              child: Container(
                                padding: const EdgeInsets.all(
                                  AppSpacing.sm + 4,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.sm,
                                  ),
                                  border: Border.all(color: border),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _exercise.options[index],
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: foreground,
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    if (showCorrect) ...[
                                      const SizedBox(width: AppSpacing.sm),
                                      Icon(
                                        Icons.check_circle,
                                        size: 20,
                                        color: foreground,
                                      ),
                                    ] else if (showWrong) ...[
                                      const SizedBox(width: AppSpacing.sm),
                                      Icon(
                                        Icons.cancel,
                                        size: 20,
                                        color: foreground,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        child: isAnswered
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: AppSpacing.xs),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(
                                      AppSpacing.md,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isCorrect
                                          ? colorScheme.secondaryContainer
                                          : colorScheme.errorContainer,
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.sm,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isCorrect
                                              ? 'Good reading'
                                              : 'Not quite',
                                          style: textTheme.labelLarge?.copyWith(
                                            color: isCorrect
                                                ? colorScheme
                                                      .onSecondaryContainer
                                                : colorScheme.onErrorContainer,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          _exercise.explanation,
                                          style: textTheme.bodySmall?.copyWith(
                                            color: isCorrect
                                                ? colorScheme
                                                      .onSecondaryContainer
                                                : colorScheme.onErrorContainer,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      key: const ValueKey(
                                        'practice-next-button',
                                      ),
                                      onPressed: _nextExercise,
                                      icon: const Icon(
                                        Icons.arrow_forward,
                                        size: 18,
                                      ),
                                      label: const Text('Next clause'),
                                    ),
                                  ),
                                ],
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Text('Practice sets', style: textTheme.titleMedium),
          ),
          const _PracticeSetCard(
            title: 'Residential lease review',
            subtitle: 'Deposits, repairs, entry, and renewal terms',
            icon: Icons.home_work_outlined,
            progress: 0.6,
          ),
          const _PracticeSetCard(
            title: 'Subscription fine print',
            subtitle: 'Auto-renewals, cancellation, and price changes',
            icon: Icons.autorenew,
            progress: 0.25,
          ),
          const _PracticeSetCard(
            title: 'Freelance agreement basics',
            subtitle: 'Scope, payment timing, ownership, and termination',
            icon: Icons.handshake_outlined,
            progress: 0.0,
          ),
        ],
      ),
    );
  }
}

class _PracticeSetCard extends StatelessWidget {
  const _PracticeSetCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.progress,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Card(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Icon(icon, color: colorScheme.onPrimaryContainer),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(subtitle, style: textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text('${(progress * 100).round()}%', style: textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
