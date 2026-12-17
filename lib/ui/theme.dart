import 'dart:ui';

import 'package:flutter/material.dart';

// 中国制造业/股市惯例：盈利绿、亏损红、预警橙
const Color profitGreen = Color(0xFF2E7D32);
const Color lossRed = Color(0xFFC62828);
const Color warningOrange = Color(0xFFEF6C00);
const Color primaryBlue = Color(0xFF1565C0);

Color profitColor(double v) => v > 0 ? profitGreen : (v < 0 ? lossRed : Colors.grey);

ThemeData buildAppTheme(bool dark) {
  final scheme = dark
      ? const ColorScheme.dark(
          primary: Color(0xFF8FC7FF),
          onPrimary: Color(0xFF06213D),
          secondary: Color(0xFF7FE3EA),
          surface: Color(0xFF1C2638),
          onSurface: Color(0xFFEAF2FF),
          error: Color(0xFFFF8A80),
        )
      : const ColorScheme.light(
          primary: primaryBlue,
          onPrimary: Colors.white,
          secondary: Color(0xFF0E7C86),
          surface: Colors.white,
          onSurface: Color(0xFF10233B),
          error: lossRed,
        );
  return ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: dark ? const Color(0xFF121B2C) : const Color(0xFFF2F6FF),
    textTheme: Typography.material2021().black.apply(
          bodyColor: dark ? const Color(0xFFEAF2FF) : const Color(0xFF10233B),
          displayColor: dark ? const Color(0xFFEAF2FF) : const Color(0xFF10233B),
        ),
    dividerColor: dark ? Colors.white24 : Colors.black12,
    splashFactory: InkRipple.splashFactory,
  );
}

/// 液态玻璃背景：柔和渐变底 + 多枚柔光色斑（纯 Flutter 绘制，Android/iOS 一致）。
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
            colors: [color.withOpacity(alpha), color.withOpacity(0)],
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
        ? const [Color(0xFF0A1220), Color(0xFF101A2E), Color(0xFF0A1626)]
        : const [Color(0xFFE9F2FF), Color(0xFFF3ECFF), Color(0xFFE7F7FF)];
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: bg, begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
        ),
        if (dark) ...[
          Positioned(left: -w * 0.30, top: -h * 0.18, child: _blob(const Color(0xFF2B5BFF), 0.55, w * 0.95)),
          Positioned(right: -w * 0.35, top: h * 0.06, child: _blob(const Color(0xFF8A4DFF), 0.45, w * 0.85)),
          Positioned(right: -w * 0.30, bottom: -h * 0.12, child: _blob(const Color(0xFF00C2D4), 0.32, w * 0.85)),
          Positioned(left: -w * 0.28, bottom: -h * 0.14, child: _blob(const Color(0xFFC13BFF), 0.28, w * 0.78)),
        ] else ...[
          Positioned(left: -w * 0.30, top: -h * 0.14, child: _blob(const Color(0xFF6FA8FF), 0.45, w * 0.95)),
          Positioned(right: -w * 0.35, top: h * 0.10, child: _blob(const Color(0xFFB08CFF), 0.38, w * 0.85)),
          Positioned(right: -w * 0.30, bottom: -h * 0.10, child: _blob(const Color(0xFF5FE0F0), 0.30, w * 0.85)),
          Positioned(left: -w * 0.25, bottom: -h * 0.12, child: _blob(const Color(0xFFFFB6D9), 0.24, w * 0.75)),
        ],
      ],
    );
  }
}

/// 玻璃模糊层：统一封装 BackdropFilter，供卡片/导航/弹窗复用。
class GlassBlur extends StatelessWidget {
  final Widget child;
  final double sigma;
  const GlassBlur({super.key, required this.child, this.sigma = 18});

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      child: child,
    );
  }
}
