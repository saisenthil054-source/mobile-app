import 'package:material_ui/material_ui.dart';

import '../data/glossary_terms.dart';
import '../theme/app_theme.dart';

class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key});

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedLetter = 'All';

  List<String> get _letters {
    final letters = sortedGlossaryTerms
        .map((term) => term.letter)
        .toSet()
        .toList();
    letters.sort();
    return letters;
  }

  List<GlossaryTerm> get _filteredTerms {
    final query = _searchController.text.trim().toLowerCase();
    return sortedGlossaryTerms.where((term) {
      final matchesLetter =
          _selectedLetter == 'All' || term.letter == _selectedLetter;
      final matchesQuery =
          query.isEmpty ||
          term.term.toLowerCase().contains(query) ||
          term.definition.toLowerCase().contains(query) ||
          term.aliases.any((alias) => alias.toLowerCase().contains(query));
      return matchesLetter && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final terms = _filteredTerms;
    final letters = _letters;

    return Scaffold(
      appBar: AppBar(title: const Text('Public Contract Glossary')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: TextField(
              key: const ValueKey('glossary-search-field'),
              controller: _searchController,
              onChanged: (_) => setState(() => _selectedLetter = 'All'),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search terms and definitions',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                        onPressed: _clearSearch,
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: letters.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return ChoiceChip(
                    key: const ValueKey('glossary-letter-All'),
                    label: const Text('All'),
                    selected: _selectedLetter == 'All',
                    onSelected: (_) => setState(() => _selectedLetter = 'All'),
                  );
                }
                final letter = letters[index - 1];
                return ChoiceChip(
                  key: ValueKey('glossary-letter-$letter'),
                  label: Text(letter),
                  selected: _selectedLetter == letter,
                  onSelected: (_) => setState(() => _selectedLetter = letter),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'A–Z public contract terms',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${terms.length} terms',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: terms.isEmpty
                ? _EmptyGlossary(query: _searchController.text.trim())
                : ListView(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                    children: _buildEntries(terms),
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildEntries(List<GlossaryTerm> terms) {
    final entries = <Widget>[];
    String? previousLetter;
    for (final term in terms) {
      if (term.letter != previousLetter) {
        entries.add(
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              previousLetter == null ? AppSpacing.xs : AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Text(
              term.letter,
              key: ValueKey('glossary-section-${term.letter}'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        );
        previousLetter = term.letter;
      }
      entries.add(_GlossaryTermCard(term: term));
    }
    return entries;
  }
}

class _GlossaryTermCard extends StatelessWidget {
  const _GlossaryTermCard({required this.term});

  final GlossaryTerm term;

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
      child: InkWell(
        key: ValueKey('glossary-term-${term.id}'),
        onTap: () => showGlossaryTermSheet(context, term),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      term.term,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                term.definition,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(height: 1.45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyGlossary extends StatelessWidget {
  const _EmptyGlossary({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              size: 44,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('No glossary terms found', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              query.isEmpty
                  ? 'Try a different letter.'
                  : 'Try a different word for "$query".',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showGlossaryTermSheet(BuildContext context, GlossaryTerm term) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final colorScheme = theme.colorScheme;
      final textTheme = theme.textTheme;

      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.75,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    'GLOSSARY TERM',
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  term.term,
                  key: const ValueKey('glossary-sheet-title'),
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  term.definition,
                  key: const ValueKey('glossary-sheet-definition'),
                  style: textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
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
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
