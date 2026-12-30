import 'package:dogparksnear/screens/lesson_detail_screen.dart';
import 'package:dogparksnear/services/local_storage_service.dart';
import 'package:dogparksnear/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalStorageService.resetInstanceForTesting();
  });

  testWidgets('lesson detail shows scannable cards and records completion', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const LessonDetailScreen(topicId: 'public-procurement-tenders'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Public Procurement & Tenders'), findsOneWidget);
    expect(find.text('What This Clause Means'), findsOneWidget);

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Why It Matters in Public Contracts'),
      200,
      scrollable: scrollable,
    );
    expect(find.text('Why It Matters in Public Contracts'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Common Misunderstandings'),
      200,
      scrollable: scrollable,
    );
    expect(find.text('Common Misunderstandings'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Key Terms to Spot'),
      200,
      scrollable: scrollable,
    );
    expect(find.text('Key Terms to Spot'), findsOneWidget);
    expect(find.text('Mark as Learned'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lesson-mark-learned-button')));
    await tester.pumpAndSettle();

    expect(find.text('Marked as Learned'), findsOneWidget);

    final storage = await LocalStorageService.getInstance();
    expect(
      await storage.isLessonCompleted('public-procurement-tenders'),
      isTrue,
    );
    expect(await storage.getUserProgressFor('public-procurement-tenders'), 1);
    final entries = await storage.getJournalEntries();
    expect(entries.single.lessonId, 'public-procurement-tenders');
  });

  testWidgets('inline lesson term chips open glossary definitions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const LessonDetailScreen(
          topicId: 'termination-dispute-resolution',
        ),
      ),
    );
    await tester.pumpAndSettle();

    final chip = find.byKey(const ValueKey('lesson-term-chip-Force majeure'));
    await tester.scrollUntilVisible(
      chip,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(chip);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('glossary-sheet-title')), findsOneWidget);
    expect(find.text('Force Majeure'), findsOneWidget);
    expect(
      find.textContaining('unexpected event beyond its control'),
      findsOneWidget,
    );
  });
}
