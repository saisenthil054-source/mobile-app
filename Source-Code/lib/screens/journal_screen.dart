import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class _CompletedLesson {
  const _CompletedLesson({
    required this.title,
    required this.track,
    required this.completedAt,
    required this.minutes,
  });

  final String title;
  final String track;
  final String completedAt;
  final int minutes;
}

class _JournalReflection {
  const _JournalReflection({
    required this.text,
    required this.createdAt,
    required this.lesson,
  });

  final String text;
  final String createdAt;
  final String lesson;
}

const _completedLessons = [
  _CompletedLesson(
    title: 'Contracts: The Basics',
    track: 'Foundations',
    completedAt: 'Today',
    minutes: 18,
  ),
  _CompletedLesson(
    title: 'Reading a Residential Lease',
    track: 'Housing',
    completedAt: 'Yesterday',
    minutes: 12,
  ),
  _CompletedLesson(
    title: 'When a Legal Notice Arrives',
    track: 'Foundations',
    completedAt: '3 days ago',
    minutes: 10,
  ),
  _CompletedLesson(
    title: 'Refunds & Return Policies',
    track: 'Consumer',
    completedAt: 'Last week',
    minutes: 9,
  ),
];

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen>
    with AutomaticKeepAliveClientMixin<JournalScreen> {
  final TextEditingController _reflectionController = TextEditingController();
  final List<_JournalReflection> _reflections = [
    const _JournalReflection(
      text: 'A contract can look standard and still contain a notice window that shortens my options. I will mark renewal dates immediately.',
      createdAt: 'Yesterday',
      lesson: 'Contracts: The Basics',
    ),
    const _JournalReflection(
      text: 'For a repair request, keep it in writing and include dated photos. A clear timeline makes follow-up much easier.',
      createdAt: '3 days ago',
      lesson: 'Reading a Residential Lease',
    ),
  ];

  String _selectedFilter = 'All';

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _reflectionController.dispose();
    super.dispose();
  }

  void _saveReflection() {
    final text = _reflectionController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Write a short reflection before saving.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    setState(() {
      _reflections.insert(
        0,
        _JournalReflection(
          text: text,
          createdAt: 'Just now',
          lesson: 'Personal reflection',
        ),
      );
      _selectedFilter = 'All';
      _reflectionController.clear();
    });
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reflection added to your journal.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final showLessons = _selectedFilter != 'Notes';
    final showNotes = _selectedFilter != 'Lessons';
    final totalMinutes = _completedLessons.fold<int>(
      0,
      (total, lesson) => total + lesson.minutes,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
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
                  '5 day streak',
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
        key: const ValueKey('journal-list'),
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
                Text('Your learning record', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Revisit completed lessons, keep personal notes, and see your progress over time.',
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: _StatCard(
                    value: '${_completedLessons.length}',
                    label: 'Lessons done',
                    icon: Icons.check_circle_outline,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _StatCard(
                    value: '$totalMinutes',
                    label: 'Minutes learned',
                    icon: Icons.schedule,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _StatCard(
                    value: '${_reflections.length}',
                    label: 'Reflections',
                    icon: Icons.edit_note,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.edit_note,
                          color: colorScheme.primary,
                          size: 22,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Add a reflection',
                            style: textTheme.titleSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      key: const ValueKey('journal-reflection-field'),
                      controller: _reflectionController,
                      maxLines: 3,
                      minLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'What did you learn today?',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        key: const ValueKey('journal-save-button'),
                        onPressed: _saveReflection,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Save reflection'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              children: [
                for (final filter in const ['All', 'Lessons', 'Notes']) ...[
                  ChoiceChip(
                    label: Text(filter),
                    selected: _selectedFilter == filter,
                    onSelected: (_) => setState(() => _selectedFilter = filter),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ),
          if (showLessons) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Text('Completed lessons', style: textTheme.titleMedium),
            ),
            ..._completedLessons.map(
              (lesson) => _LessonRecordCard(lesson: lesson),
            ),
          ],
          if (showNotes) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Text('Personal notes', style: textTheme.titleMedium),
            ),
            if (_reflections.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'No reflections yet. Add one above to keep track of what clicked.',
                  style: textTheme.bodySmall,
                ),
              )
            else
              ..._reflections.map(
                (reflection) => _ReflectionCard(reflection: reflection),
              ),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.md,
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: colorScheme.primary),
            const SizedBox(height: AppSpacing.xs),
            Text(value, style: textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonRecordCard extends StatelessWidget {
  const _LessonRecordCard({required this.lesson});

  final _CompletedLesson lesson;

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
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Reviewing "${lesson.title}"'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          child: Icon(
            Icons.check_circle_outline,
            color: colorScheme.onSecondaryContainer,
          ),
        ),
        title: Text(lesson.title, style: textTheme.titleSmall),
        subtitle: Text(
          '${lesson.track} · ${lesson.minutes} min · ${lesson.completedAt}',
          style: textTheme.bodySmall,
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ReflectionCard extends StatelessWidget {
  const _ReflectionCard({required this.reflection});

  final _JournalReflection reflection;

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.sticky_note_2_outlined,
                  size: 18,
                  color: colorScheme.secondary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(reflection.lesson, style: textTheme.labelMedium),
                ),
                Text(reflection.createdAt, style: textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(reflection.text, style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
