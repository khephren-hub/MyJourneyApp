/// MyJourney design system: colour, typography, spacing, shape and motion
/// tokens, plus the [ThemeData] built from them.
///
/// Fonts are bundled in `assets/fonts` (offline-first, no runtime download):
/// - **Rajdhani**: numbers, levels and OVR (see [AppTypography]).
/// - **Inter**: body text and default UI text.
library;

import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Colours
// ---------------------------------------------------------------------------

/// Brand colour tokens.
abstract final class AppColors {
  /// Main background: Midnight Navy.
  static const Color midnightNavy = Color(0xFF0B1220);

  /// Card and surface colour: Deep Slate.
  static const Color deepSlate = Color(0xFF151F30);

  /// Progress accent (XP bars, levels, progression): Electric Blue.
  static const Color electricBlue = Color(0xFF2878FF);

  /// Primary actions (main CTAs): Performance Orange.
  static const Color performanceOrange = Color(0xFFFF8A32);

  /// Primary text: Ice White.
  static const Color iceWhite = Color(0xFFE8EEF7);

  /// Validation / success: Victory Green.
  static const Color victoryGreen = Color(0xFF32C98A);

  // Derived tokens (not part of the brand palette, kept close to it).

  /// Secondary text (Ice White at ~65 % on Midnight Navy).
  static const Color textMuted = Color(0xFF9AA6B8);

  /// Subtle borders and dividers on top of Deep Slate.
  static const Color outline = Color(0xFF26324A);

  /// Raised surface (dialogs, sheets) one step above [deepSlate].
  static const Color surfaceRaised = Color(0xFF1C2840);

  /// Errors / destructive actions.
  static const Color error = Color(0xFFFF5A6A);
}

// ---------------------------------------------------------------------------
// Spacing: 8 px grid
// ---------------------------------------------------------------------------

/// 8 px spacing grid. Always lay out with these values (or [AppSpacing.grid]).
abstract final class AppSpacing {
  /// Base grid unit.
  static const double unit = 8;

  /// Half step, reserved for tight optical adjustments (icon/label gaps).
  static const double xxs = unit / 2; // 4
  static const double xs = unit; // 8
  static const double sm = unit * 2; // 16
  static const double md = unit * 3; // 24
  static const double lg = unit * 4; // 32
  static const double xl = unit * 5; // 40
  static const double xxl = unit * 6; // 48

  /// Returns `multiplier × 8 px`, e.g. `AppSpacing.grid(3) == 24`.
  static double grid(num multiplier) => unit * multiplier;

  /// Default horizontal padding for screens.
  static const EdgeInsets screen = EdgeInsets.symmetric(horizontal: sm);

  /// Default inner padding for cards.
  static const EdgeInsets card = EdgeInsets.all(sm);

  // Ready-to-use gaps for Rows / Columns.
  static const SizedBox gapXs = SizedBox.square(dimension: xs);
  static const SizedBox gapSm = SizedBox.square(dimension: sm);
  static const SizedBox gapMd = SizedBox.square(dimension: md);
  static const SizedBox gapLg = SizedBox.square(dimension: lg);
}

// ---------------------------------------------------------------------------
// Shape
// ---------------------------------------------------------------------------

/// Corner radius tokens.
abstract final class AppRadius {
  /// Cards: 16 px rounded corners.
  static const double card = 16;
  static const double button = 12;
  static const double chip = 8;

  static const BorderRadius cardBorder = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius buttonBorder = BorderRadius.all(
    Radius.circular(button),
  );
}

// ---------------------------------------------------------------------------
// Typography
// ---------------------------------------------------------------------------

/// Font families and dedicated "stat" text styles.
abstract final class AppTypography {
  /// Body / UI font.
  static const String body = 'Inter';

  /// Numbers, levels and OVR font.
  static const String numeric = 'Rajdhani';

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// Overall rating (OVR) shown large on cards/profiles.
  static const TextStyle ovr = TextStyle(
    fontFamily: numeric,
    fontSize: 56,
    height: 1,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: AppColors.iceWhite,
    fontFeatures: _tabular,
  );

  /// Level badge ("LVL 12").
  static const TextStyle level = TextStyle(
    fontFamily: numeric,
    fontSize: 24,
    height: 1.1,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.5,
    color: AppColors.electricBlue,
    fontFeatures: _tabular,
  );

  /// Large figures (stats, counters, records).
  static const TextStyle statLarge = TextStyle(
    fontFamily: numeric,
    fontSize: 32,
    height: 1.1,
    fontWeight: FontWeight.w600,
    color: AppColors.iceWhite,
    fontFeatures: _tabular,
  );

