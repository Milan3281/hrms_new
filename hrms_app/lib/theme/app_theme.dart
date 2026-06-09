import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Legacy static colors - do not use for new screens. 
/// Use Theme.of(context).extension<AppThemeExtension>() instead.
class AppColors {
  // Primary Brand Colors
  static const Color primary = Color(0xFF1E40AF);      // Deep Blue
  static const Color primaryLight = Color(0xFF3B82F6);
  static const Color primaryDark = Color(0xFF1E3A8A);
  
  // Secondary
  static const Color secondary = Color(0xFF0EA5E9);
  static const Color accent = Color(0xFF8B5CF6);
  
  // Background
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  
  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF06B6D4);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color textWhite = Color(0xFFFFFFFF);
  
  // Border
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderDark = Color(0xFFCBD5E1);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E40AF), Color(0xFF3B82F6)],
  );
  
  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF059669), Color(0xFF10B981)],
  );
  
  static const LinearGradient warningGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD97706), Color(0xFFF59E0B)],
  );
  
  static const LinearGradient purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C3AED), Color(0xFF8B5CF6)],
  );
}

class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  final Color secondary;
  final Color accent;
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  
  final Color success;
  final Color successBackground;
  final Color warning;
  final Color warningBackground;
  final Color error;
  final Color errorBackground;
  final Color info;
  final Color infoBackground;
  
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textWhite;
  
  final Color border;
  final Color borderDark;
  
  final LinearGradient primaryGradient;
  final LinearGradient successGradient;
  final LinearGradient warningGradient;
  final LinearGradient purpleGradient;

  const AppThemeExtension({
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.secondary,
    required this.accent,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.success,
    required this.successBackground,
    required this.warning,
    required this.warningBackground,
    required this.error,
    required this.errorBackground,
    required this.info,
    required this.infoBackground,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textWhite,
    required this.border,
    required this.borderDark,
    required this.primaryGradient,
    required this.successGradient,
    required this.warningGradient,
    required this.purpleGradient,
  });

  @override
  AppThemeExtension copyWith({
    Color? primary,
    Color? primaryLight,
    Color? primaryDark,
    Color? secondary,
    Color? accent,
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? success,
    Color? successBackground,
    Color? warning,
    Color? warningBackground,
    Color? error,
    Color? errorBackground,
    Color? info,
    Color? infoBackground,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textWhite,
    Color? border,
    Color? borderDark,
    LinearGradient? primaryGradient,
    LinearGradient? successGradient,
    LinearGradient? warningGradient,
    LinearGradient? purpleGradient,
  }) {
    return AppThemeExtension(
      primary: primary ?? this.primary,
      primaryLight: primaryLight ?? this.primaryLight,
      primaryDark: primaryDark ?? this.primaryDark,
      secondary: secondary ?? this.secondary,
      accent: accent ?? this.accent,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      success: success ?? this.success,
      successBackground: successBackground ?? this.successBackground,
      warning: warning ?? this.warning,
      warningBackground: warningBackground ?? this.warningBackground,
      error: error ?? this.error,
      errorBackground: errorBackground ?? this.errorBackground,
      info: info ?? this.info,
      infoBackground: infoBackground ?? this.infoBackground,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textWhite: textWhite ?? this.textWhite,
      border: border ?? this.border,
      borderDark: borderDark ?? this.borderDark,
      primaryGradient: primaryGradient ?? this.primaryGradient,
      successGradient: successGradient ?? this.successGradient,
      warningGradient: warningGradient ?? this.warningGradient,
      purpleGradient: purpleGradient ?? this.purpleGradient,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) {
      return this;
    }
    return AppThemeExtension(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      success: Color.lerp(success, other.success, t)!,
      successBackground: Color.lerp(successBackground, other.successBackground, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningBackground: Color.lerp(warningBackground, other.warningBackground, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorBackground: Color.lerp(errorBackground, other.errorBackground, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoBackground: Color.lerp(infoBackground, other.infoBackground, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      textWhite: Color.lerp(textWhite, other.textWhite, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderDark: Color.lerp(borderDark, other.borderDark, t)!,
      primaryGradient: LinearGradient.lerp(primaryGradient, other.primaryGradient, t)!,
      successGradient: LinearGradient.lerp(successGradient, other.successGradient, t)!,
      warningGradient: LinearGradient.lerp(warningGradient, other.warningGradient, t)!,
      purpleGradient: LinearGradient.lerp(purpleGradient, other.purpleGradient, t)!,
    );
  }

  static const light = AppThemeExtension(
    primary: Color(0xFF4F46E5), // Deep Indigo
    primaryLight: Color(0xFF818CF8),
    primaryDark: Color(0xFF3730A3),
    secondary: Color(0xFF06B6D4), // Cyan
    accent: Color(0xFFF43F5E), // Rose
    background: Color(0xFFF8FAFC), // Slate 50
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFF1F5F9), // Slate 100
    success: Color(0xFF10B981), // Emerald
    successBackground: Color(0xFFD1FAE5),
    warning: Color(0xFFF59E0B), // Amber
    warningBackground: Color(0xFFFEF3C7),
    error: Color(0xFFEF4444), // Red
    errorBackground: Color(0xFFFEE2E2),
    info: Color(0xFF3B82F6), // Blue
    infoBackground: Color(0xFFDBEAFE),
    textPrimary: Color(0xFF0F172A), // Slate 900
    textSecondary: Color(0xFF475569), // Slate 600
    textTertiary: Color(0xFF94A3B8), // Slate 400
    textWhite: Color(0xFFFFFFFF),
    border: Color(0xFFE2E8F0), // Slate 200
    borderDark: Color(0xFFCBD5E1), // Slate 300
    primaryGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF4F46E5), Color(0xFF818CF8)],
    ),
    successGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF059669), Color(0xFF10B981)],
    ),
    warningGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFD97706), Color(0xFFF59E0B)],
    ),
    purpleGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF7C3AED), Color(0xFF8B5CF6)],
    ),
  );

  static const dark = AppThemeExtension(
    primary: Color(0xFF6366F1), // Indigo
    primaryLight: Color(0xFF818CF8),
    primaryDark: Color(0xFF4338CA),
    secondary: Color(0xFF22D3EE),
    accent: Color(0xFFFB7185),
    background: Color(0xFF0B0F19), // Very dark slate
    surface: Color(0xFF131B2C),    // Elevated slate
    surfaceVariant: Color(0xFF1E293B), // Higher elevation
    success: Color(0xFF10B981),
    successBackground: Color(0xFF064E3B),
    warning: Color(0xFFF59E0B),
    warningBackground: Color(0xFF78350F),
    error: Color(0xFFEF4444),
    errorBackground: Color(0xFF7F1D1D),
    info: Color(0xFF3B82F6),
    infoBackground: Color(0xFF1E3A8A),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textTertiary: Color(0xFF94A3B8),
    textWhite: Color(0xFFFFFFFF),
    border: Color(0xFF1E293B),
    borderDark: Color(0xFF334155),
    primaryGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF6366F1), Color(0xFF818CF8)],
    ),
    successGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF10B981), Color(0xFF34D399)],
    ),
    warningGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFF59E0B), Color(0xFFFBBF24)],
    ),
    purpleGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
    ),
  );
}

