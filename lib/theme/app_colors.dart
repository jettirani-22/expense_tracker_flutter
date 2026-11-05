import 'package:flutter/material.dart';

/// Design tokens matching the ExpenseTracker+ reference design with full Dark Mode support.
class AppColors {
  AppColors._();

  // Primary Accent & Brand
  static const Color primaryPurple = Color(0xFF6C4CF1);
  static const Color darkPurple = Color(0xFF4B2DBF);
  static const Color lightPurple = Color(0xFFF2EEFF);

  // Sidebar Gradient & Backgrounds
  static const Color sidebarTop = Color(0xFF381A94);
  static const Color sidebarBottom = Color(0xFF26106B);
  static const Color sidebarTopDark = Color(0xFF1B0E44);
  static const Color sidebarBottomDark = Color(0xFF12082C);

  static const Color sidebarActivePill = Color(0xFF6C4CF1);
  static const Color sidebarActiveGlow = Color(0x666C4CF1);
  static const Color sidebarTextActive = Colors.white;
  static const Color sidebarTextInactive = Color(0xFFB8A9E8);
  static const Color sidebarBorder = Color(0x1FFFFFFF);

  // Canvas Backgrounds
  static const Color backgroundLight = Color(0xFFF6F5FC);
  static const Color backgroundDark = Color(0xFF0F0B1E);
  static const Color background = backgroundLight;

  // Cards & Surfaces
  static const Color cardSurfaceLight = Colors.white;
  static const Color cardSurfaceDark = Color(0xFF1A1433);
  static const Color cardSurface = cardSurfaceLight;

  static const Color cardBorderLight = Color(0xFFECE8F8);
  static const Color cardBorderDark = Color(0xFF2D2355);
  static const Color cardBorder = cardBorderLight;

  static const Color cardShadowLight = Color(0x0C331B79);
  static const Color cardShadowDark = Color(0x28000000);
  static const Color cardShadow = cardShadowLight;

  static const Color cardShadowHoverLight = Color(0x2248259E);
  static const Color cardShadowHoverDark = Color(0x40000000);
  static const Color cardShadowHover = cardShadowHoverLight;

  // Balance Card (Hero Purple Gradient)
  static const Color balanceGradStart = Color(0xFF5D36EA);
  static const Color balanceGradEnd = Color(0xFF7E5BF4);
  static const Color balanceBadgeBg = Color(0x33FFFFFF);
  static const Color balanceBadgeText = Color(0xFF86EFAC);

  // Income Card (Mint/Green Tint)
  static const Color incomeCardBgLight = Color(0xFFEFFCF6);
  static const Color incomeCardBgDark = Color(0xFF0F291E);
  static const Color incomeIconBgLight = Color(0xFFD1FAE5);
  static const Color incomeIconBgDark = Color(0xFF164E33);
  static const Color incomeGreen = Color(0xFF10B981);

  // Expense Card (Soft Rose Tint)
  static const Color expenseCardBgLight = Color(0xFFFFF1F2);
  static const Color expenseCardBgDark = Color(0xFF2D1217);
  static const Color expenseIconBgLight = Color(0xFFFFE4E6);
  static const Color expenseIconBgDark = Color(0xFF4C1D24);
  static const Color expenseRose = Color(0xFFF43F5E);

  // Budget Card (Soft Lavender Tint)
  static const Color budgetCardBgLight = Color(0xFFF5F3FF);
  static const Color budgetCardBgDark = Color(0xFF1E1738);
  static const Color budgetIconBgLight = Color(0xFFEDE9FE);
  static const Color budgetIconBgDark = Color(0xFF31245A);
  static const Color budgetPurple = Color(0xFF7C3AED);

  // Text Colors
  static const Color textHeadingLight = Color(0xFF1E1B4B);
  static const Color textHeadingDark = Color(0xFFF3F0FF);
  static const Color textHeading = textHeadingLight;

  static const Color textBodyLight = Color(0xFF4B5563);
  static const Color textBodyDark = Color(0xFFD1D5DB);
  static const Color textBody = textBodyLight;

  static const Color textMutedLight = Color(0xFF9CA3AF);
  static const Color textMutedDark = Color(0xFF8E88A8);
  static const Color textMuted = textMutedLight;

  // Chart Palette
  static const Color chartPurple = Color(0xFF6C4CF1);
  static const Color chartPurpleLight = Color(0xFFC7B9FA);
  static const Color chartPurpleLightDark = Color(0xFF4D3B82);

  // Helper theme-aware accessors
  static Color getBackground(bool isDark) => isDark ? backgroundDark : backgroundLight;
  static Color getCardSurface(bool isDark) => isDark ? cardSurfaceDark : cardSurfaceLight;
  static Color getCardBorder(bool isDark) => isDark ? cardBorderDark : cardBorderLight;
  static Color getCardShadow(bool isDark) => isDark ? cardShadowDark : cardShadowLight;
  static Color getCardShadowHover(bool isDark) => isDark ? cardShadowHoverDark : cardShadowHoverLight;

  static Color getTextHeading(bool isDark) => isDark ? textHeadingDark : textHeadingLight;
  static Color getTextBody(bool isDark) => isDark ? textBodyDark : textBodyLight;
  static Color getTextMuted(bool isDark) => isDark ? textMutedDark : textMutedLight;

  static Color getIncomeCardBg(bool isDark) => isDark ? incomeCardBgDark : incomeCardBgLight;
  static Color getIncomeIconBg(bool isDark) => isDark ? incomeIconBgDark : incomeIconBgLight;

  static Color getExpenseCardBg(bool isDark) => isDark ? expenseCardBgDark : expenseCardBgLight;
  static Color getExpenseIconBg(bool isDark) => isDark ? expenseIconBgDark : expenseIconBgLight;

  static Color getBudgetCardBg(bool isDark) => isDark ? budgetCardBgDark : budgetCardBgLight;
  static Color getBudgetIconBg(bool isDark) => isDark ? budgetIconBgDark : budgetIconBgLight;

  static Color getSidebarTop(bool isDark) => isDark ? sidebarTopDark : sidebarTop;
  static Color getSidebarBottom(bool isDark) => isDark ? sidebarBottomDark : sidebarBottom;

  // Aliases for dashboard widgets
  static Color cardSurfaceColor(bool isDark) => getCardSurface(isDark);
  static Color cardBorderColor(bool isDark) => getCardBorder(isDark);
  static Color cardShadowColor(bool isDark) => getCardShadow(isDark);
  static Color cardShadowHoverColor(bool isDark) => getCardShadowHover(isDark);
  static Color backgroundColor(bool isDark) => getBackground(isDark);
  static Color textHeadingColor(bool isDark) => getTextHeading(isDark);
  static Color textBodyColor(bool isDark) => getTextBody(isDark);
  static Color textMutedColor(bool isDark) => getTextMuted(isDark);
  static Color incomeCardBgColor(bool isDark) => getIncomeCardBg(isDark);
  static Color incomeIconBgColor(bool isDark) => getIncomeIconBg(isDark);
  static Color expenseCardBgColor(bool isDark) => getExpenseCardBg(isDark);
  static Color expenseIconBgColor(bool isDark) => getExpenseIconBg(isDark);
  static Color budgetCardBgColor(bool isDark) => getBudgetCardBg(isDark);
  static Color budgetIconBgColor(bool isDark) => getBudgetIconBg(isDark);
  static Color sidebarTopColor(bool isDark) => getSidebarTop(isDark);
  static Color sidebarBottomColor(bool isDark) => getSidebarBottom(isDark);
}
