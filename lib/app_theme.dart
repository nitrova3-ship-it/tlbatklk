import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary      = Color(0xFFFF6000);
  static const Color primaryLight = Color(0xFFFF8534);
  static const Color primaryDark  = Color(0xFFE04E00);
  static const Color success  = Color(0xFF00A651);
  static const Color error    = Color(0xFFE53935);
  static const Color warning  = Color(0xFFFFA726);
  static const Color purple   = Color(0xFF5E35B1);
  static const Color teal     = Color(0xFF00897B);
  static const Color rose     = Color(0xFFD81B60);
  static const Color amber    = Color(0xFFF9A825);
  static const Color background   = Color(0xFFF7F7F7);
  static const Color surface      = Color(0xFFFFFFFF);
  static const Color surfaceAlt   = Color(0xFFF2F2F2);
  static const Color divider      = Color(0xFFEAEAEA);
  static const Color textPrimary  = Color(0xFF1A1A1A);
  static const Color textSecondary= Color(0xFF757575);
  static const Color textHint     = Color(0xFFB0B0B0);

  static List<BoxShadow> get cardShadow => [
    BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 14, offset: const Offset(0, 4)),
    BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4,  offset: const Offset(0, 1)),
  ];
  static List<BoxShadow> get subtleShadow => [
    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2)),
  ];
  static List<BoxShadow> get primaryShadow => [
    BoxShadow(color: primary.withOpacity(0.35), blurRadius: 18, offset: const Offset(0, 7)),
  ];

  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(seedColor: primary, primary: primary, secondary: teal, surface: surface, background: background),
      scaffoldBackgroundColor: background,
      textTheme: GoogleFonts.cairoTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: surface, foregroundColor: textPrimary, elevation: 0,
        scrolledUnderElevation: 1, shadowColor: Colors.black.withOpacity(0.08), centerTitle: true,
        iconTheme: const IconThemeData(color: textPrimary, size: 22),
        titleTextStyle: GoogleFonts.cairo(color: textPrimary, fontSize: 17, fontWeight: FontWeight.w700),
      ),
      cardTheme: CardThemeData(color: surface, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), clipBehavior: Clip.antiAlias),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary, foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0, textStyle: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary, minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          side: const BorderSide(color: primary, width: 1.5),
          textStyle: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: divider)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: divider)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primary, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        hintStyle: GoogleFonts.cairo(color: textHint, fontSize: 14),
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: primary, labelColor: primary, unselectedLabelColor: textSecondary,
        indicatorSize: TabBarIndicatorSize.label, dividerColor: divider,
        labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 13),
        unselectedLabelStyle: GoogleFonts.cairo(fontWeight: FontWeight.w500, fontSize: 13),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface, selectedItemColor: primary, unselectedItemColor: textHint,
        type: BottomNavigationBarType.fixed, elevation: 0,
        selectedLabelStyle: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w700),
        unselectedLabelStyle: GoogleFonts.cairo(fontSize: 11),
      ),
      dividerTheme: const DividerThemeData(color: divider, thickness: 1, space: 0),
    );
  }

  static const List<List<Color>> categoryGradients = [
    [Color(0xFFFF6000), Color(0xFFFF9A3C)],
    [Color(0xFF5E35B1), Color(0xFF9575CD)],
    [Color(0xFF00897B), Color(0xFF4DB6AC)],
  ];

  static const List<Color> supermarketColors = [
    Color(0xFFFF6000), Color(0xFF5E35B1), Color(0xFF00897B),
    Color(0xFFD81B60), Color(0xFFF9A825), Color(0xFF1565C0),
  ];
}
