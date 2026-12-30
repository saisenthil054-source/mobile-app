import 'package:dogparksnear/main.dart';
import 'package:dogparksnear/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Clausewise shows splash then 5-tab navigation shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ClausewiseApp());

    expect(find.text(AppBrand.name), findsOneWidget);
    expect(find.text(AppBrand.tagline), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Green Valley Dog Park'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore Map'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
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