  /// Inline figures (XP, percentages, small counters).
  static const TextStyle statSmall = TextStyle(
    fontFamily: numeric,
    fontSize: 18,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: AppColors.iceWhite,
    fontFeatures: _tabular,
  );

  /// Base text theme: Inter everywhere, Rajdhani for display sizes
  /// (which are mostly used for big numbers).
  static TextTheme textTheme() {
    const primary = AppColors.iceWhite;
    const muted = AppColors.textMuted;

    TextStyle rajdhani(double size, FontWeight weight) => TextStyle(
      fontFamily: numeric,
      fontSize: size,
      fontWeight: weight,
      height: 1.1,
      color: primary,
      fontFeatures: _tabular,
    );

    TextStyle inter(
      double size,
      FontWeight weight, {
      Color color = primary,
      double height = 1.4,
      double letterSpacing = 0,
    }) => TextStyle(
      fontFamily: body,
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color,
      letterSpacing: letterSpacing,
    );

    return TextTheme(
      displayLarge: rajdhani(57, FontWeight.w700),
      displayMedium: rajdhani(45, FontWeight.w700),
      displaySmall: rajdhani(36, FontWeight.w600),
      headlineLarge: inter(32, FontWeight.w700, height: 1.25),
      headlineMedium: inter(28, FontWeight.w700, height: 1.25),
      headlineSmall: inter(24, FontWeight.w600, height: 1.3),
      titleLarge: inter(20, FontWeight.w600, height: 1.3),
      titleMedium: inter(16, FontWeight.w600, letterSpacing: 0.1),
      titleSmall: inter(14, FontWeight.w600, letterSpacing: 0.1),
      bodyLarge: inter(16, FontWeight.w400, height: 1.5),
      bodyMedium: inter(14, FontWeight.w400, height: 1.5),
      bodySmall: inter(12, FontWeight.w400, color: muted),
      labelLarge: inter(14, FontWeight.w600, letterSpacing: 0.2),
      labelMedium: inter(12, FontWeight.w500, letterSpacing: 0.3),
      labelSmall: inter(11, FontWeight.w500, color: muted, letterSpacing: 0.4),
    );
  }
}

// ---------------------------------------------------------------------------
// Motion & accessibility
// ---------------------------------------------------------------------------

/// Global accessibility settings.
abstract final class AppAccessibility {
  /// Global `reduceAnimations` flag. When `true`, every animation driven by
  /// [AppMotion] collapses to [Duration.zero] and page transitions are
  /// disabled. Toggle it from a settings screen; `MyJourneyApp` rebuilds
  /// the theme automatically.
  static final ValueNotifier<bool> reduceAnimations = ValueNotifier<bool>(
    false,
  );
}

/// Motion tokens exposed as a [ThemeExtension].
///
/// Always read them through [AppMotion.of] so that the OS-level
/// "remove animations" setting is honoured as well as the in-app flag.
@immutable
class AppMotion extends ThemeExtension<AppMotion> {
  const AppMotion({required this.reduceAnimations});

  /// In-app flag (mirrors [AppAccessibility.reduceAnimations]).
  final bool reduceAnimations;

  static const Duration _fast = Duration(milliseconds: 150);
  static const Duration _medium = Duration(milliseconds: 250);
  static const Duration _slow = Duration(milliseconds: 400);

  /// Resolves motion for [context], combining the app flag with the platform
  /// accessibility setting (`MediaQuery.disableAnimations`).
  static AppMotion of(BuildContext context) {
    final fromTheme =
        Theme.of(context).extension<AppMotion>()?.reduceAnimations ?? false;
    final fromPlatform = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AppMotion(reduceAnimations: fromTheme || fromPlatform);
  }

  Duration get fast => reduceAnimations ? Duration.zero : _fast;
  Duration get medium => reduceAnimations ? Duration.zero : _medium;
  Duration get slow => reduceAnimations ? Duration.zero : _slow;

  /// Default easing curve (linear when animations are reduced).
  Curve get curve => reduceAnimations ? Curves.linear : Curves.easeOutCubic;

  /// Returns [duration], or [Duration.zero] when animations are reduced.
  Duration resolve(Duration duration) =>
      reduceAnimations ? Duration.zero : duration;

  @override
  AppMotion copyWith({bool? reduceAnimations}) =>
      AppMotion(reduceAnimations: reduceAnimations ?? this.reduceAnimations);

  @override
  AppMotion lerp(covariant AppMotion? other, double t) =>
      t < 0.5 ? this : (other ?? this);
}

