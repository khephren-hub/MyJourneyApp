import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myjourney/core/theme/app_theme.dart';
import 'package:myjourney/main.dart';

void main() {
  group('AppTheme tokens', () {
    final theme = AppTheme.dark();

    test('brand colours', () {
      expect(theme.scaffoldBackgroundColor, const Color(0xFF0B1220));
      expect(theme.cardTheme.color, const Color(0xFF151F30));
      expect(theme.colorScheme.primary, const Color(0xFFFF8A32));
      expect(theme.colorScheme.secondary, const Color(0xFF2878FF));
      expect(theme.colorScheme.tertiary, const Color(0xFF32C98A));
      expect(theme.colorScheme.onSurface, const Color(0xFFE8EEF7));
    });

    test('cards have 16 px rounded corners', () {
      final shape = theme.cardTheme.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(16));
    });

    test('fonts: Inter for body, Rajdhani for numbers', () {
      expect(theme.textTheme.bodyMedium!.fontFamily, 'Inter');
      expect(AppTypography.ovr.fontFamily, 'Rajdhani');
      expect(AppTypography.level.fontFamily, 'Rajdhani');
    });

    test('8 px spacing grid', () {
      expect(AppSpacing.unit, 8);
      expect(AppSpacing.grid(3), 24);
      for (final v in [
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xxl,
      ]) {
        expect(v % 8, 0);
      }
    });
  });

  group('reduceAnimations', () {
    tearDown(() => AppAccessibility.reduceAnimations.value = false);

    test('collapses motion durations to zero', () {
      const motion = AppMotion(reduceAnimations: true);
      expect(motion.fast, Duration.zero);
      expect(motion.slow, Duration.zero);
      expect(
        const AppMotion(reduceAnimations: false).medium,
        const Duration(milliseconds: 250),
      );
    });

    testWidgets('global flag rebuilds the theme', (tester) async {
      await tester.pumpWidget(const MyJourneyApp());
      BuildContext ctx() => tester.element(find.byType(Scaffold));
      expect(AppMotion.of(ctx()).reduceAnimations, isFalse);

      AppAccessibility.reduceAnimations.value = true;
      await tester.pumpAndSettle();
      expect(AppMotion.of(ctx()).reduceAnimations, isTrue);
    });
  });
}
