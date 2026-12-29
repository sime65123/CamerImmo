import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ═════════════════════════════════════════════════════════════════════════════
//  CamerImmo — Design system
//
//  • AppColors   : palette. Les couleurs de surface, de texte, de bordure et
//                  les fonds teintés (…Light) suivent le mode sombre via
//                  [AppColors.isDark] ; les couleurs de marque et sémantiques
//                  sont constantes.
//  • AppSpacing / AppRadius / AppShadows / AppGradients / AppDurations :
//                  jetons de mise en page à utiliser à la place de valeurs
//                  « magiques ».
//  • AppText     : échelle typographique (Poppins), couleurs adaptées au mode.
//  • AppTheme    : ThemeData Material 3 complet (clair et sombre).
//
//  Le mode sombre fonctionne ainsi : CamerImmoApp met à jour
//  [AppColors.isDark] puis reconstruit toute l'application (clé sur
//  MaterialApp). Les getters ci-dessous renvoient donc toujours la bonne
//  valeur pendant un build. Conséquence : ne pas les utiliser dans une
//  expression `const`.
// ═════════════════════════════════════════════════════════════════════════════

/// Valeurs brutes d'une palette (claire ou sombre).
class _Palette {
  const _Palette({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textHint,
    required this.border,
    required this.borderLight,
    required this.primaryLight,
    required this.primaryLighter,
    required this.accentLight,
    required this.successLight,
    required this.errorLight,
    required this.warningLight,
    required this.infoLight,
    required this.mtnYellowLight,
    required this.orangeOrangeLight,
    required this.onPrimaryContainer,
    required this.snackBar,
  });

  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textHint;
  final Color border;
  final Color borderLight;
  final Color primaryLight;
  final Color primaryLighter;
  final Color accentLight;
  final Color successLight;
  final Color errorLight;
  final Color warningLight;
  final Color infoLight;
  final Color mtnYellowLight;
  final Color orangeOrangeLight;
  final Color onPrimaryContainer;
  final Color snackBar;

  static const light = _Palette(
    background: Color(0xFFF5F7FA),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFF1F4F7),
    surfaceContainerLow: Color(0xFFF9FAFB),
    surfaceContainer: Color(0xFFF3F5F7),
    surfaceContainerHigh: Color(0xFFEEF1F4),
    surfaceContainerHighest: Color(0xFFE7EBEF),
    textPrimary: Color(0xFF1A1A2E),
    textSecondary: Color(0xFF6B7280),
    textTertiary: Color(0xFF8B95A5),
    textHint: Color(0xFFA3ABB8),
    border: Color(0xFFE5E7EB),
    borderLight: Color(0xFFF0F2F5),
    primaryLight: Color(0xFFE8F5F0),
    primaryLighter: Color(0xFFF0FAF6),
    accentLight: Color(0xFFFEF3C7),
    successLight: Color(0xFFD1FAE5),
    errorLight: Color(0xFFFEE2E2),
    warningLight: Color(0xFFFEF3C7),
    infoLight: Color(0xFFE0EDFF),
    mtnYellowLight: Color(0xFFFFFBE6),
    orangeOrangeLight: Color(0xFFFFF0E6),
    onPrimaryContainer: Color(0xFF0F6E56),
    snackBar: Color(0xFF1F2937),
  );

  static const dark = _Palette(
    background: Color(0xFF0F172A),
    surface: Color(0xFF1E293B),
    surfaceVariant: Color(0xFF2B3A50),
    surfaceContainerLow: Color(0xFF172033),
    surfaceContainer: Color(0xFF1E293B),
    surfaceContainerHigh: Color(0xFF253246),
    surfaceContainerHighest: Color(0xFF2E3B51),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFA3B1C6),
    textTertiary: Color(0xFF7D8CA3),
    textHint: Color(0xFF64748B),
    border: Color(0xFF334155),
    borderLight: Color(0xFF273449),
    primaryLight: Color(0xFF12372D),
    primaryLighter: Color(0xFF0F2B24),
    accentLight: Color(0xFF3A2E10),
    successLight: Color(0xFF0F3A2C),
    errorLight: Color(0xFF3B1A1D),
    warningLight: Color(0xFF3A2E10),
    infoLight: Color(0xFF172A46),
    mtnYellowLight: Color(0xFF3A3310),
    orangeOrangeLight: Color(0xFF3A2312),
    onPrimaryContainer: Color(0xFF8EE3C4),
    snackBar: Color(0xFF334155),
  );
}

class AppColors {
  AppColors._();

  /// Mis à jour par CamerImmoApp avant chaque rebuild (mode sombre).
  static bool isDark = false;

  static _Palette get _p => isDark ? _Palette.dark : _Palette.light;

