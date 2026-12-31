import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  // Brand palette: Navy / Cream / Gold
  static const navy = Color(0xFF0F1E36);
  static const navyLight = Color(0xFF1B3258);
  static const cream = Color(0xFFFBF7EE);
  static const creamSurface = Color(0xFFF3ECE0);
  static const gold = Color(0xFFD4A843);
  static const goldLight = Color(0xFFE9CA7A);

  // Status colors
  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFED6C02);
  static const error = Color(0xFFC62828);
  static const info = Color(0xFF0277BD);

  static const seed = navy;

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          brightness: Brightness.light,
          primary: navy,
          secondary: gold,
          surface: cream,
          error: error,
        ),
        scaffoldBackgroundColor: cream,
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: cream,
          elevation: 0,
        ),
        cardTheme: const CardThemeData(
          color: creamSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          brightness: Brightness.dark,
          primary: gold,
          secondary: goldLight,
          surface: navyLight,
          error: error,
        ),
        scaffoldBackgroundColor: navy,
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: cream,
          elevation: 0,
        ),
        cardTheme: const CardThemeData(
          color: navyLight,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
        ),
      );
}