class AppTheme {
  static ThemeData get lightTheme {
    final ext = AppThemeExtension.light;
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ext.primary,
        brightness: Brightness.light,
        background: ext.background,
        surface: ext.surface,
      ),
      extensions: [ext],
      textTheme: GoogleFonts.outfitTextTheme(), // Modern premium font
      scaffoldBackgroundColor: ext.background,
      appBarTheme: AppBarTheme(
        backgroundColor: ext.surface,
        elevation: 0,
        scrolledUnderElevation: 2,
        shadowColor: ext.border,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: ext.textPrimary,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: ext.textPrimary),
      ),
      cardTheme: CardTheme(
        color: ext.surface,
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.05),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20), // More rounded corners
          side: BorderSide(color: ext.border.withOpacity(0.5), width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ext.primary,
          foregroundColor: ext.textWhite,
          elevation: 2,
          shadowColor: ext.primary.withOpacity(0.3),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ext.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: ext.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: ext.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        hintStyle: GoogleFonts.outfit(color: ext.textTertiary, fontSize: 15),
        labelStyle: GoogleFonts.outfit(color: ext.textSecondary, fontSize: 15),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: ext.surface,
        selectedItemColor: ext.primary,
        unselectedItemColor: ext.textTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w500, fontSize: 12),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: ext.surfaceVariant,
        selectedColor: ext.primary.withOpacity(0.1),
        labelStyle: GoogleFonts.outfit(fontSize: 14, color: ext.textPrimary, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: ext.border, width: 1),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    final ext = AppThemeExtension.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ext.primary,
        brightness: Brightness.dark,
        background: ext.background,
        surface: ext.surface,
      ),
      extensions: [ext],
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
      scaffoldBackgroundColor: ext.background,
      appBarTheme: AppBarTheme(
        backgroundColor: ext.surface,
        elevation: 0,
        scrolledUnderElevation: 2,
        shadowColor: Colors.black.withOpacity(0.8),
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: ext.textPrimary,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: ext.textPrimary),
      ),
      cardTheme: CardTheme(
        color: ext.surface,
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.2),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: ext.border.withOpacity(0.3), width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ext.primary,
          foregroundColor: ext.textWhite,
          elevation: 4,
          shadowColor: ext.primary.withOpacity(0.2),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ext.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: ext.border.withOpacity(0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: ext.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        hintStyle: GoogleFonts.outfit(color: ext.textTertiary, fontSize: 15),
        labelStyle: GoogleFonts.outfit(color: ext.textSecondary, fontSize: 15),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: ext.surface,
        selectedItemColor: ext.primaryLight,
        unselectedItemColor: ext.textTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w500, fontSize: 12),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: ext.surfaceVariant,
        selectedColor: ext.primary.withOpacity(0.3),
        labelStyle: GoogleFonts.outfit(fontSize: 14, color: ext.textPrimary, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: ext.border.withOpacity(0.5), width: 1),
        ),
      ),
    );
  }
}
