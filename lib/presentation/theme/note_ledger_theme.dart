import 'package:flutter/material.dart';

/// Currency-paper palette for the ledger screens.
class NoteColors {
  const NoteColors._();

  static const paper = Color(0xFFE6EBD9);
  static const paperHi = Color(0xFFF0F4E6);
  static const paperLo = Color(0xFFD7DFC6);
  static const ink = Color(0xFF12160F);
  static const ink2 = Color(0xFF3D4735);
  static const ink3 = Color(0xFF5A644F);
  static const note = Color(0xFF0F5136);
  static const noteHi = Color(0xFF166B47);
  static const onNote = Color(0xFFF3F7EC);
  static const over = Color(0xFF9C2A18);
  static const overTint = Color(0xFFEFD8D1);
  static const hair = Color(0x2912160F);
  static const hairStrong = Color(0x6B12160F);

  static const chart = <Color>[
    note,
    noteHi,
    ink2,
    ink3,
    ink,
    over,
    Color(0xFF6E8F62),
    Color(0xFF2A3227),
  ];
}

/// Serif for titles, monospace tabular figures for money.
class NoteType {
  const NoteType._();

  static const serif = TextStyle(
    fontFamily: 'serif',
    color: NoteColors.ink,
    fontWeight: FontWeight.w700,
  );

  static const money = TextStyle(
    fontFamily: 'monospace',
    fontFeatures: [FontFeature.tabularFigures()],
    color: NoteColors.ink,
    fontWeight: FontWeight.w800,
  );

  static const micro = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.4,
    color: NoteColors.ink2,
  );
}

class NoteLedgerTheme {
  const NoteLedgerTheme._();

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: NoteColors.note,
      onPrimary: NoteColors.onNote,
      secondary: NoteColors.ink,
      onSecondary: NoteColors.paperHi,
      error: NoteColors.over,
      onError: NoteColors.paperHi,
      surface: NoteColors.paper,
      onSurface: NoteColors.ink,
      primaryContainer: NoteColors.noteHi,
      onPrimaryContainer: NoteColors.onNote,
      secondaryContainer: NoteColors.paperLo,
      onSecondaryContainer: NoteColors.ink,
      errorContainer: NoteColors.overTint,
      onErrorContainer: NoteColors.over,
      surfaceContainerHighest: NoteColors.paperLo,
      surfaceContainerHigh: NoteColors.paperHi,
      surfaceContainer: NoteColors.paperHi,
      outline: NoteColors.hairStrong,
      outlineVariant: NoteColors.hair,
      inversePrimary: NoteColors.paperLo,
      inverseSurface: NoteColors.ink,
      onInverseSurface: NoteColors.paperHi,
    );

    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(4)),
      borderSide: BorderSide(color: NoteColors.hairStrong),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: NoteColors.paper,
      canvasColor: NoteColors.paper,
      dividerColor: NoteColors.hair,
      splashColor: Color(0x140F5136),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontFamily: 'serif',
          fontSize: 34,
          height: 1.05,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          color: NoteColors.ink,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'serif',
          fontSize: 22,
          height: 1.2,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          color: NoteColors.ink,
        ),
        titleLarge: TextStyle(
          fontFamily: 'serif',
          fontSize: 18,
          height: 1.2,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: NoteColors.ink,
        ),
        titleMedium: TextStyle(
          fontFamily: 'serif',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: NoteColors.ink,
        ),
        bodyLarge: TextStyle(fontSize: 15, height: 1.5, color: NoteColors.ink),
        bodyMedium: TextStyle(fontSize: 15, height: 1.5, color: NoteColors.ink),
        bodySmall: TextStyle(fontSize: 12, height: 1.45, color: NoteColors.ink2),
        labelLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: NoteColors.ink,
        ),
        labelSmall: NoteType.micro,
      ),
      appBarTheme: const AppBarThemeData(
        backgroundColor: NoteColors.paper,
        foregroundColor: NoteColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: 'serif',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: NoteColors.ink,
        ),
        shape: Border(bottom: BorderSide(color: NoteColors.hairStrong)),
      ),
      cardTheme: const CardThemeData(
        color: NoteColors.paperHi,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          side: BorderSide(color: NoteColors.hairStrong),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: NoteColors.paperHi,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          side: BorderSide(color: NoteColors.hairStrong),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: NoteColors.ink,
        contentTextStyle: TextStyle(color: NoteColors.paperHi),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: NoteColors.hair,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: NoteColors.note,
        linearTrackColor: Color(0x1A12160F),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: NoteColors.note,
        foregroundColor: NoteColors.onNote,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: NoteColors.note,
          foregroundColor: NoteColors.onNote,
          disabledBackgroundColor: NoteColors.paperLo,
          disabledForegroundColor: NoteColors.ink3,
          elevation: 0,
          minimumSize: const Size.fromHeight(48),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: NoteColors.ink,
          foregroundColor: NoteColors.paperHi,
          elevation: 0,
          minimumSize: const Size.fromHeight(46),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: NoteColors.ink,
          side: const BorderSide(color: NoteColors.hairStrong),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: NoteColors.note),
      ),
      inputDecorationTheme: const InputDecorationThemeData(
        filled: true,
        fillColor: NoteColors.paper,
        labelStyle: TextStyle(
          color: NoteColors.ink,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        hintStyle: TextStyle(color: NoteColors.ink3, fontWeight: FontWeight.w500),
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(color: NoteColors.note, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(color: NoteColors.over),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(color: NoteColors.over, width: 1.6),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: NoteColors.note,
        textColor: NoteColors.ink,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: NoteColors.paperLo,
        selectedColor: NoteColors.note,
        labelStyle: const TextStyle(color: NoteColors.ink, fontSize: 12),
        secondaryLabelStyle: const TextStyle(color: NoteColors.onNote, fontSize: 12),
        side: const BorderSide(color: NoteColors.hairStrong),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return NoteColors.note;
          }
          return null;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return NoteColors.onNote;
          }
          return NoteColors.ink3;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return NoteColors.note;
          }
          return NoteColors.paperLo;
        }),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: NoteColors.paper,
        selectedItemColor: NoteColors.ink,
        unselectedItemColor: NoteColors.ink3,
        elevation: 0,
      ),
    );
  }
}
