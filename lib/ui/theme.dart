import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

// iOS 系统色（中国制造业/股市惯例：盈利绿、亏损红、预警橙，兼顾浅色/深色可读性）
const Color profitGreen = Color(0xFF1E9E4A);
const Color lossRed = Color(0xFFFF3B30);
const Color warningOrange = Color(0xFFFF9500);
const Color primaryBlue = Color(0xFF007AFF);

const Color iosBlue = Color(0xFF007AFF);
const Color iosBlueDark = Color(0xFF0A84FF);
const Color iosTeal = Color(0xFF32ADE6);
const Color iosPurple = Color(0xFFAF52DE);
const Color iosPink = Color(0xFFFF2D92);

Color profitColor(double v) =>
    v > 0 ? profitGreen : (v < 0 ? lossRed : const Color(0xFF8E8E93));

ThemeData buildAppTheme(bool dark) {
  final scheme = dark
      ? const ColorScheme.dark(
          primary: iosBlueDark,
          onPrimary: Colors.white,
          secondary: Color(0xFF64D2FF),
          onSecondary: Color(0xFF001A2C),
          surface: Color(0xFF161A22),
          onSurface: Color(0xFFF2F5FA),
          error: Color(0xFFFF453A),
          onError: Colors.white,
          outline: Color(0xFF48484A),
        )
      : const ColorScheme.light(
          primary: iosBlue,
          onPrimary: Colors.white,
          secondary: Color(0xFF30B0C7),
          onSecondary: Colors.white,
          surface: Colors.white,
          onSurface: Color(0xFF1C1C1E),
          error: lossRed,
          onError: Colors.white,
          outline: Color(0xFF8E8E93),
        );

  final label = dark ? const Color(0xFFF2F5FA) : const Color(0xFF1C1C1E);
  final base = Typography.material2021().black.apply(
    bodyColor: label,
    displayColor: label,
  );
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
    canvasColor: dark ? const Color(0xFF12161F) : const Color(0xFFF7F9FF),
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    dividerColor: dark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.07),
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
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      },
    ),
    chipTheme: ChipThemeData(
      backgroundColor: dark
          ? Colors.white.withValues(alpha: 0.08)
          : Colors.white.withValues(alpha: 0.58),
      selectedColor: scheme.primary.withValues(alpha: dark ? 0.28 : 0.14),
      disabledColor: Colors.white.withValues(alpha: 0.05),
      checkmarkColor: scheme.primary,
      showCheckmark: false,
      side: BorderSide(
        color: dark
            ? Colors.white.withValues(alpha: 0.14)
            : Colors.white.withValues(alpha: 0.95),
        width: 1,
      ),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: label.withValues(alpha: 0.88),
      ),
      secondaryLabelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: scheme.primary,
      ),
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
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
      barrierColor: Colors.black.withValues(alpha: dark ? 0.45 : 0.26),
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
    ),
  );
}

/// 液态玻璃背景：柔和的 iOS 风格渐变底 + 多枚环境光斑（纯 Flutter 绘制，Android/iOS 一致）。
class GlassBackdrop extends StatelessWidget {
  final bool dark;
  const GlassBackdrop({super.key, required this.dark});

  Widget _blob(Color color, double alpha, double size) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: alpha),
              color.withValues(alpha: 0),
            ],
            stops: const [0.0, 1.0],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    final List<Color> bg = dark
        ? const [Color(0xFF05070D), Color(0xFF0B1220), Color(0xFF0F1522)]
        : const [Color(0xFFF2F7FF), Color(0xFFEEF1FF), Color(0xFFF8F3FF)];
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: bg,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        if (dark) ...[
          Positioned(
            left: -w * 0.32,
            top: -h * 0.20,
            child: _blob(iosBlueDark, 0.50, w * 1.0),
          ),
          Positioned(
            right: -w * 0.38,
            top: h * 0.04,
            child: _blob(iosPurple, 0.34, w * 0.90),
          ),
          Positioned(
            right: -w * 0.30,
            bottom: -h * 0.16,
            child: _blob(iosTeal, 0.22, w * 0.88),
          ),
          Positioned(
            left: -w * 0.28,
            bottom: -h * 0.16,
            child: _blob(iosPink, 0.14, w * 0.78),
          ),
        ] else ...[
          Positioned(
            left: -w * 0.32,
            top: -h * 0.18,
            child: _blob(const Color(0xFF6FA8FF), 0.38, w * 1.0),
          ),
          Positioned(
            right: -w * 0.36,
            top: h * 0.08,
            child: _blob(const Color(0xFFB39CFF), 0.32, w * 0.90),
          ),
          Positioned(
            right: -w * 0.30,
            bottom: -h * 0.14,
            child: _blob(const Color(0xFF5FE0F0), 0.26, w * 0.86),
          ),
          Positioned(
            left: -w * 0.26,
            bottom: -h * 0.14,
            child: _blob(const Color(0xFFFFB7D9), 0.22, w * 0.76),
          ),
        ],
      ],
    );
  }
}

/// 玻璃模糊层：统一封装 BackdropFilter，供卡片/导航/弹窗复用。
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
