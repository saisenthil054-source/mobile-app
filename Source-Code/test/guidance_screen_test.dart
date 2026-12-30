import 'package:dogparksnear/screens/guidance_screen.dart';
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

  testWidgets('guidance offers public contract situations with reading steps', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const GuidanceScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Choose your contract situation'), findsOneWidget);
    expect(find.text('Reviewing a vendor contract'), findsOneWidget);
    expect(find.text('Reading checklist'), findsOneWidget);
    expect(find.text('2 of 4 done'), findsOneWidget);
    expect(find.text('Step-by-step reading guidance'), findsOneWidget);
    expect(
      find.textContaining('Read the scope and deliverables first'),
      findsOneWidget,
    );

    await tester.tap(find.text('Public notice'));
    await tester.pumpAndSettle();
    expect(find.text('Understanding a public service notice'), findsOneWidget);
    expect(
      find.textContaining('Note the sender, notice type, and date received'),
      findsOneWidget,
    );
    expect(find.text('0 of 4 done'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('guidance-check-1-0')));
    await tester.pumpAndSettle();
    expect(find.text('1 of 4 done'), findsOneWidget);
    final storage = await LocalStorageService.getInstance();
    expect(await storage.getChecklistState('public-service-notice'), {'0'});

    await tester.tap(find.text('Unclear obligations'));
    await tester.pumpAndSettle();
    expect(find.text('Spotting unclear obligations'), findsOneWidget);
    expect(
      find.textContaining('Highlight vague words like reasonable'),
      findsOneWidget,
    );

    final disputesChip = find.text('Termination & disputes');
    await tester.ensureVisible(disputesChip);
    await tester.tap(disputesChip);
    await tester.pumpAndSettle();
    expect(find.text('Reviewing termination & dispute terms'), findsOneWidget);
    expect(
      find.textContaining('Find termination rights, notice periods'),
      findsOneWidget,
    );
  });
}
