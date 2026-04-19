import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../feed/presentation/feed_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'High-Perf Feed',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: const FeedScreen(),
    );
  }

  ThemeData _buildTheme() {
    const seedColor = Color(0xFF3D6FEB);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
      surface: const Color(0xFFF4F6FB),
      background: const Color(0xFFF4F6FB),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,

      // ── Typography ────────────────────────────────────────────────────────
      textTheme: const TextTheme(
        // Card title
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: Color(0xFF111827),
        ),
        // Body copy inside cards
        bodyMedium: TextStyle(
          fontSize: 13.5,
          height: 1.5,
          color: Color(0xFF405066),
        ),
        // Timestamps, hints
        bodySmall: TextStyle(
          fontSize: 12,
          color: Color(0xFF66758C),
          letterSpacing: 0.1,
        ),
        // Detail screen headline
        headlineSmall: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          color: Color(0xFF111827),
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          height: 1.6,
          color: Color(0xFF4B5B70),
        ),
      ),

      // ── AppBar ────────────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFFF4F6FB),
        foregroundColor: const Color(0xFF111827),
        elevation: 0,
        scrolledUnderElevation: 0.5,
        shadowColor: Colors.black12,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: Color(0xFF111827),
        ),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),

      // ── Cards ─────────────────────────────────────────────────────────────
      cardTheme: CardTheme(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        margin: EdgeInsets.zero,
      ),

      // ── Filled buttons ────────────────────────────────────────────────────
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: seedColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),

      // ── Elevated buttons ──────────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // ── SnackBar ──────────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1C2B3A),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),

      scaffoldBackgroundColor: const Color(0xFFF4F6FB),
    );
  }
}
