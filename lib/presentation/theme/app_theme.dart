import 'package:material_ui/material_ui.dart';

abstract final class Palette {
  static const paper = Color(0xFFF5F5F3);
  static const ink = Color(0xFF1A1A18);
  static const grey = Color(0xFF62625C);
  static const onInkSecondary = Color(0xFFC8C8C4);
  static const gold = Color(0xFFEF9F27);
  static const goldHover = Color(0xFFF0A82A);
  static const goldText = Color(0xFF7A4B0C);
  static const goldDark = Color(0xFFBA7517);
  static const divider = Color(0xFFDEDED8);
  static const field = Color(0xFF8A8A84);
  static const white = Color(0xFFFFFFFF);
}

abstract final class Spacing {
  static const small = 4.0;
  static const gap = 8.0;
  static const field = 12.0;
  static const gutter = 20.0;
  static const section = 32.0;
  static const touch = 48.0;
}

abstract final class AppTheme {
  static const square = RoundedRectangleBorder();
  static const heading = TextStyle(fontSize: 34, fontWeight: FontWeight.w500);
  static const section = TextStyle(fontSize: 24, fontWeight: FontWeight.w500);
  static const label = TextStyle(fontSize: 17, fontWeight: FontWeight.w500);
  static const action = TextStyle(
    fontSize: 12,
    letterSpacing: 0.96,
    fontWeight: FontWeight.w500,
  );
  static const body = TextStyle(
    fontSize: 17,
    height: 1.65,
    fontWeight: FontWeight.w300,
  );
  static const border = OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: Palette.field),
  );
  static const focus = OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: Palette.goldDark, width: 2),
  );
  static final focusSide = WidgetStateProperty.resolveWith<BorderSide?>(
    (states) => states.contains(WidgetState.focused)
        ? const BorderSide(color: Palette.goldDark, width: 2)
        : null,
  );
  static const minimum = Size(Spacing.touch, Spacing.touch);
  static const dropdownColor = Palette.white;
  static const dropdownFocusColor = Palette.divider;
  static const dropdownRadius = BorderRadius.zero;
  static const dropdownElevation = 0;
  static final dropdownText = label.copyWith(
    fontFamily: 'Jost',
    color: Palette.ink,
  );

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    fontFamily: 'Jost',
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    colorScheme: const ColorScheme.light(
      primary: Palette.gold,
      onPrimary: Palette.ink,
      surface: Palette.paper,
      onSurface: Palette.ink,
      onSurfaceVariant: Palette.grey,
      error: Palette.goldText,
      outline: Palette.field,
      outlineVariant: Palette.divider,
      surfaceTint: Colors.transparent,
      shadow: Colors.transparent,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Palette.gold,
      linearTrackColor: Palette.divider,
    ),
    scaffoldBackgroundColor: Palette.paper,
    textTheme: const TextTheme(bodyMedium: body, bodyLarge: body),
    splashFactory: NoSplash.splashFactory,
    dividerColor: Palette.divider,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Palette.ink,
      selectionHandleColor: Palette.goldDark,
      selectionColor: Color(0x66EF9F27),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: border,
      enabledBorder: border,
      errorBorder: border,
      focusedBorder: focus,
      focusedErrorBorder: focus,
      labelStyle: label,
      floatingLabelStyle: TextStyle(
        color: Palette.ink,
        fontWeight: FontWeight.w500,
      ),
      contentPadding: EdgeInsets.all(Spacing.field),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style:
          FilledButton.styleFrom(
            backgroundColor: Palette.gold,
            foregroundColor: Palette.ink,
            disabledForegroundColor: Palette.grey,
            disabledBackgroundColor: Palette.divider,
            elevation: 0,
            shape: square,
            minimumSize: minimum,
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.gutter,
              vertical: 14,
            ),
            textStyle: action,
          ).copyWith(
            side: focusSide,
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) return Palette.divider;
              if (states.contains(WidgetState.hovered))
                return Palette.goldHover;
              return Palette.gold;
            }),
          ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Palette.ink,
        textStyle: action,
        minimumSize: minimum,
        shape: square,
      ).copyWith(side: focusSide),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: Palette.ink,
        minimumSize: minimum,
        shape: square,
      ).copyWith(side: focusSide),
    ),
    iconTheme: const IconThemeData(color: Palette.ink),
    cardTheme: const CardThemeData(
      color: Palette.paper,
      shape: square,
      elevation: 0,
      margin: EdgeInsets.zero,
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Palette.goldText
            : Palette.field,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: square,
      side: const BorderSide(color: Palette.field),
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Palette.gold
            : Colors.transparent,
      ),
      checkColor: const WidgetStatePropertyAll(Palette.ink),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Palette.white,
      elevation: 0,
      shape: square,
      titleTextStyle: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w500,
        color: Palette.ink,
        fontFamily: 'Jost',
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Palette.ink,
      contentTextStyle: TextStyle(color: Palette.paper, fontFamily: 'Jost'),
      elevation: 0,
      shape: square,
    ),
  );
}
