import 'package:material_ui/material_ui.dart';

import '../models/clausewise_models.dart';
import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';

class _CompletedLesson {
  const _CompletedLesson({
    required this.id,
    required this.title,
    required this.track,
    required this.completedAt,
    required this.minutes,
  });

  final String id;
  final String title;
  final String track;
  final String completedAt;
  final int minutes;
}

const _lessonCatalog = [
  _CompletedLesson(
    id: 'public-procurement-tenders',
    title: 'Public Procurement & Tenders',
    track: 'Procurement',
    completedAt: 'Saved offline',
    minutes: 12,
  ),
  _CompletedLesson(
    id: 'municipal-service-agreements',
    title: 'Municipal Service Agreements',
    track: 'Municipal',
    completedAt: 'Saved offline',
    minutes: 9,
  ),
  _CompletedLesson(
    id: 'grant-funding-terms',
    title: 'Grant & Funding Terms',
    track: 'Grants',
    completedAt: 'Saved offline',
    minutes: 11,
  ),
  _CompletedLesson(
    id: 'data-privacy-clauses',
    title: 'Data & Privacy Clauses',
    track: 'Privacy',
    completedAt: 'Saved offline',
    minutes: 14,
  ),
  _CompletedLesson(
    id: 'termination-dispute-resolution',
    title: 'Termination & Dispute Resolution',
    track: 'Disputes',
    completedAt: 'Saved offline',
    minutes: 13,
  ),
  _CompletedLesson(
    id: 'liability-indemnification',
    title: 'Liability & Indemnification',
    track: 'Liability',
    completedAt: 'Saved offline',
    minutes: 10,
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
  final List<LearningLogEntry> _reflections = [];
  final List<_CompletedLesson> _completedLessons = [];

  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadJournalData();
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _reflectionController.dispose();
    super.dispose();
  }

  Future<void> _loadJournalData() async {
    final storage = await LocalStorageService.getInstance();
    final entries = await storage.getJournalEntries();
    final completedIds = await storage.getCompletedLessonIds();
    if (!mounted) return;
    final knownIds = _lessonCatalog.map((lesson) => lesson.id).toSet();
    setState(() {
      _reflections
        ..clear()
        ..addAll(
          entries.where(
            (entry) => entry.entryType == LearningLogEntryType.reflection,
          ),
        );
      _completedLessons
        ..clear()
        ..addAll([
          for (final lesson in _lessonCatalog)
            if (completedIds.contains(lesson.id)) lesson,
          for (final id in completedIds)
            if (!knownIds.contains(id))
              _CompletedLesson(
                id: id,
                title: id,
                track: 'Learning',
                completedAt: 'Saved offline',
                minutes: 0,
              ),
        ]);
    });
  }

  Future<void> _saveReflection() async {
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
    final storage = await LocalStorageService.getInstance();
    final entry = await storage.addReflection(text);
    if (!mounted) return;
    setState(() {
      _reflections.insert(0, entry);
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

  String _formatEntryDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 24 && now.day == date.day) return 'Today';
    if (difference.inDays < 2) return 'Yesterday';
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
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
            if (_completedLessons.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'Complete a module in Learn and it will be saved here.',
                  style: textTheme.bodySmall,
                ),
              )
            else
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
                (reflection) => _ReflectionCard(
                  reflection: reflection,
                  dateLabel: _formatEntryDate(reflection.occurredAt),
                ),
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
  const _ReflectionCard({required this.reflection, required this.dateLabel});

  final LearningLogEntry reflection;
  final String dateLabel;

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
                  child: Text(reflection.title, style: textTheme.labelMedium),
                ),
                Text(dateLabel, style: textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(reflection.notes, style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
