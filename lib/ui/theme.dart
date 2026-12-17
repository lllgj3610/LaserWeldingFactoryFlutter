import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

// ==================== iOS 系统调色板（遵循 Human Interface Guidelines） ====================
// 盈利/亏损沿用中国工厂记账习惯：盈利绿、亏损红、预警橙。
const Color profitGreen = Color(0xFF1E9E4A);
const Color lossRed = Color(0xFFFF3B30);
const Color warningOrange = Color(0xFFFF9500);
const Color primaryBlue = Color(0xFF007AFF);

const Color iosBlue = Color(0xFF007AFF); // systemBlue（浅色）
const Color iosBlueDark = Color(0xFF0A84FF); // systemBlue（深色）
const Color iosGray = Color(0xFF8E8E93); // systemGray
const Color iosGray2 = Color(0xFFAEAEB2);
const Color iosGray3 = Color(0xFFC7C7CC);
const Color iosGray4 = Color(0xFFD1D1D6);
const Color iosGray5 = Color(0xFFE5E5EA);
const Color iosGray6 = Color(0xFFF2F2F7); // systemGroupedBackground（浅色）

Color profitColor(double v) =>
    v > 0 ? profitGreen : (v < 0 ? lossRed : iosGray);

/// iOS 语义色：标签 / 分组背景 / 卡片 / 输入填充。所有组件统一从这里取色。
Color iosLabel(bool dark) =>
    dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
Color iosSecondaryLabel(bool dark) =>
    dark ? const Color(0x99EBEBF5) : const Color(0x993C3C43);
Color iosTertiaryLabel(bool dark) =>
    dark ? const Color(0x4DEBEBF5) : const Color(0x4D3C3C43);
Color iosSeparator(bool dark) =>
    dark ? const Color(0xFF38383A) : const Color(0xFFC6C6C8);
Color iosGroupedBackground(bool dark) =>
    dark ? const Color(0xFF000000) : iosGray6;
Color iosCardSurface(bool dark) =>
    dark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF);
Color iosFill(bool dark) => dark ? const Color(0xFF2C2C2E) : iosGray6;
Color iosFillPressed(bool dark) => dark ? const Color(0xFF3A3A3C) : iosGray5;

ThemeData buildAppTheme(bool dark) {
  final scheme = dark
      ? const ColorScheme.dark(
          primary: iosBlueDark,
          onPrimary: Colors.white,
          secondary: iosBlueDark,
          onSecondary: Colors.white,
          surface: Color(0xFF1C1C1E),
          onSurface: Color(0xFFFFFFFF),
          error: Color(0xFFFF453A),
          onError: Colors.white,
          outline: Color(0xFF38383A),
        )
      : const ColorScheme.light(
          primary: iosBlue,
          onPrimary: Colors.white,
          secondary: iosBlue,
          onSecondary: Colors.white,
          surface: Color(0xFFFFFFFF),
          onSurface: Color(0xFF000000),
          error: lossRed,
          onError: Colors.white,
          outline: Color(0xFFC6C6C8),
        );

  final label = iosLabel(dark);
  final base = Typography.material2021(platform: TargetPlatform.iOS).black
      .apply(bodyColor: label, displayColor: label);
  final textTheme = base.copyWith(
    headlineLarge: base.headlineLarge?.copyWith(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.6,
      height: 1.15,
    ),
    headlineMedium: base.headlineMedium?.copyWith(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      height: 1.15,
    ),
    headlineSmall: base.headlineSmall?.copyWith(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      height: 1.2,
    ),
    titleLarge: base.titleLarge?.copyWith(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.25,
    ),
    titleMedium: base.titleMedium?.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.15,
    ),
    titleSmall: base.titleSmall?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: base.bodyLarge?.copyWith(fontSize: 15, height: 1.35),
    bodyMedium: base.bodyMedium?.copyWith(fontSize: 14, height: 1.35),
    bodySmall: base.bodySmall?.copyWith(fontSize: 12, height: 1.3),
    labelLarge: base.labelLarge?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: base.labelMedium?.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
    labelSmall: base.labelSmall?.copyWith(
      fontSize: 10.5,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: iosGroupedBackground(dark),
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    dividerColor: iosSeparator(dark),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    splashColor: Colors.transparent,
    hoverColor: Colors.transparent,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: scheme.primary,
      selectionColor: scheme.primary.withValues(alpha: 0.24),
      selectionHandleColor: scheme.primary,
    ),
    iconTheme: IconThemeData(color: label),
    // 所有平台统一使用 iOS 风格的横向推入页面转场
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      },
    ),
    // iOS 分段控件（UISegmentedControl）风格胶囊标签
    chipTheme: ChipThemeData(
      backgroundColor: dark
          ? Colors.white.withValues(alpha: 0.12)
          : const Color(0x1F767680),
      selectedColor: dark ? const Color(0xFF636366) : Colors.white,
      disabledColor: iosFill(dark),
      checkmarkColor: scheme.primary,
      showCheckmark: false,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: iosLabel(dark).withValues(alpha: dark ? 0.85 : 0.78),
      ),
      secondaryLabelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: label,
      ),
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black.withValues(alpha: dark ? 0.2 : 0.10),
      elevation: dark ? 0 : 1,
      pressElevation: 0,
      brightness: dark ? Brightness.dark : Brightness.light,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        shape: const StadiumBorder(),
        splashFactory: NoSplash.splashFactory,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      barrierColor: Colors.black.withValues(alpha: dark ? 0.5 : 0.24),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      modalBackgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    cupertinoOverrideTheme: CupertinoThemeData(
      brightness: dark ? Brightness.dark : Brightness.light,
      primaryColor: scheme.primary,
      scaffoldBackgroundColor: iosGroupedBackground(dark),
      barBackgroundColor: iosCardSurface(dark),
    ),
  );
}

/// 应用背景：干净的 iOS 系统分组背景（浅色 #F2F2F7 系 / 深色纯黑系），
/// 不再使用彩色光斑，保持界面简洁、原生。
class GlassBackdrop extends StatelessWidget {
  final bool dark;
  const GlassBackdrop({super.key, required this.dark});

  @override
  Widget build(BuildContext context) {
    final List<Color> bg = dark
        ? const [Color(0xFF0A0A0C), Color(0xFF000000), Color(0xFF0A0A0C)]
        : const [Color(0xFFF7F7FA), Color(0xFFF2F2F7), Color(0xFFEEEEF3)];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: bg,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }
}

/// 模糊层：统一封装 BackdropFilter，供卡片/导航/弹窗复用。
class GlassBlur extends StatelessWidget {
  final Widget child;
  final double sigma;
  const GlassBlur({super.key, required this.child, this.sigma = 20});

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      child: child,
    );
  }
}
