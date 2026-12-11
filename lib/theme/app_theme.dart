import 'package:material_ui/material_ui.dart';

/// Design-Grundlage der App.
///
/// Schrift: Plus Jakarta Sans in fünf Schnitten.
///   ExtraBold (800)  große Zahlen und Bildschirmtitel
///   Bold (700)       Kartentitel, Fragetext, Buttons
///   SemiBold (600)   Beschriftungen, Chips, Navigation
///   Medium (500)     Antwortmöglichkeiten
///   Regular (400)    Fließtext und Erklärungen
class AppColors {
  static const primary = Color(0xFF5B57F0);
  static const primaryDark = Color(0xFF9C99FF);

  static const success = Color(0xFF16A34A);
  static const successDark = Color(0xFF4ADE80);
  static const error = Color(0xFFDC2626);
  static const errorDark = Color(0xFFF87171);
  static const flame = Color(0xFFF97316);
  static const learning = Color(0xFFF59E0B);

  /// Jedes Fach hat eine eigene Farbe zur Orientierung.
  static const _subjects = <String, (Color, Color)>{
    'ap1': (Color(0xFF2563EB), Color(0xFF60A5FA)),
    'planung': (Color(0xFF7C3AED), Color(0xFFA78BFA)),
    'algorithmen': (Color(0xFF0D9488), Color(0xFF2DD4BF)),
    'wiso': (Color(0xFFDB2777), Color(0xFFF472B6)),
  };

  static Color subject(BuildContext context, String id) {
    final pair = _subjects[id] ?? (primary, primaryDark);
    return Theme.of(context).brightness == Brightness.dark ? pair.$2 : pair.$1;
  }

  static Color successOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? successDark : success;

  static Color errorOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? errorDark : error;
}

/// Einheitliche Abstände und Radien.
class AppSpace {
  /// Abstand einer Meldung, die über einem Button am unteren Rand schwebt.
  static const snackAboveButton = EdgeInsets.fromLTRB(16, 0, 16, 84);

  static const double page = 20;
  static const double radius = 14;
  static const double radiusSmall = 10;
}

class AppMotion {
  static const press = Duration(milliseconds: 110);
  static const quick = Duration(milliseconds: 200);
  static const medium = Duration(milliseconds: 350);
  static const slow = Duration(milliseconds: 700);
}

const _font = 'PlusJakartaSans';

TextTheme _textTheme(Color onSurface, Color muted) => TextTheme(
  displaySmall: TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -0.8,
    color: onSurface,
  ),
  headlineMedium: TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.5,
    color: onSurface,
  ),
  headlineSmall: TextStyle(
    fontSize: 21,
    fontWeight: FontWeight.w700,
    height: 1.35,
    letterSpacing: -0.2,
    color: onSurface,
  ),
  titleLarge: TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.2,
    color: onSurface,
  ),
  titleMedium: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: onSurface,
  ),
  titleSmall: TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: onSurface,
  ),
  bodyLarge: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: onSurface,
  ),
  bodyMedium: TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: onSurface,
  ),
  bodySmall: TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: muted,
  ),
  labelLarge: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: onSurface,
  ),
  labelMedium: TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: onSurface,
  ),
  labelSmall: TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.3,
    color: muted,
  ),
);

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final background = dark ? const Color(0xFF0F0F11) : const Color(0xFFF4F3EF);
  final surface = dark ? const Color(0xFF1A1A1D) : Colors.white;
  final onSurface = dark ? const Color(0xFFF1F1EF) : const Color(0xFF17171A);
  final muted = dark ? const Color(0xFF9B9BA1) : const Color(0xFF6A6A70);
  final outline = dark ? const Color(0xFF2B2B30) : const Color(0xFFE3E1DA);
  final primary = dark ? AppColors.primaryDark : AppColors.primary;

  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: brightness,
      ).copyWith(
        primary: primary,
        onPrimary: dark ? const Color(0xFF14123A) : Colors.white,
        surface: surface,
        onSurface: onSurface,
        onSurfaceVariant: muted,
        outlineVariant: outline,
        error: dark ? AppColors.errorDark : AppColors.error,
      );

  final text = _textTheme(onSurface, muted);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: _font,
    textTheme: text,
    scaffoldBackgroundColor: background,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge!.copyWith(fontFamily: _font),
      iconTheme: IconThemeData(color: onSurface),
    ),
    // Schwebende, rundliche Meldung. Hell: dunkle Fläche auf hellem Grund.
    // Dunkel: leicht angehobene Fläche mit feinem Rand.
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? const Color(0xFF26262B) : const Color(0xFF1D1D21),
      elevation: dark ? 0 : 3,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: dark
            ? const BorderSide(color: Color(0xFF3A3A41))
            : BorderSide.none,
      ),
      contentTextStyle: text.bodyMedium!.copyWith(
        fontFamily: _font,
        color: const Color(0xFFF4F4F2),
        fontWeight: FontWeight.w600,
        height: 1.3,
      ),
      // Die Aktion bleibt neben dem Text statt in eine zweite Zeile zu rutschen.
      actionOverflowThreshold: 1,
      actionTextColor: AppColors.primaryDark,
      closeIconColor: const Color(0xFFB9B9BF),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: primary.withValues(alpha: 0.14),
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return text.labelSmall!.copyWith(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          color: selected ? primary : muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 24,
          color: states.contains(WidgetState.selected) ? primary : muted,
        ),
      ),
    ),
    dividerTheme: DividerThemeData(color: outline, thickness: 1, space: 1),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? primary : outline,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titleTextStyle: text.titleLarge!.copyWith(fontFamily: _font),
      contentTextStyle: text.bodyMedium!.copyWith(fontFamily: _font),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        textStyle: text.labelLarge!.copyWith(fontSize: 15),
      ),
    ),
  );
}
