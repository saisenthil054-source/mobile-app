import 'package:material_ui/material_ui.dart';

import '../data/glossary_terms.dart';
import '../data/lesson_content.dart';
import '../models/clausewise_models.dart';
import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';
import 'glossary_screen.dart';

class LessonDetailScreen extends StatefulWidget {
  const LessonDetailScreen({super.key, required this.topicId});

  final String topicId;

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  bool _isLearned = false;
  bool _isSaving = false;

  LessonContent get _content => lessonContentFor(widget.topicId);

  @override
  void initState() {
    super.initState();
    _loadCompletion();
  }

  Future<void> _loadCompletion() async {
    final storage = await LocalStorageService.getInstance();
    final learned = await storage.isLessonCompleted(widget.topicId);
    if (!mounted) return;
    setState(() => _isLearned = learned);
  }

  void _openGlossaryTerm(LessonTerm term) {
    final glossaryTerm =
        findGlossaryTerm(term.term) ??
        GlossaryTerm(term: term.term, definition: term.meaning);
    showGlossaryTermSheet(context, glossaryTerm);
  }

  Future<void> _markAsLearned() async {
    if (_isLearned || _isSaving) return;
    setState(() => _isSaving = true);
    final content = _content;
    final storage = await LocalStorageService.getInstance();
    await storage.updateUserProgress(content.id, 1);
    await storage.markLessonCompleted(content.id);
    await storage.upsertJournalEntry(
      LearningLogEntry(
        id: 'lesson-${content.id}',
        entryType: LearningLogEntryType.lessonCompleted,
        title: content.title,
        occurredAt: DateTime.now(),
        lessonId: content.id,
        durationMinutes: content.minutes,
      ),
    );
    if (!mounted) return;
    setState(() {
      _isLearned = true;
      _isSaving = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Completion saved for "${content.title}".'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final content = _content;

    return Scaffold(
      appBar: AppBar(title: const Text('Lesson details')),
      body: ListView(
        key: const ValueKey('lesson-detail-list'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          _LessonHeader(content: content),
          _SectionCard(
            key: const ValueKey('lesson-section-what'),
            icon: Icons.menu_book_outlined,
            title: 'What This Clause Means',
            accentColor: colorScheme.primary,
            child: Text(
              content.whatItMeans,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ),
          _SectionCard(
            key: const ValueKey('lesson-section-why'),
            icon: Icons.account_balance_outlined,
            title: 'Why It Matters in Public Contracts',
            accentColor: colorScheme.secondary,
            child: _BulletList(items: content.whyItMatters),
          ),
          _SectionCard(
            key: const ValueKey('lesson-section-misunderstandings'),
            icon: Icons.lightbulb_outline,
            title: 'Common Misunderstandings',
            accentColor: colorScheme.tertiary,
            child: _BulletList(
              items: content.commonMisunderstandings,
              bulletColor: colorScheme.tertiary,
            ),
          ),
          _SectionCard(
            key: const ValueKey('lesson-section-terms'),
            icon: Icons.key_outlined,
            title: 'Key Terms to Spot',
            accentColor: colorScheme.secondary,
            child: _KeyTermsList(
              terms: content.keyTerms,
              onTermTap: _openGlossaryTerm,
            ),
          ),
          const _LessonDisclaimer(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLowest,
            border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: SizedBox(
              height: 50,
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const ValueKey('lesson-mark-learned-button'),
                onPressed: _isLearned || _isSaving ? null : _markAsLearned,
                icon: Icon(
                  _isLearned ? Icons.check_circle : Icons.check_circle_outline,
                ),
                label: Text(
                  _isLearned
                      ? 'Marked as Learned'
                      : _isSaving
                      ? 'Saving...'
                      : 'Mark as Learned',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LessonHeader extends StatelessWidget {
  const _LessonHeader({required this.content});

  final LessonContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _MetaBadge(
                icon: Icons.signal_cellular_alt_rounded,
                label: content.difficulty,
                backgroundColor: _difficultyBackground(
                  colorScheme,
                  content.difficulty,
                ),
                foregroundColor: _difficultyForeground(
                  colorScheme,
                  content.difficulty,
                ),
              ),
              _MetaBadge(
                icon: Icons.schedule_rounded,
                label: '${content.minutes} min read',
                backgroundColor: colorScheme.secondaryContainer,
                foregroundColor: colorScheme.onSecondaryContainer,
              ),
              _MetaBadge(
                icon: Icons.folder_outlined,
                label: content.track,
                backgroundColor: colorScheme.surfaceContainerHigh,
                foregroundColor: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            content.title,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            content.summary,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Color _difficultyBackground(ColorScheme colorScheme, String difficulty) {
    switch (difficulty) {
      case 'Beginner':
        return colorScheme.secondaryContainer;
      case 'Intermediate':
        return colorScheme.tertiaryContainer;
      case 'Advanced':
        return colorScheme.errorContainer;
      default:
        return colorScheme.surfaceContainerHighest;
    }
  }

  Color _difficultyForeground(ColorScheme colorScheme, String difficulty) {
    switch (difficulty) {
      case 'Beginner':
        return colorScheme.onSecondaryContainer;
      case 'Intermediate':
        return colorScheme.onTertiaryContainer;
      case 'Advanced':
        return colorScheme.onErrorContainer;
      default:
        return colorScheme.onSurfaceVariant;
    }
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.accentColor,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Color accentColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Card(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: Icon(icon, size: 20, color: accentColor),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            child,
          ],
        ),
      ),
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({required this.items, this.bulletColor});

  final List<String> items;
  final Color? bulletColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bullet = bulletColor ?? colorScheme.secondary;

    return Column(
      children: [
        for (var index = 0; index < items.length; index++)
          Padding(
            padding: EdgeInsets.only(
              bottom: index == items.length - 1 ? 0 : AppSpacing.sm + 2,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: bullet,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 2),
                Expanded(
                  child: Text(
                    items[index],
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _KeyTermsList extends StatelessWidget {
  const _KeyTermsList({required this.terms, required this.onTermTap});

  final List<LessonTerm> terms;
  final ValueChanged<LessonTerm> onTermTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      children: [
        for (var index = 0; index < terms.length; index++)
          Padding(
            padding: EdgeInsets.only(
              bottom: index == terms.length - 1 ? 0 : AppSpacing.sm,
            ),
            child: Container(
              key: ValueKey('lesson-term-${terms[index].term}'),
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm + 4),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadii.sm),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ActionChip(
                    key: ValueKey('lesson-term-chip-${terms[index].term}'),
                    onPressed: () => onTermTap(terms[index]),
                    avatar: Icon(
                      Icons.touch_app_outlined,
                      size: 16,
                      color: colorScheme.onSecondaryContainer,
                    ),
                    label: Text(terms[index].term),
                    labelStyle: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                    backgroundColor: colorScheme.secondaryContainer,
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  Text(
                    terms[index].meaning,
                    style: textTheme.bodySmall?.copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foregroundColor),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonDisclaimer extends StatelessWidget {
  const _LessonDisclaimer();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              Icons.info_outline,
              size: 16,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'General educational information only — not formal legal advice.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