  // ─── Marque ───────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF1D9E75);
  static const Color primaryDark = Color(0xFF0F6E56);
  static Color get primaryLight => _p.primaryLight;
  static Color get primaryLighter => _p.primaryLighter;
  static const Color accent = Color(0xFFF59E0B);
  static Color get accentLight => _p.accentLight;

  // ─── Surfaces, textes, bordures (suivent le mode sombre) ──────────────────
  static Color get background => _p.background;
  static Color get surface => _p.surface;
  static Color get surfaceVariant => _p.surfaceVariant;
  static Color get textPrimary => _p.textPrimary;
  static Color get textSecondary => _p.textSecondary;
  static Color get textTertiary => _p.textTertiary;
  static Color get textHint => _p.textHint;
  static Color get border => _p.border;
  static Color get borderLight => _p.borderLight;

  /// Couleur de fond des SnackBars / infobulles.
  static Color get inverseSurface => _p.snackBar;

  /// Voile sombre posé sur les photos pour garder le texte lisible.
  static const Color scrim = Color(0x8A000000);

  // ─── Sémantique ───────────────────────────────────────────────────────────
  static const Color success = Color(0xFF10B981);
  static Color get successLight => _p.successLight;
  static const Color error = Color(0xFFEF4444);
  static Color get errorLight => _p.errorLight;
  static const Color warning = Color(0xFFF59E0B);
  static Color get warningLight => _p.warningLight;
  static const Color info = Color(0xFF3B82F6);
  static Color get infoLight => _p.infoLight;

  // ─── Statuts des biens ────────────────────────────────────────────────────
  static const Color available = Color(0xFF10B981);
  static const Color rented = Color(0xFF3B82F6);
  static const Color maintenance = Color(0xFFF59E0B);
  static const Color inactive = Color(0xFF9CA3AF);

  // ─── Valeurs sombres brutes (compatibilité) ───────────────────────────────
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceVariant = Color(0xFF2B3A50);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFA3B1C6);

  // ─── Opérateurs Mobile Money ──────────────────────────────────────────────
  static const Color mtnYellow = Color(0xFFFFCC00);
  static Color get mtnYellowLight => _p.mtnYellowLight;
  static const Color orangeOrange = Color(0xFFFF6600);
  static Color get orangeOrangeLight => _p.orangeOrangeLight;

  /// Fond teinté adapté au mode (badges, pastilles d'icônes…).
  static Color tint(Color color, [double lightAlpha = 0.12]) =>
      color.withValues(alpha: isDark ? lightAlpha * 1.8 : lightAlpha);
}

/// Espacements (grille de 4 px).
class AppSpacing {
  AppSpacing._();
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Marge horizontale standard des écrans.
  static const double screen = 20;
  static const EdgeInsets screenPadding =
      EdgeInsets.symmetric(horizontal: screen);
}

/// Rayons d'arrondi.
class AppRadius {
  AppRadius._();
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 28;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius sheet =
      BorderRadius.vertical(top: Radius.circular(xxl));
}

/// Ombres. En mode sombre les ombres sont invisibles : on les remplace par
/// une bordure (voir [AppDecorations.card]).
class AppShadows {
  AppShadows._();

  static List<BoxShadow> get card => AppColors.isDark
      ? const []
      : const [
          BoxShadow(
            color: Color(0x0F101828),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ];

  static List<BoxShadow> get soft => AppColors.isDark
      ? const []
      : const [
          BoxShadow(
            color: Color(0x0A101828),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ];

  static List<BoxShadow> get elevated => AppColors.isDark
      ? const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x1A101828),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ];

  /// Halo coloré sous un bouton / une carte de marque.
  static List<BoxShadow> colored(Color color, {double opacity = 0.28}) => [
        BoxShadow(
          color: color.withValues(alpha: AppColors.isDark ? opacity * 0.6 : opacity),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ];
}

/// Dégradés de marque.
class AppGradients {
  AppGradients._();

  /// En-têtes et cartes « héros ».
  static LinearGradient get primary => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: AppColors.isDark
            ? const [Color(0xFF168765), Color(0xFF0B4F3E)]
            : const [AppColors.primary, AppColors.primaryDark],
      );

  /// Voile en bas d'une photo pour y poser du texte blanc.
  static const LinearGradient photoScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00000000), Color(0xA6000000)],
  );
}

/// Décorations prêtes à l'emploi.
class AppDecorations {
  AppDecorations._();

  /// Carte standard : surface, arrondi, ombre douce (clair) ou bordure
  /// (sombre).
  static BoxDecoration card({
    Color? color,
    double radius = AppRadius.md,
    Color? borderColor,
    bool shadow = true,
  }) {
    final border = borderColor ?? (AppColors.isDark ? AppColors.border : null);
    return BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      border: border == null ? null : Border.all(color: border),
      boxShadow: shadow ? AppShadows.card : null,
    );
  }
}

