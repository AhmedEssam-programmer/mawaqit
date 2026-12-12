import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ألوان "ورق المصحف": كريمي + أخضر غامق + ذهبي
class AppColors {
  static const ivory = Color(0xFFFBF6E9);
  static const green = Color(0xFF0F5240);
  static const greenDark = Color(0xFF0F3D2E);
  static const gold = Color(0xFFC9A227);
  static const goldSoft = Color(0xFFD9C48A);
  static const muted = Color(0xFF4A5D52);
}

class AppTheme {
  /// عناوين بخط الأميري (نسخ كلاسيكي)
  static TextStyle title(double size, {Color color = AppColors.green}) =>
      GoogleFonts.amiri(fontSize: size, fontWeight: FontWeight.bold, color: color);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.green,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.green,
      onPrimary: AppColors.ivory,
      secondary: AppColors.gold,
      surface: AppColors.ivory,
      onSurface: AppColors.greenDark,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.ivory,
    );
    return base.copyWith(
      textTheme: GoogleFonts.cairoTextTheme(base.textTheme)
          .apply(bodyColor: AppColors.greenDark, displayColor: AppColors.greenDark),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.ivory,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.green),
        titleTextStyle: title(28),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Color(0x33C9A227),
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.goldSoft),
      listTileTheme: const ListTileThemeData(iconColor: AppColors.green),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.ivory,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
