import 'package:material_ui/material_ui.dart';

class AppColors {
  static const amber = Color(0xFFFF6B35);
  static const amberDark = Color(0xFFD94A20);
  static const amberLight = Color(0xFFFFE6DD);
  static const sage = Color(0xFF3F8C76);
  static const sageLight = Color(0xFFE7F3EF);
  static const teal = Color(0xFF2F7F8F);
  static const tealLight = Color(0xFFE1F1F4);
  static const blue = Color(0xFF3972B8);
  static const blueLight = Color(0xFFEAF1FA);
  static const red = Color(0xFFD94343);
  static const redLight = Color(0xFFFBEAEC);
  static const gold = Color(0xFFE8A93B);
  static const goldLight = Color(0xFFFBF3DF);
  static const cream = Color(0xFFF7F9FC);
  static const creamDark = Color(0xFFE9EEF5);
  static const brown = Color(0xFF17324D);
  static const brownLight = Color(0xFF35546F);
  static const muted = Color(0xFF7D8E9F);
  static const white = Color(0xFFFFFFFF);
}

class AppDesignTokens extends ThemeExtension<AppDesignTokens> {
  const AppDesignTokens();

  static const FontWeight weightRegular = FontWeight.w400;
  static const FontWeight weightMedium = FontWeight.w500;
  static const FontWeight weightSemibold = FontWeight.w600;
  static const FontWeight weightBold = FontWeight.w700;

