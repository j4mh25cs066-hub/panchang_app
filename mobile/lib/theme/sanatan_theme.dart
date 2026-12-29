import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Mysuru Panchangam wall-sheet color tokens.
abstract final class AppColors {
  // Surfaces, grid & borders
  static const Color parchment = Color(0xFFFAF6EE);
  static const Color card = Color(0xFFFFFFFF);
  static const Color skyBorder = Color(0xFF8DB6D8);
  static const Color sandRule = Color(0xFFE6C2A5);
  static const Color border = skyBorder;

  // Rail & date numeral accents
  static const Color cobaltBlue = Color(0xFF0A66B2);
  static const Color vermilion = Color(0xFFD83B01);
  static const Color deepRoyalBlue = Color(0xFF0B5394);
  static const Color crimsonNumeral = Color(0xFFC62828);
  static const Color activeCrimsonBorder = Color(0xFFD32F2F);

  // Tithi / rule / audio accents
  static const Color warmRust = Color(0xFFB85A1B);
  static const Color crimson = Color(0xFF9B2C2C);
  static const Color marigold = Color(0xFFD97706);
  static const Color sandalwood = Color(0xFFF6E2C5);

  // Callout & note highlights
  static const Color softYellow = Color(0xFFFFF8DC);
  static const Color softYellowBorder = Color(0xFFF2C94C);
  static const Color softRose = Color(0xFFFCE4EC);
  static const Color softRoseBorder = Color(0xFFF06292);

  // Distinct Vrata / Special Day palette
  static const Color hunnimeFill = Color(0xFFFEF3C7);
  static const Color hunnimeBorder = Color(0xFFD97706);
  static const Color hunnimeText = Color(0xFF92400E);

  static const Color amavaseFill = Color(0xFFE2E8F0);
  static const Color amavaseBorder = Color(0xFF475569);
  static const Color amavaseText = Color(0xFF0F172A);

  static const Color pradoshaFill = Color(0xFFF3E8FF);
  static const Color pradoshaBorder = Color(0xFF9333EA);
  static const Color pradoshaText = Color(0xFF6B21A8);

  static const Color sankashtiFill = Color(0xFFFFEDD5);
  static const Color sankashtiBorder = Color(0xFFEA580C);
  static const Color sankashtiText = Color(0xFF9A3412);

  // Ink hierarchy (>= 4.5:1 contrast)
  static const Color ink = Color(0xFF1F2937);
  static const Color mutedInk = Color(0xFF4B5563);

  /// Returns distinct high-contrast fill/border/text colors for a Vrata or Habba tag.
  static SignificanceBadgeStyle badgeStyleForTag(String tag) {
    if (tag.contains('Ekadashi')) {
      return const SignificanceBadgeStyle(
        fill: softYellow,
        border: softYellowBorder,
        text: warmRust,
      );
    }
    if (tag == 'Hunnime') {
      return const SignificanceBadgeStyle(
        fill: hunnimeFill,
        border: hunnimeBorder,
        text: hunnimeText,
      );
    }
    if (tag == 'Amavase') {
      return const SignificanceBadgeStyle(
        fill: amavaseFill,
        border: amavaseBorder,
        text: amavaseText,
      );
    }
    if (tag == 'Pradosha') {
      return const SignificanceBadgeStyle(
        fill: pradoshaFill,
        border: pradoshaBorder,
        text: pradoshaText,
      );
    }
    if (tag.contains('Sankashti')) {
      return const SignificanceBadgeStyle(
        fill: sankashtiFill,
        border: sankashtiBorder,
        text: sankashtiText,
      );
    }
    // Major Karnataka Habbas (Ugadi, Ganesha Chaturthi, Deepavali, Shivaratri, etc.)
    return const SignificanceBadgeStyle(
      fill: softRose,
      border: softRoseBorder,
      text: crimsonNumeral,
    );
  }
}

@immutable
class SignificanceBadgeStyle {
  const SignificanceBadgeStyle({
    required this.fill,
    required this.border,
    required this.text,
  });

  final Color fill;
  final Color border;
  final Color text;
}

/// Paired English and Kannada typography styles with tabular numeric support
/// and generous line heights for Kannada vowel marks and ottaksharas.
abstract final class SanatanTypography {
  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static TextStyle displaySerif({
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.ink,
    double? height,
  }) {
    return GoogleFonts.cormorantGaramond(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height ?? 1.15,
    );
  }

  static TextStyle bodySans({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    Color color = AppColors.ink,
    bool tabularNums = false,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height ?? 1.35,
      letterSpacing: letterSpacing,
      fontFeatures: tabularNums ? tabularFigures : null,
    );
  }

  static TextStyle tabularTime({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.ink,
  }) {
    return bodySans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      tabularNums: true,
    );
  }

  static TextStyle kannadaSerif({
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.ink,
    double? height,
  }) {
    return GoogleFonts.notoSerifKannada(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height ?? 1.35,
    );
  }

  static TextStyle kannadaSans({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    Color color = AppColors.mutedInk,
    double? height,
  }) {
    return GoogleFonts.notoSansKannada(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height ?? 1.4,
    );
  }
}

/// Application ThemeData implementing the Mysuru Panchangam wall-sheet palette.
abstract final class SanatanTheme {
  static BoxDecoration cardDecoration({
    Color color = AppColors.card,
    Color borderColor = AppColors.skyBorder,
    double borderWidth = 1,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: borderColor, width: borderWidth),
    );
  }

  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme().apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.parchment,
      colorScheme: const ColorScheme.light(
        primary: AppColors.cobaltBlue,
        onPrimary: Colors.white,
        secondary: AppColors.warmRust,
        onSecondary: Colors.white,
        tertiary: AppColors.marigold,
        onTertiary: Colors.white,
        error: AppColors.crimson,
        onError: Colors.white,
        surface: AppColors.card,
        onSurface: AppColors.ink,
        surfaceContainerHighest: AppColors.softYellow,
        outline: AppColors.skyBorder,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: SanatanTypography.displaySerif(fontSize: 34),
        displayMedium: SanatanTypography.displaySerif(fontSize: 28),
        headlineMedium: SanatanTypography.displaySerif(fontSize: 24),
        titleLarge: SanatanTypography.bodySans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: SanatanTypography.bodySans(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: SanatanTypography.bodySans(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        bodyMedium: SanatanTypography.bodySans(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.mutedInk,
        ),
        labelLarge: SanatanTypography.bodySans(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: AppColors.mutedInk,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cobaltBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: SanatanTypography.displaySerif(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.skyBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.sandRule,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