/// Page transition with no animation, used when animations are reduced.
class _NoAnimationPageTransitionsBuilder extends PageTransitionsBuilder {
  const _NoAnimationPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

// ---------------------------------------------------------------------------
// Theme
// ---------------------------------------------------------------------------

/// Builds the MyJourney [ThemeData] (dark only).
abstract final class AppTheme {
  static ThemeData dark({bool reduceAnimations = false}) {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      // Primary actions.
      primary: AppColors.performanceOrange,
      onPrimary: AppColors.midnightNavy,
      // Progression accent.
      secondary: AppColors.electricBlue,
      onSecondary: AppColors.iceWhite,
      // Validation.
      tertiary: AppColors.victoryGreen,
      onTertiary: AppColors.midnightNavy,
      error: AppColors.error,
      onError: AppColors.midnightNavy,
      surface: AppColors.midnightNavy,
      onSurface: AppColors.iceWhite,
      onSurfaceVariant: AppColors.textMuted,
      surfaceContainerLowest: AppColors.midnightNavy,
      surfaceContainerLow: AppColors.deepSlate,
      surfaceContainer: AppColors.deepSlate,
      surfaceContainerHigh: AppColors.surfaceRaised,
      surfaceContainerHighest: AppColors.surfaceRaised,
      outline: AppColors.outline,
      outlineVariant: AppColors.outline,
    );

    final textTheme = AppTypography.textTheme();
    final transitions = reduceAnimations
        ? const _NoAnimationPageTransitionsBuilder()
        : const FadeForwardsPageTransitionsBuilder();

    final buttonShape = WidgetStatePropertyAll<OutlinedBorder>(
      const RoundedRectangleBorder(borderRadius: AppRadius.buttonBorder),
    );
    const buttonPadding = WidgetStatePropertyAll<EdgeInsetsGeometry>(
      EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
    );
    final buttonText = WidgetStatePropertyAll<TextStyle?>(textTheme.labelLarge);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.midnightNavy,
      canvasColor: AppColors.midnightNavy,
      fontFamily: AppTypography.body,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      visualDensity: VisualDensity.standard,
      splashFactory: reduceAnimations
          ? NoSplash.splashFactory
          : InkSparkle.splashFactory,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values) platform: transitions,
        },
      ),
      extensions: [AppMotion(reduceAnimations: reduceAnimations)],
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.midnightNavy,
        foregroundColor: AppColors.iceWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.deepSlate,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.cardBorder),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: const WidgetStatePropertyAll(
            AppColors.performanceOrange,
          ),
          foregroundColor: const WidgetStatePropertyAll(AppColors.midnightNavy),
          shape: buttonShape,
          padding: buttonPadding,
          textStyle: buttonText,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: const WidgetStatePropertyAll(
            AppColors.performanceOrange,
          ),
          foregroundColor: const WidgetStatePropertyAll(AppColors.midnightNavy),
          elevation: const WidgetStatePropertyAll(0),
          shape: buttonShape,
          padding: buttonPadding,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: const WidgetStatePropertyAll(AppColors.iceWhite),
          side: const WidgetStatePropertyAll(
            BorderSide(color: AppColors.outline),
          ),
          shape: buttonShape,
          padding: buttonPadding,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: const WidgetStatePropertyAll(
            AppColors.performanceOrange,
          ),
          textStyle: buttonText,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.performanceOrange,
        foregroundColor: AppColors.midnightNavy,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.electricBlue,
        linearTrackColor: AppColors.outline,
        circularTrackColor: AppColors.outline,
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.electricBlue,
        thumbColor: AppColors.electricBlue,
        inactiveTrackColor: AppColors.outline,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.victoryGreen
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(AppColors.midnightNavy),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.iceWhite
              : AppColors.textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.victoryGreen
              : AppColors.outline,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.deepSlate,
        side: const BorderSide(color: AppColors.outline),
        labelStyle: textTheme.labelMedium,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.chip)),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.deepSlate,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.buttonBorder,
          borderSide: BorderSide(color: AppColors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonBorder,
          borderSide: BorderSide(color: AppColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonBorder,
          borderSide: BorderSide(color: AppColors.electricBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonBorder,
          borderSide: BorderSide(color: AppColors.error),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.cardBorder),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.card),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.deepSlate,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.electricBlue.withValues(alpha: 0.2),
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceRaised,
        contentTextStyle: textTheme.bodyMedium,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.buttonBorder,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.outline,
        thickness: 1,
        space: AppSpacing.sm,
      ),
      iconTheme: const IconThemeData(color: AppColors.iceWhite, size: 24),
    );
  }
}