  static const pageTitle = TextStyle(
    color: text,
    fontFamily: 'Arial',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );
  static const subtitle = TextStyle(
    color: muted,
    fontFamily: 'Arial',
    fontSize: 13,
    fontWeight: FontWeight.w400,
  );
  static const sectionTitle = TextStyle(
    color: muted,
    fontFamily: 'Arial',
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: .72,
  );
  static const cardTitle = TextStyle(
    color: text,
    fontFamily: 'Arial',
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );
  static const appBarTitle = TextStyle(
    color: text,
    fontFamily: 'Arial',
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );
  static const statNumber = TextStyle(
    color: text,
    fontFamily: 'Arial',
    fontSize: 22,
    fontWeight: FontWeight.w600,
  );
  static const label = TextStyle(
    color: muted,
    fontFamily: 'Arial',
    fontSize: 12,
  );
  static const labelSmall = label;
  static const appBarSubtitle = TextStyle(
    color: muted,
    fontFamily: 'Arial',
    fontSize: 12,
    fontWeight: FontWeight.w400,
  );
  static const bodySmall = label;
  static const chip = TextStyle(
    color: text,
    fontFamily: 'Arial',
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );
  static const chipCount = TextStyle(
    color: muted,
    fontFamily: 'Arial',
    fontSize: 12,
    fontWeight: FontWeight.w600,
  );
  static const dataEmphasis = TextStyle(
    color: text,
    fontFamily: 'Arial',
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(
    color: text,
    fontFamily: 'Arial',
    fontSize: 14,
  );
  static const sidebarBrandTitle = TextStyle(
    color: AppColors.white,
    fontFamily: 'Arial',
    fontSize: 14,
    fontWeight: FontWeight.w700,
  );
  static const sidebarBrandSubtitle = TextStyle(
    color: AppColors.white,
    fontFamily: 'Arial',
    fontSize: 12,
  );
  static const sidebarProfileName = TextStyle(
    color: AppColors.white,
    fontFamily: 'Arial',
    fontSize: 12,
    fontWeight: FontWeight.w700,
  );
  static const sidebarProfileRole = TextStyle(
    color: AppColors.white,
    fontFamily: 'Arial',
    fontSize: 10,
  );
  static const sidebarGroup = TextStyle(
    color: AppColors.white,
    fontFamily: 'Arial',
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.1,
  );
  static const sidebarNav = TextStyle(
    color: AppColors.white,
    fontFamily: 'Arial',
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );
  static const sidebarBadge = TextStyle(
    color: AppColors.white,
    fontFamily: 'Arial',
    fontSize: 12,
    fontWeight: FontWeight.bold,
  );
  static const sidebarBrand = AppColors.brown;
  static const sidebarAccent = AppColors.amber;
  static const sidebarAccentLight = AppColors.amberLight;
  static const sidebarAccentDark = AppColors.amberDark;
  static const sidebarText = AppColors.white;
  static const Color text = AppColors.brown;
  static const Color muted = AppColors.muted;
  static const Color background = AppColors.cream;
  static const Color card = AppColors.white;
  static final Color border = AppColors.brown.withValues(alpha: .07);
  static const Color accent = AppColors.amber;
  static const Color accentDark = AppColors.amberDark;
  static const Color accentText = AppColors.brown;
  static const Color primaryButton = AppColors.amber;
  static const Color reportIcon = AppColors.brownLight;
  static const Color actionIcon = AppColors.sage;
  static const Color communityIcon = AppColors.amberDark;
  static const Color savedIcon = AppColors.red;
  static const Color notificationIcon = AppColors.amber;
  static const Color alert = AppColors.red;
  static const Color alertTint = AppColors.redLight;
  static const Color mutedZero = AppColors.muted;
  static final Color borderSubtle = border;
  static const Color notificationTint = AppColors.goldLight;
  static const double cardRadius = 12;
  static const double pillRadius = 999;
  static const double pagePadding = 16;
  static const double gapExtraSmall = 4;
  static const double gapSmall = 8;
  static const double gapMedium = 12;
  static const double gapLarge = 16;
  static const double gapSection = 20;
  static const double emptyStatePadding = 24;
  static final Color shadow = AppColors.brown.withValues(alpha: .07);
  static const double appBarSubtitleSize = 12;
  static const double labelSize = 12;
  static const double chipSize = 13;
  static const double subtitleSize = 13;
  static const double bodySize = 14;
  static const double appBarTitleSize = 18;
  static const double pageTitleSize = 20;
  static const double statNumberSize = 22;
  static const double buttonHeight = 40;
  static const double statIconSize = 20;
  static const double statIconBoxSize = 36;
  static const double decorativeSmall = 24;
  static const double decorativePhoto = 28;
  static const double decorativeRole = 27;
  static const double decorativeApplication = 32;
  static const double decorativeMedium = 40;
  static const double decorativeLarge = 48;
  static const double decorativeHero = 56;
  static const double decorativeBrand = 52;
  static const double decorativeBrandMark = 58;
  static const double decorativeIllustration = 74;
  static const double decorativeIcon = 28;
  static const double decorativeAvatar = 32;
  static const double decorativeTiny = 10;
  static const double decorativeSmallLabel = 11;
  static const double decorativeLargeIcon = 54;
  static const double brandCopySize = 16;
  static const double decorativeHeroMark = 58;
  static const double spacingTight = 2;
  static const double spacingCompact = 6;
  static const double spacingCard = 12;
  static const double spacingWide = 18;
  static const double spacingExtraWide = 22;
  static const double spacingPage = 26;
  static const double spacingSectionLarge = 64;
  static const button = TextStyle(
    color: text,
    fontFamily: 'Arial',
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static ThemeData apply(ThemeData base) {
    final borderSide = BorderSide(color: border, width: 1);
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(cardRadius),
      borderSide: borderSide,
    );
    return base.copyWith(
      scaffoldBackgroundColor: background,
      colorScheme: base.colorScheme.copyWith(
        primary: accent,
        onPrimary: card,
        surface: card,
        onSurface: text,
      ),
      extensions: const <ThemeExtension<dynamic>>[AppDesignTokens()],
      appBarTheme: AppBarTheme(
        toolbarHeight: 56,
        backgroundColor: card,
        foregroundColor: text,
        titleTextStyle: appBarTitle,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      textTheme: base.textTheme.apply(fontFamily: 'Arial').copyWith(
            headlineLarge: pageTitle,
            headlineMedium: pageTitle,
            titleLarge: cardTitle,
            titleMedium: cardTitle,
            bodyLarge: body,
            bodyMedium: body,
            bodySmall: label,
            labelLarge: button,
            labelSmall: label,
            displayLarge: pageTitle,
            displayMedium: pageTitle,
            displaySmall: pageTitle,
            titleSmall: label,
          ),
      cardTheme: CardThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: shadow,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: borderSide,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: outline,
        enabledBorder: outline,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          borderSide: const BorderSide(color: AppColors.red),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          foregroundColor: card,
          backgroundColor: accent,
          minimumSize: const Size(0, buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          textStyle: button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentDark,
          minimumSize: const Size(0, buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          side: BorderSide(color: border),
          textStyle: button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentDark,
          minimumSize: const Size(0, buttonHeight),
          textStyle: button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(36, 36),
          maximumSize: const Size(36, 36),
          foregroundColor: muted,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
        space: 16,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: card,
        selectedColor: accent,
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(pillRadius),
        ),
        labelStyle: chip,
      ),
    );
  }

  static Color statusBackground(String value) {
    final status = value.toLowerCase();
    if (status.contains('pending') || status.contains('review')) {
      return AppColors.goldLight;
    }
    if (status.contains('cancel') ||
        status.contains('reject') ||
        status.contains('inactive') ||
        status.contains('critical')) {
      return AppColors.redLight;
    }
    if (status.contains('ready') ||
        status.contains('resolved') ||
        status.contains('completed') ||
        status.contains('closed') ||
        status.contains('approved') ||
        status.contains('active') ||
        status.contains('public')) {
      return AppColors.sageLight;
    }
    if (status.contains('respond') ||
        status.contains('recover') ||
        status.contains('on the way') ||
        status.contains('progress') ||
        status.contains('accepted')) {
      return AppColors.tealLight;
    }
    return AppColors.creamDark;
  }

  static Color statusForeground(String value) {
    final status = value.toLowerCase();
    if (status.contains('cancel') ||
        status.contains('reject') ||
        status.contains('inactive') ||
        status.contains('critical')) {
      return AppColors.amberDark;
    }
    return text;
  }

  @override
  AppDesignTokens copyWith() => this;

  @override
  AdminDesignTokens lerp(
    covariant ThemeExtension<AppDesignTokens>? other,
    double t,
  ) =>
      this;
}

extension AdminThemeContext on BuildContext {
  bool get isDesignSystem =>
      Theme.of(this).extension<AppDesignTokens>() != null;

  bool get isAdminDesign => isDesignSystem;
}

typedef AdminDesignTokens = AppDesignTokens;
