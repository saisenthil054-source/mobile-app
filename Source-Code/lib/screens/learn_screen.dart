import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class _LearnModule {
  const _LearnModule({
    required this.id,
    required this.title,
    required this.track,
    required this.description,
    required this.lessons,
    required this.minutes,
    required this.progress,
    required this.icon,
  });

  final String id;
  final String title;
  final String track;
  final String description;
  final int lessons;
  final int minutes;
  final double progress;
  final IconData icon;
}

const _tracks = ['All', 'Foundations', 'Housing', 'Work', 'Consumer'];

const _modules = [
  _LearnModule(
    id: 'contracts-basics',
    title: 'Contracts: The Basics',
    track: 'Foundations',
    description: 'Learn what makes an agreement enforceable and where key terms usually hide.',
    lessons: 4,
    minutes: 18,
    progress: 0.75,
    icon: Icons.description_outlined,
  ),
  _LearnModule(
    id: 'tenant-rights',
    title: 'Tenant Rights & Leases',
    track: 'Housing',
    description: 'Understand rent, repairs, deposits, and notice rules before you sign or move.',
    lessons: 5,
    minutes: 22,
    progress: 0.4,
    icon: Icons.home_work_outlined,
  ),
  _LearnModule(
    id: 'starting-a-job',
    title: 'Starting a New Job',
    track: 'Work',
    description: 'Review offer letters, pay terms, working hours, and workplace protections.',
    lessons: 4,
    minutes: 16,
    progress: 0.0,
    icon: Icons.badge_outlined,
  ),
  _LearnModule(
    id: 'consumer-refunds',
    title: 'Purchases & Refunds',
    track: 'Consumer',
    description: 'Know your options when a product is faulty, late, or not as described.',
    lessons: 3,
    minutes: 12,
    progress: 1.0,
    icon: Icons.shopping_bag_outlined,
  ),
  _LearnModule(
    id: 'legal-notices',
    title: 'Understanding Legal Notices',
    track: 'Foundations',
    description: 'Read letters, demands, and official notices with a clear checklist of deadlines.',
    lessons: 4,
    minutes: 15,
    progress: 0.0,
    icon: Icons.mark_email_unread_outlined,
  ),
  _LearnModule(
    id: 'workplace-safety',
    title: 'Workplace Safety & Reporting',
    track: 'Work',
    description: 'Recognise unsafe conditions and learn lawful ways to raise a concern at work.',
    lessons: 4,
    minutes: 14,
    progress: 0.2,
    icon: Icons.health_and_safety_outlined,
  ),
];

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen>
    with AutomaticKeepAliveClientMixin<LearnScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _bookmarked = {'tenant-rights'};
  String _selectedTrack = 'All';

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_LearnModule> get _visibleModules {
    final query = _searchController.text.trim().toLowerCase();
    return _modules.where((module) {
      final matchesTrack =
          _selectedTrack == 'All' || module.track == _selectedTrack;
      final matchesQuery =
          query.isEmpty ||
          module.title.toLowerCase().contains(query) ||
          module.description.toLowerCase().contains(query) ||
          module.track.toLowerCase().contains(query);
      return matchesTrack && matchesQuery;
    }).toList();
  }

  void _toggleBookmark(String id) {
    setState(() {
      if (!_bookmarked.add(id)) {
        _bookmarked.remove(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final modules = _visibleModules;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learn'),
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
                  '4 in progress',
                  style: theme.textTheme.labelSmall?.copyWith(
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
            child: _LearnHero(
              textTheme: theme.textTheme,
              colorScheme: colorScheme,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: TextField(
              key: const ValueKey('learn-search-field'),
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search modules and topics',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: _tracks.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final track = _tracks[index];
                return ChoiceChip(
                  label: Text(track),
                  selected: _selectedTrack == track,
                  onSelected: (_) => setState(() => _selectedTrack = track),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _selectedTrack == 'All'
                        ? 'Explore modules'
                        : '$_selectedTrack modules',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  '${modules.length} shown',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (modules.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off,
                    size: 44,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('No modules found', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Try a different topic or clear your search.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _selectedTrack = 'All');
                    },
                    child: const Text('Reset filters'),
                  ),
                ],
              ),
            )
          else
            ...modules.map(
              (module) => _ModuleCard(
                module: module,
                isBookmarked: _bookmarked.contains(module.id),
                onBookmark: () => _toggleBookmark(module.id),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Opening "${module.title}"'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _LearnHero extends StatelessWidget {
  const _LearnHero({required this.textTheme, required this.colorScheme});

  final TextTheme textTheme;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: colorScheme.onPrimary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: Text(
              'LEGAL EDUCATION',
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onPrimary,
                letterSpacing: 1.0,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Build legal confidence, one clear lesson at a time.',
            style: textTheme.headlineSmall?.copyWith(
              color: colorScheme.onPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Short, plain-language modules on everyday contracts, rights, and responsibilities.',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onPrimary.withValues(alpha: 0.88),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _HeroStat(
                value: '6',
                label: 'modules',
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
              const SizedBox(width: AppSpacing.lg),
              _HeroStat(
                value: '4',
                label: 'in progress',
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
              const SizedBox(width: AppSpacing.lg),
              _HeroStat(
                value: '1',
                label: 'completed',
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.value,
    required this.label,
    required this.colorScheme,
    required this.textTheme,
  });

  final String value;
  final String label;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: textTheme.titleLarge?.copyWith(
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onPrimary.withValues(alpha: 0.82),
          ),
        ),
      ],
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.isBookmarked,
    required this.onBookmark,
    required this.onTap,
  });

  final _LearnModule module;
  final bool isBookmarked;
  final VoidCallback onBookmark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isComplete = module.progress >= 1;
    final isStarted = module.progress > 0;

    return Card(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Icon(
                      module.icon,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(module.title, style: textTheme.titleSmall),
                        const SizedBox(height: 2),
                        Text(module.track, style: textTheme.labelSmall),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onBookmark,
                    tooltip: isBookmarked
                        ? 'Remove saved module'
                        : 'Save module',
                    icon: Icon(
                      isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: isBookmarked
                          ? colorScheme.secondary
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(module.description, style: textTheme.bodySmall),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text('${module.lessons} lessons', style: textTheme.bodySmall),
                  const SizedBox(width: AppSpacing.md),
                  Icon(
                    Icons.schedule,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text('${module.minutes} min', style: textTheme.bodySmall),
                  const Spacer(),
                  if (isComplete)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 16,
                          color: colorScheme.secondary,
                        ),
                        const SizedBox(width: 4),
                        Text('Completed', style: textTheme.labelSmall),
                      ],
                    )
                  else if (!isStarted)
                    Text(
                      'Start',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                ],
              ),
              if (isStarted && !isComplete) ...[
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: LinearProgressIndicator(
                    value: module.progress,
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${(module.progress * 100).round()}% complete',
                  style: textTheme.labelSmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
