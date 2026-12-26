import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The red of the restaurant's website and the yellow and black of its logo.
abstract final class Palette {
  static const page = Color(0xFFFFF8EC);
  static const panel = Color(0xFFFFFFFF);
  static const card = Color(0xFFFFFFFF);
  static const line = Color(0xFFEBDDC4);
  static const ink = Color(0xFF241512);
  static const muted = Color(0xFF6B5A50);
  static const red = Color(0xFFC4161C);
  static const redText = Color(0xFFB01217);
  static const yellow = Color(0xFFFDB924);
}

const displayFont = 'Alfa Slab One';

ThemeData buildTheme() {
  const scheme = ColorScheme.light(
    primary: Palette.red,
    onPrimary: Colors.white,
    secondary: Palette.yellow,
    onSecondary: Palette.ink,
    error: Palette.redText,
    onError: Colors.white,
    surface: Palette.page,
    onSurface: Palette.ink,
    onSurfaceVariant: Palette.muted,
    outline: Color(0xFF9A8673),
    outlineVariant: Palette.line,
  );
  final base = ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: Palette.page,
    fontFamily: 'Inter',
  );
  TextStyle display(double size) => TextStyle(
    fontFamily: displayFont,
    fontSize: size,
    height: 1.15,
    fontWeight: FontWeight.w400,
    color: Palette.ink,
  );
  const button = TextStyle(fontFamily: 'Inter', fontSize: 16, fontWeight: FontWeight.w600);
  const field = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
    borderSide: BorderSide(color: Color(0xFF9A8673)),
  );
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displaySmall: display(34),
      headlineMedium: display(25),
      headlineSmall: display(20),
      titleMedium: base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, fontSize: 17),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.5, letterSpacing: 0),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.45, fontSize: 15, letterSpacing: 0),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Palette.page,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      shape: Border(bottom: BorderSide(color: Palette.line)),
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    navigationBarTheme: NavigationBarThemeData(
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? Colors.white : Palette.muted,
        ),
      ),
      backgroundColor: Palette.panel,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Palette.red,
      height: 68,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        shape: const StadiumBorder(),
        textStyle: button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: const StadiumBorder(),
        side: const BorderSide(color: Color(0xFF9A8673)),
        foregroundColor: Palette.ink,
        textStyle: button,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: Palette.ink,
        textStyle: button.copyWith(fontSize: 15),
      ),
    ),
    inputDecorationTheme: const InputDecorationThemeData(
      filled: true,
      fillColor: Palette.card,
      border: field,
      enabledBorder: field,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Palette.panel,
      surfaceTintColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: 640),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Palette.ink,
      contentTextStyle: TextStyle(fontFamily: 'Inter', color: Colors.white, fontSize: 15),
      width: 380,
    ),
    dividerTheme: const DividerThemeData(color: Palette.line, space: 1, thickness: 1),
  );
}