/// Durées d'animation.
class AppDurations {
  AppDurations._();
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
}

/// Échelle typographique. Les styles incluent la police (utilisables aussi
/// dans un TextSpan de RichText) et une couleur adaptée au mode courant :
/// utiliser `.copyWith(color: …)` pour la changer.
class AppText {
  AppText._();
  static const String font = 'Poppins';

  static TextStyle get display => TextStyle(
        fontFamily: font,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
        color: AppColors.textPrimary,
      );
  static TextStyle get h1 => TextStyle(
        fontFamily: font,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.3,
        color: AppColors.textPrimary,
      );
  static TextStyle get h2 => TextStyle(
        fontFamily: font,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.2,
        color: AppColors.textPrimary,
      );
  static TextStyle get h3 => TextStyle(
        fontFamily: font,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: AppColors.textPrimary,
      );
  static TextStyle get title => TextStyle(
        fontFamily: font,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: AppColors.textPrimary,
      );
  static TextStyle get bodyStrong => TextStyle(
        fontFamily: font,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: AppColors.textPrimary,
      );
  static TextStyle get body => TextStyle(
        fontFamily: font,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AppColors.textSecondary,
      );
  static TextStyle get label => TextStyle(
        fontFamily: font,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: AppColors.textPrimary,
      );
  static TextStyle get caption => TextStyle(
        fontFamily: font,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: AppColors.textTertiary,
      );
  static TextStyle get overline => TextStyle(
        fontFamily: font,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0.6,
        color: AppColors.textTertiary,
      );

  /// Montants (prix, loyers) : chiffres à chasse fixe pour l'alignement.
  static TextStyle get price => const TextStyle(
        fontFamily: font,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
        fontFeatures: [FontFeature.tabularFigures()],
      );
}

class AppTheme {
  AppTheme._();

  static const String _fontFamily = 'Poppins';

