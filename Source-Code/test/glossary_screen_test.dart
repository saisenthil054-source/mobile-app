import 'package:dogparksnear/data/glossary_terms.dart';
import 'package:dogparksnear/screens/glossary_screen.dart';
import 'package:dogparksnear/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'glossary is alphabetical and includes required public contract terms',
    () {
      final names = sortedGlossaryTerms
          .map((term) => term.term.toLowerCase())
          .toList();
      expect(names, equals([...names]..sort()));

      for (final name in [
        'Force Majeure',
        'Indemnity',
        'Subcontracting',
        'Audit Rights',
        'Termination for Convenience',
      ]) {
        final term = findGlossaryTerm(name);
        expect(term, isNotNull, reason: 'Missing glossary term: $name');
        expect(term!.definition, isNotEmpty);
      }

      expect(findGlossaryTerm('KPI')?.term, 'Key Performance Indicator (KPI)');
      expect(findGlossaryTerm('Indemnification')?.term, 'Indemnity');
    },
  );

  testWidgets('glossary is searchable, filterable, and opens term details', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const GlossaryScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Public Contract Glossary'), findsOneWidget);
    expect(find.text('A–Z public contract terms'), findsOneWidget);
    final searchField = find.byKey(const ValueKey('glossary-search-field'));

    const searches = {
      'force majeure': 'Force Majeure',
      'indemnity': 'Indemnity',
      'subcontracting': 'Subcontracting',
      'audit': 'Audit Rights',
      'termination for convenience': 'Termination for Convenience',
    };
    for (final entry in searches.entries) {
      await tester.enterText(searchField, entry.key);
      await tester.pumpAndSettle();
      expect(find.text(entry.value), findsOneWidget);
    }

    await tester.tap(find.text('Termination for Convenience'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('glossary-sheet-title')), findsOneWidget);
    final sheetDefinition = tester.widget<Text>(
      find.byKey(const ValueKey('glossary-sheet-definition')),
    );
    expect(sheetDefinition.data, contains('without anyone being at fault'));
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('glossary-sheet-title')), findsNothing);

    await tester.enterText(searchField, 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('No glossary terms found'), findsOneWidget);

    await tester.enterText(searchField, '');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('glossary-letter-A')));
    await tester.pumpAndSettle();
    expect(find.text('Audit Rights'), findsOneWidget);
    expect(find.text('Award Notice'), findsOneWidget);
    expect(find.text('Force Majeure'), findsNothing);
  });
}
