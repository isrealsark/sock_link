import 'package:flutter/material.dart';
import 'features/auth/auth_gate.dart';

class SokoLinkApp extends StatelessWidget {
  const SokoLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFF9500);
    const darkOrange = Color(0xFFE68500);
    const lightOrange = Color(0xFFFFB84D);
    const white = Colors.white;
    final lightScheme = ColorScheme.fromSeed(
      seedColor: orange,
      brightness: Brightness.light,
    ).copyWith(
      primary: orange,
      onPrimary: white,
      primaryContainer: const Color(0xFFFFE0B2),
      onPrimaryContainer: darkOrange,
      secondary: orange,
      onSecondary: white,
      secondaryContainer: const Color(0xFFFFE0B2),
      tertiary: lightOrange,
      onTertiary: darkOrange,
      surface: white,
      surfaceContainer: const Color(0xFFFFF5E6),
      outline: const Color(0xFFD4A574),
    );
    final darkScheme = ColorScheme.fromSeed(
      seedColor: orange,
      brightness: Brightness.dark,
    ).copyWith(
      primary: lightOrange,
      onPrimary: const Color(0xFF662D00),
      primaryContainer: darkOrange,
      secondary: lightOrange,
      tertiary: lightOrange,
      surface: const Color.fromARGB(255, 26, 26, 26),
      surfaceContainer: const Color(0xFF2D2D2D),
    );
    return MaterialApp(
      title: 'SokoLink',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: lightScheme,
        scaffoldBackgroundColor: white,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: orange,
          foregroundColor: white,
          centerTitle: false,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          margin: EdgeInsets.zero,
          color: white,
          elevation: 1,
          shadowColor: orange.withValues(alpha: 0.12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: darkScheme,
        scaffoldBackgroundColor: const Color(0xFF1A1A1A),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
        ),
        cardTheme: CardThemeData(
          margin: EdgeInsets.zero,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}