  /// Barre de statut pour un contenu clair (icônes sombres).
  static SystemUiOverlayStyle get overlayForLightContent =>
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFFFFFFF),
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarDividerColor: Colors.transparent,
      );

  /// Barre de statut pour un contenu sombre (icônes claires).
  static SystemUiOverlayStyle get overlayForDarkContent =>
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF1E293B),
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: Colors.transparent,
      );

  /// Style par défaut selon le mode courant.
  static SystemUiOverlayStyle get overlayStyle =>
      AppColors.isDark ? overlayForDarkContent : overlayForLightContent;

  /// Pour les écrans dont le haut est un en-tête vert (icônes blanches),
  /// la barre de navigation système restant assortie au mode courant.
  static SystemUiOverlayStyle get overlayOnPrimary => overlayStyle.copyWith(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      );

  static ThemeData get lightTheme => _build(Brightness.light);
  static ThemeData get darkTheme => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final p = isDark ? _Palette.dark : _Palette.light;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: p.primaryLight,
      onPrimaryContainer: p.onPrimaryContainer,
      secondary: AppColors.accent,
      onSecondary: Colors.white,
      secondaryContainer: p.accentLight,
      error: AppColors.error,
      onError: Colors.white,
      errorContainer: p.errorLight,
      surface: p.surface,
      onSurface: p.textPrimary,
      onSurfaceVariant: p.textSecondary,
      surfaceContainerLowest: isDark ? p.background : p.surface,
      surfaceContainerLow: p.surfaceContainerLow,
      surfaceContainer: p.surfaceContainer,
      surfaceContainerHigh: p.surfaceContainerHigh,
      surfaceContainerHighest: p.surfaceContainerHighest,
      outline: p.border,
      outlineVariant: p.borderLight,
      inverseSurface: p.snackBar,
      onInverseSurface: Colors.white,
      inversePrimary: const Color(0xFF8EE3C4),
      surfaceTint: Colors.transparent,
    );

    TextStyle t(double size, FontWeight weight, Color color,
            {double? height, double? letterSpacing}) =>
        TextStyle(
          fontFamily: _fontFamily,
          fontSize: size,
          fontWeight: weight,
          color: color,
          height: height,
          letterSpacing: letterSpacing,
        );

    final textTheme = TextTheme(
      displayLarge: t(32, FontWeight.w700, p.textPrimary,
          height: 1.2, letterSpacing: -0.5),
      displayMedium: t(28, FontWeight.w700, p.textPrimary,
          height: 1.2, letterSpacing: -0.5),
      displaySmall: t(24, FontWeight.w700, p.textPrimary, height: 1.25),
      headlineLarge: t(24, FontWeight.w600, p.textPrimary, height: 1.25),
      headlineMedium: t(20, FontWeight.w600, p.textPrimary, height: 1.3),
      headlineSmall: t(18, FontWeight.w600, p.textPrimary, height: 1.3),
      titleLarge: t(16, FontWeight.w600, p.textPrimary, height: 1.35),
      titleMedium: t(14, FontWeight.w500, p.textPrimary, height: 1.4),
      titleSmall: t(13, FontWeight.w500, p.textPrimary, height: 1.4),
      bodyLarge: t(16, FontWeight.w400, p.textPrimary, height: 1.5),
      bodyMedium: t(14, FontWeight.w400, p.textSecondary, height: 1.45),
      bodySmall: t(12, FontWeight.w400, p.textTertiary, height: 1.4),
      labelLarge: t(14, FontWeight.w600, p.textPrimary),
      labelMedium: t(12, FontWeight.w500, p.textSecondary),
      labelSmall: t(11, FontWeight.w500, p.textTertiary, letterSpacing: 0.3),
    );

    final radius12 = BorderRadius.circular(AppRadius.sm);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    const buttonText = TextStyle(
      fontFamily: _fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: _fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: p.background,
      cardColor: p.surface,
      dividerColor: p.borderLight,
      hintColor: p.textHint,
      disabledColor: p.textHint,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: p.textPrimary, size: 24),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: AppColors.primary.withValues(alpha: 0.25),
        selectionHandleColor: AppColors.primary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        systemOverlayStyle: (isDark
                ? overlayForDarkContent
                : overlayForLightContent)
            .copyWith(
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.45),
          disabledForegroundColor: Colors.white.withValues(alpha: 0.9),
          minimumSize: const Size(double.infinity, 56),
          shape: buttonShape,
          elevation: 0,
          shadowColor: Colors.transparent,
          textStyle: buttonText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.45),
          disabledForegroundColor: Colors.white.withValues(alpha: 0.9),
          minimumSize: const Size(64, 52),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(double.infinity, 56),
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: p.textPrimary,
          minimumSize: const Size(44, 44),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 3,
        highlightElevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        extendedTextStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: BorderSide.none,
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: const BorderSide(color: AppColors.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        prefixIconColor: p.textTertiary,
        suffixIconColor: p.textTertiary,
        hintStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          color: p.textHint,
        ),
        labelStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          color: p.textSecondary,
        ),
        floatingLabelStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.primary,
        ),
        errorStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 12,
          color: AppColors.error,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: isDark ? BorderSide(color: p.border) : BorderSide.none,
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surfaceVariant,
        selectedColor: AppColors.primary,
        disabledColor: p.surfaceVariant,
        checkmarkColor: Colors.white,
        labelStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 13,
          color: p.textPrimary,
        ),
        secondaryLabelStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 13,
          color: Colors.white,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        modalBackgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: Colors.black.withValues(alpha: isDark ? 0.6 : 0.45),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheet),
        clipBehavior: Clip.antiAlias,
        dragHandleColor: p.border,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        titleTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: p.textPrimary,
        ),
        contentTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          height: 1.5,
          color: p.textSecondary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.snackBar,
        actionTextColor: const Color(0xFF8EE3C4),
        contentTextStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 4,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        textStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          color: p.textPrimary,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: p.snackBar,
          borderRadius: BorderRadius.circular(AppRadius.xs),
        ),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 12,
          color: Colors.white,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : (isDark ? p.textTertiary : Colors.white),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : p.surfaceContainerHighest,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : Colors.transparent,
        ),
        checkColor: WidgetStateProperty.all(Colors.white),
        side: BorderSide(color: p.textTertiary, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : p.textTertiary,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.primary,
        inactiveTrackColor: p.primaryLight,
        thumbColor: AppColors.primary,
        overlayColor: AppColors.primary.withValues(alpha: 0.12),
        valueIndicatorColor: AppColors.primary,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: p.primaryLight,
        circularTrackColor: Colors.transparent,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primary,
        unselectedLabelColor: p.textTertiary,
        indicatorColor: AppColors.primary,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: p.borderLight,
        labelStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.textSecondary,
        textColor: p.textPrimary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: AppColors.primary,
        headerForegroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: p.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: p.textTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 10,
          fontWeight: FontWeight.w400,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: p.borderLight,
        thickness: 1,
        space: 1,
      ),
      scrollbarTheme: ScrollbarThemeData(
        radius: const Radius.circular(8),
        thickness: WidgetStateProperty.all(4),
        thumbColor: WidgetStateProperty.all(p.border),
      ),
    );
  }
}
