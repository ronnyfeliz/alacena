import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const avocado = Color(0xFF2E7D4F);
  static const terracotta = Color(0xFFC8553D);
  static const mango = Color(0xFFF2B134);
  static const cream = Color(0xFFFFF6E5);
  static const coffee = Color(0xFF3B2A20);
  static const _darkFocusedGreen = Color(0xFF6FCF97);

  // Official Innovatech brand identity tokens (Cyan/Blue/Deep Dark)
  static const innovatechCyan = Color(0xFF00D4FF);
  static const innovatechBlue = Color(0xFF0099FF);
  static const innovatechDark = Color(0xFF07111A);
  static const innovatechDarkSurface = Color(0xFF0E1D2B);
  static const innovatechBorder = Color(0xFF1A3A52);

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: avocado,
      onPrimary: Colors.white,
      secondary: terracotta,
      onSecondary: Colors.black,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: cream,
      onSurface: coffee,
      surfaceContainerHighest: Color(0xFFEFE4D1),
      onSurfaceVariant: Color(0xFF59483C),
      outline: Color(0xFF79695C),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: cream,
      fontFamily: 'Nunito',
      fontFamilyFallback: const ['Noto Sans'],
      appBarTheme: const AppBarTheme(
        backgroundColor: cream,
        foregroundColor: coffee,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: _inputDecorationTheme(
        fillColor: const Color(0xFFFFFBF4),
        neutral: coffee.withValues(alpha: 0.4),
        focused: avocado,
        error: scheme.error,
        disabled: coffee.withValues(alpha: 0.18),
      ),
      dropdownMenuTheme: _dropdownMenuTheme(
        foreground: coffee,
        background: Colors.white,
        focused: avocado,
        error: scheme.error,
      ),
      searchBarTheme: _searchBarTheme(
        Colors.white,
        coffee.withValues(alpha: 0.4),
      ),
      datePickerTheme: const DatePickerThemeData(
        backgroundColor: cream,
        headerBackgroundColor: avocado,
        headerForegroundColor: Colors.white,
        todayForegroundColor: WidgetStatePropertyAll(avocado),
      ),
      timePickerTheme: const TimePickerThemeData(
        backgroundColor: cream,
        dialHandColor: avocado,
        dialBackgroundColor: Color(0xFFEFE4D1),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: avocado,
        selectionColor: Color(0x552E7D4F),
        selectionHandleColor: avocado,
      ),
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF78C895),
      onPrimary: Color(0xFF082814),
      secondary: Color(0xFFFF9A7F),
      onSecondary: Color(0xFF3B1007),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      surface: Color(0xFF211812),
      onSurface: Color(0xFFF7E9D5),
      surfaceContainerHighest: Color(0xFF44372C),
      onSurfaceVariant: Color(0xFFE1D0BC),
      outline: Color(0xFFB5A391),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF1A120D),
      fontFamily: 'Nunito',
      fontFamilyFallback: const ['Noto Sans'],
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1A120D),
        foregroundColor: Color(0xFFF7E9D5),
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF30231B),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: _inputDecorationTheme(
        fillColor: const Color(0xFF30231B),
        neutral: const Color(0xFFFFF6E5).withValues(alpha: 0.4),
        focused: _darkFocusedGreen,
        error: scheme.error,
        disabled: const Color(0xFFFFF6E5).withValues(alpha: 0.16),
      ),
      dropdownMenuTheme: _dropdownMenuTheme(
        foreground: scheme.onSurface,
        background: const Color(0xFF30231B),
        focused: _darkFocusedGreen,
        error: scheme.error,
      ),
      searchBarTheme: _searchBarTheme(
        const Color(0xFF30231B),
        const Color(0xFFFFF6E5).withValues(alpha: 0.4),
      ),
      datePickerTheme: const DatePickerThemeData(
        backgroundColor: Color(0xFF30231B),
        headerBackgroundColor: Color(0xFF6FCF97),
        headerForegroundColor: Color(0xFF082814),
        todayForegroundColor: WidgetStatePropertyAll(Color(0xFF6FCF97)),
      ),
      timePickerTheme: const TimePickerThemeData(
        backgroundColor: Color(0xFF30231B),
        dialHandColor: Color(0xFF6FCF97),
        dialBackgroundColor: Color(0xFF44372C),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: _darkFocusedGreen,
        selectionColor: Color(0x5578C895),
        selectionHandleColor: _darkFocusedGreen,
      ),
    );
  }

  static InputDecorationTheme _inputDecorationTheme({
    required Color fillColor,
    required Color neutral,
    required Color focused,
    required Color error,
    required Color disabled,
  }) {
    OutlineInputBorder outline(Color color, [double width = 1.5]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecorationTheme(
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsetsDirectional.fromSTEB(14, 14, 14, 14),
      border: WidgetStateInputBorder.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return outline(disabled);
        if (states.contains(WidgetState.error)) return outline(error, 2);
        if (states.contains(WidgetState.focused)) return outline(focused, 2);
        if (states.contains(WidgetState.hovered)) {
          return outline(neutral.withValues(alpha: 0.9));
        }
        return outline(neutral);
      }),
      enabledBorder: outline(neutral),
      focusedBorder: outline(focused, 2),
      disabledBorder: outline(disabled),
      errorBorder: outline(error, 1.5),
      focusedErrorBorder: outline(error, 2),
      prefixIconColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.focused) ? focused : neutral,
      ),
      suffixIconColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.focused) ? focused : neutral,
      ),
      errorStyle: TextStyle(color: error),
      errorMaxLines: 3,
    );
  }

  static DropdownMenuThemeData _dropdownMenuTheme({
    required Color foreground,
    required Color background,
    required Color focused,
    required Color error,
  }) => DropdownMenuThemeData(
    textStyle: TextStyle(color: foreground),
    inputDecorationTheme: _inputDecorationTheme(
      fillColor: background,
      neutral: foreground.withValues(alpha: 0.4),
      focused: focused,
      error: error,
      disabled: foreground.withValues(alpha: 0.18),
    ),
    menuStyle: MenuStyle(
      backgroundColor: WidgetStatePropertyAll(background),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );

  static SearchBarThemeData _searchBarTheme(Color background, Color outline) =>
      SearchBarThemeData(
        backgroundColor: WidgetStatePropertyAll(background),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            side: BorderSide(color: outline, width: 1.5),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
}
