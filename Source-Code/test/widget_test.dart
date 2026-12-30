import 'package:dogparksnear/main.dart';
import 'package:dogparksnear/services/local_storage_service.dart';
import 'package:dogparksnear/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder _navLabel(String label) {
  return find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );
}

Future<void> _openShell(WidgetTester tester) async {
  await tester.pumpWidget(const ClausewiseApp());
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('onboarding-skip-button')));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalStorageService.resetInstanceForTesting();
  });

  testWidgets('Clausewise shows splash, 3-screen onboarding, then app shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ClausewiseApp());

    expect(find.text(AppBrand.name), findsOneWidget);
    expect(find.text(AppBrand.tagline), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('onboarding-page-0')), findsOneWidget);
    expect(find.text('Read before you sign'), findsOneWidget);
    expect(
      find.textContaining('general educational information'),
      findsOneWidget,
    );
    expect(
      find.textContaining('rather than formal legal advice'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('onboarding-next-button')));
    await tester.pumpAndSettle();
    expect(find.text('Guidance for your situation'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onboarding-back-button')));
    await tester.pumpAndSettle();
    expect(find.text('Read before you sign'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onboarding-next-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('onboarding-next-button')));
    await tester.pumpAndSettle();
    expect(find.text('See your progress grow'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onboarding-finish-button')));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(_navLabel('Learn'), findsOneWidget);
    expect(_navLabel('Practice'), findsOneWidget);
    expect(_navLabel('Guidance'), findsOneWidget);
    expect(_navLabel('Journal'), findsOneWidget);
    expect(find.text('Explore topics'), findsOneWidget);
    expect(find.text('Public Procurement & Tenders'), findsOneWidget);
    expect(find.text('Intermediate'), findsWidgets);
    expect(find.text('12 min read'), findsOneWidget);
  });

  testWidgets('tab state is preserved while switching between tabs', (
    WidgetTester tester,
  ) async {
    await _openShell(tester);

    final searchField = find.byKey(const ValueKey('learn-search-field'));
    await tester.enterText(searchField, 'privacy');
    await tester.pumpAndSettle();
    expect(find.text('Data & Privacy Clauses'), findsOneWidget);
    expect(find.text('Public Procurement & Tenders'), findsNothing);

    await tester.tap(_navLabel('Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Contract reading exercises'), findsOneWidget);
    final correctOption = find.byKey(const ValueKey('practice-option-0-1'));
    await tester.ensureVisible(correctOption);
    await tester.tap(correctOption);
    await tester.pumpAndSettle();
    expect(find.text('Good reading'), findsOneWidget);

    await tester.tap(_navLabel('Guidance'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const ValueKey('guidance-list')),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    final thirdCheck = find.byKey(const ValueKey('guidance-check-0-2'));
    await tester.tap(thirdCheck);
    await tester.pumpAndSettle();
    expect(find.text('3 of 4 done'), findsOneWidget);

    await tester.tap(_navLabel('Journal'));
    await tester.pumpAndSettle();
    final reflectionField = find.byKey(
      const ValueKey('journal-reflection-field'),
    );
    await tester.ensureVisible(reflectionField);
    await tester.enterText(reflectionField, 'Notice deadlines matter.');
    final saveButton = find.byKey(const ValueKey('journal-save-button'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const ValueKey('journal-list')),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    expect(find.text('Notice deadlines matter.'), findsOneWidget);

    await tester.tap(_navLabel('Learn'));
    await tester.pumpAndSettle();
    expect(searchField, findsOneWidget);
    expect(tester.widget<TextField>(searchField).controller?.text, 'privacy');
    expect(find.text('Data & Privacy Clauses'), findsOneWidget);
  });

  testWidgets('Learn topic opens lesson detail and saves completion', (
    WidgetTester tester,
  ) async {
    await _openShell(tester);

    await tester.drag(find.byType(ListView).first, const Offset(0, -240));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Public Procurement & Tenders'));
    await tester.pumpAndSettle();

    expect(find.text('Lesson details'), findsOneWidget);
    expect(find.text('What This Clause Means'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lesson-mark-learned-button')));
    await tester.pumpAndSettle();
    expect(find.text('Marked as Learned'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Explore topics'), findsOneWidget);

    final storage = await LocalStorageService.getInstance();
    expect(
      await storage.isLessonCompleted('public-procurement-tenders'),
      isTrue,
    );
  });

  testWidgets('Learn tab opens the searchable public contract glossary', (
    WidgetTester tester,
  ) async {
    await _openShell(tester);

    final glossaryButton = find.byKey(const ValueKey('learn-glossary-button'));
    await tester.ensureVisible(glossaryButton);
    await tester.tap(glossaryButton);
    await tester.pumpAndSettle();

    expect(find.text('Public Contract Glossary'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('glossary-search-field')),
      'force majeure',
    );
    await tester.pumpAndSettle();
    expect(find.text('Force Majeure'), findsOneWidget);
  });

  test('light and dark themes use the Clausewise brand palette', () {
    final light = AppTheme.lightTheme;
    final dark = AppTheme.darkTheme;

    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);

    expect(light.colorScheme.primary, AppColors.deepNavy);
    expect(light.colorScheme.secondary, AppColors.mutedTeal);
    expect(light.colorScheme.surface, AppColors.warmOffWhite);
    expect(light.scaffoldBackgroundColor, AppColors.warmOffWhite);

    expect(dark.colorScheme.primary, AppColors.nightNavy);
    expect(dark.colorScheme.secondary, AppColors.nightTeal);
    expect(dark.colorScheme.surface, AppColors.nightSurface);
    expect(dark.scaffoldBackgroundColor, AppColors.nightSurface);

    expect(dark.textTheme.bodyMedium?.fontSize, greaterThanOrEqualTo(14));
    expect(light.textTheme.bodyMedium?.fontSize, greaterThanOrEqualTo(14));
    expect(AppTheme.themeFor(Brightness.dark).brightness, Brightness.dark);
  });
}
