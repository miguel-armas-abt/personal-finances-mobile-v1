import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static const ink = Color(0xFF161A35);
  static const muted = Color(0xFF535E7B);
  static const background = Color(0xFFF2F4FB);
  static const primary = Color(0xFF3D67E8);
  static const navy = Color(0xFF242331);
  static const lavender = Color(0xFFEBE9FF);
  static const mint = Color(0xFFDCF7EB);
  static const green = Color(0xFF086348);
  static const pink = Color(0xFFFCE4E7);
  static const red = Color(0xFF9B2443);
  static const sky = Color(0xFFDDEEFF);
  static const blue = Color(0xFF3D67E8);
  static const sand = Color(0xFFFFF0D5);
  static const amber = Color(0xFF80520F);
  static const line = Color(0xFFDDE2F0);
  static const night = Color(0xFF121119);
  static const nightSurface = Color(0xFF1D1C27);
  static const nightRaised = Color(0xFF292835);
  static const nightMuted = Color(0xFFB3B0C2);
  static const nightAccent = Color(0xFF3D67E8);
  static const nightBlue = Color(0xFF7597FF);
  static const expenseAccent = Color(0xFFFF6B70);
  static const actionBlue = Color(0xFF3593F8);
  static const createMenuActionBackground = Color(0xFF1C406F);
  static const createMenuScrim = Color(0xBD121119);
  static const calendarSelectionBackground = Color(0xFF223854);
  static const calendarSelectionIcon = Color(0xFF46A8F6);
  static const categoryGold = Color(0xFFEDC65A);
  static const categoryMint = Color(0xFF53D9AC);

  static const calendarArtMinHeight = 136.0;
  static const calendarArtMaxHeight = 190.0;
  static const calendarArtParallaxTravel = 40.0;
  static const calendarArtFade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.white, Color(0x00FFFFFF)],
    stops: [.72, 1],
  );
  static const calendarArtText = Color(0xFFF7F6FC);
  static const calendarArtLabelBackground = Color(0xD9121119);
  static const calendarArtLabelRadius = 22.0;
  static const glassBorder = Color(0x3DF7F6FC);
  static const glassShadow = Color(0x24121119);
  static const financeItemSpacing = 8.0;
  static const calendarItemSpacing = financeItemSpacing;
  static const calendarPillHeight = 30.0;
  static const bottomNavigationSelectionDuration = Duration(milliseconds: 150);
  static const bottomNavigationInactiveFillOpacity = 0.09;
  static const calendarMonthPillRadius = BorderRadius.all(Radius.circular(8));
  static const calendarMonthSectionSpacing = 12.0;
  static const calendarMonthSelectionFill = Color(0x22F7F6FC);
  static const calendarExpenseSummaryFill = Color(0x1AF7F6FC);
  static const calendarExpenseSummaryAccent = Color(0xFFE1585F);
  static const calendarIncomeSummaryAccent = categoryMint;

  static Color incomeAmountColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? calendarIncomeSummaryAccent
      : green;

  static const calendarHeaderBottomRadius = 20.0;
  static const calendarHeaderBorderRadius = BorderRadius.vertical(
    bottom: Radius.circular(calendarHeaderBottomRadius),
  );
  static const _calendarHeaderLilac = Color(0xFF4F2A6E);
  static const calendarHeaderGradient = LinearGradient(
    colors: [Color(0xFF2B3B5D), _calendarHeaderLilac, Color(0xFF452860)],
    stops: [0, .73, 1],
  );
  static const calendarHeaderFade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00242333), Color(0xFF242333)],
  );
  static const glassSurfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xF0292835), Color(0xE61D1C27)],
  );
  static const glassNavigationGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xF5292835), Color(0xE61D1C27)],
  );
  static const pagePadding = EdgeInsets.symmetric(horizontal: 24);
  static const cardRadius = BorderRadius.all(Radius.circular(20));
  static const controlRadius = BorderRadius.all(Radius.circular(14));
  static const viewSelectorTrackRadius = BorderRadius.all(Radius.circular(23));
  static const viewSelectorItemRadius = BorderRadius.all(Radius.circular(18));
  static const viewSelectorTrackLight = Color(0xFFEFEAF7);
  static const viewSelectorTrackDark = nightRaised;
  static const viewSelectorSelection = LinearGradient(
    colors: [Color(0xFF9435D1), Color(0xFF652CB8)],
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
  );
  static const viewSelectorTransitionDuration = Duration(milliseconds: 160);

  static const categoryCardSpacing = 12.0;
  static const categoryBudgetBarHeight = 6.0;
  static const categoryBudgetBarRadius = BorderRadius.all(Radius.circular(10));
  static const categoryBudgetProgressDuration = Duration(milliseconds: 150);

  static const _categoryBudgetSpent = Color(0xFF1669C4);
  static const _categoryBudgetExceeded = Color(0xFFBE3C4B);

  static const categoryBudgetLight = (
    spent: _categoryBudgetSpent,
    remaining: Color(0xFFE8EAF3),
    exceeded: _categoryBudgetExceeded,
  );

  static const categoryBudgetDark = (
    spent: _categoryBudgetSpent,
    remaining: Color(0xFF292C3B),
    exceeded: _categoryBudgetExceeded,
  );

  static ThemeData light() => _base(
    ColorScheme.fromSeed(seedColor: primary).copyWith(
      primary: actionBlue,
      onPrimary: ink,
      primaryContainer: lavender,
      onPrimaryContainer: primary,
      secondaryContainer: mint,
      onSecondaryContainer: green,
      surface: Colors.white,
      onSurface: ink,
      onSurfaceVariant: muted,
      error: red,
      errorContainer: pink,
      onErrorContainer: red,
      outlineVariant: line,
    ),
    background,
  );

  static ThemeData dark() => _base(
    ColorScheme.fromSeed(
      seedColor: nightAccent,
      brightness: Brightness.dark,
    ).copyWith(
      primary: actionBlue,
      onPrimary: ink,
      primaryContainer: const Color(0xFF293B67),
      onPrimaryContainer: Colors.white,
      secondary: categoryMint,
      surface: nightSurface,
      onSurface: const Color(0xFFF7F6FC),
      onSurfaceVariant: nightMuted,
      outlineVariant: const Color(0xFF343249),
      error: expenseAccent,
    ),
    night,
  );

  static TextStyle summaryAmountStyle(BuildContext context) =>
      _amountStyle(Theme.of(context).textTheme.titleLarge, 20);

  static TextStyle budgetTotalAmountStyle(
    BuildContext context, {
    required bool multipleCurrencies,
  }) => _amountStyle(
    Theme.of(context).textTheme.titleLarge,
    multipleCurrencies ? 22 : 28,
  ).copyWith(height: 1.2);

  static TextStyle rowAmountStyle(BuildContext context) =>
      _amountStyle(Theme.of(context).textTheme.titleMedium, 13);

  static TextStyle _amountStyle(TextStyle? base, double fontSize) =>
      (base ?? const TextStyle()).copyWith(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle? sheetTitleStyle(BuildContext context) =>
      _modalTitleStyle(Theme.of(context).textTheme.titleLarge, 18);

  static TextStyle? _modalTitleStyle(TextStyle? style, double fontSize) => style
      ?.copyWith(fontSize: fontSize, fontWeight: FontWeight.w600, height: 1.2);

  static ThemeData _base(ColorScheme colors, Color canvas) {
    final theme = ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: canvas,
      fontFamily: 'Inter',
      useMaterial3: true,
    );
    final text = theme.textTheme
        .copyWith(
          headlineLarge: TextStyle(
            color: colors.onSurface,
            fontSize: 39,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
          headlineSmall: TextStyle(
            color: colors.onSurface,
            fontSize: 27,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
          titleLarge: TextStyle(
            color: colors.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
          titleMedium: TextStyle(
            color: colors.onSurface,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          bodyMedium: TextStyle(
            fontSize: 13,
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
          bodySmall: TextStyle(
            fontSize: 11,
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        )
        .apply(fontFamily: 'Inter');
    const shape = RoundedRectangleBorder(borderRadius: controlRadius);
    final buttonStyle = ButtonStyle(
      alignment: Alignment.centerLeft,
      minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
      shape: const WidgetStatePropertyAll(shape),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      ),
    );
    final border = OutlineInputBorder(
      borderRadius: controlRadius,
      borderSide: BorderSide.none,
    );

    return theme.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleSpacing: 24,
        titleTextStyle: text.headlineSmall?.copyWith(color: colors.onSurface),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: cardRadius),
        clipBehavior: Clip.antiAlias,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: Colors.white,
        elevation: 1,
        focusElevation: 2,
        hoverElevation: 2,
        highlightElevation: 2,
        shape: const RoundedRectangleBorder(borderRadius: cardRadius),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: canvas,
        indicatorColor: colors.primary,
        selectedIconTheme: IconThemeData(color: colors.onPrimary),
        unselectedIconTheme: IconThemeData(color: colors.onSurfaceVariant),
        selectedLabelTextStyle: TextStyle(color: colors.onSurface),
        unselectedLabelTextStyle: TextStyle(color: colors.onSurfaceVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: buttonStyle.copyWith(
          backgroundColor: WidgetStatePropertyAll(colors.surface),
          side: const WidgetStatePropertyAll(BorderSide.none),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 18,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        errorBorder: border.copyWith(
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
      ),
      dialogTheme: DialogThemeData(
        titleTextStyle: _modalTitleStyle(text.titleLarge, 22),
        backgroundColor: colors.surface,
        shape: const RoundedRectangleBorder(borderRadius: cardRadius),
      ),
    );
  }
}
