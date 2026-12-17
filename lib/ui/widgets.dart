import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

/// 全局主题状态：true=深色，false=浅色，null=跟随系统。
class ThemeController extends InheritedWidget {
  final bool dark;
  final bool? mode; // null=跟随系统
  final ValueChanged<bool?> onModeChanged;
  const ThemeController({
    super.key,
    required this.dark,
    required this.mode,
    required this.onModeChanged,
    required super.child,
  });

  static ThemeController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemeController>()!;

  @override
  bool updateShouldNotify(ThemeController oldWidget) =>
      dark != oldWidget.dark || mode != oldWidget.mode;
}

// ==================== iOS 液态玻璃组件 ====================

/// iOS 简洁卡片：系统卡片色 + 轻模糊 + 发丝描边 + 柔和投影；
/// 自带入场淡入上移动效与按压缩放反馈。
class GlassCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final double radius;
  final Color? tint;
  final bool animate;

  const GlassCard({
    super.key,
    required this.child,
    this.margin,
    this.padding,
    this.onTap,
    this.radius = 22,
    this.tint,
    this.animate = true,
  });

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final dark = ThemeController.of(context).dark;
    final r = BorderRadius.circular(widget.radius);
    final surfaceColor = iosCardSurface(dark)
        .withValues(alpha: dark ? 0.88 : 0.86);
    final borderColor = dark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.05);

    Widget surface = ClipRRect(
      borderRadius: r,
      child: GlassBlur(
        sigma: 18,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: surfaceColor,
            border: Border.all(color: borderColor, width: 0.6),
          ),
          child: Stack(
            children: [
              if (widget.tint != null)
                Positioned.fill(
                  child: IgnorePointer(child: ColoredBox(color: widget.tint!)),
                ),
              Padding(
                padding: widget.padding ?? EdgeInsets.zero,
                child: widget.child,
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.onTap != null) {
      surface = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: surface,
      );
    }

    Widget card = AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Container(
        margin: widget.margin,
        decoration: BoxDecoration(
          borderRadius: r,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.30 : 0.05),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: surface,
      ),
    );

    if (!widget.animate) return card;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - t)),
          child: child,
        ),
      ),
      child: card,
    );
  }
}

/// iOS 填充主按钮：系统蓝纯色 + 圆角 14 + 按压缩放/变淡反馈。
class GlassButton extends StatefulWidget {
  final String text;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool expand;
  final double fontSize;

  const GlassButton({
    super.key,
    required this.text,
    this.onTap,
    this.icon,
    this.expand = false,
    this.fontSize = 13,
  });

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final dark = ThemeController.of(context).dark;
    final enabled = widget.onTap != null;
    final bg = enabled ? (dark ? iosBlueDark : iosBlue) : iosFill(dark);
    final fg = enabled
        ? Colors.white
        : iosTertiaryLabel(dark).withValues(alpha: 0.75);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: _pressed ? 0.82 : 1.0,
          duration: const Duration(milliseconds: 110),
          child: Container(
            width: widget.expand ? double.infinity : null,
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 17, color: fg),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    widget.text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: widget.fontSize,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// iOS 圆形图标按钮（返回 / 删除）：系统填充色圆形 + 点击缩放。
class GlassIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color? color;

  const GlassIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 38,
    this.color,
  });

  @override
  State<GlassIconButton> createState() => _GlassIconButtonState();
}

class _GlassIconButtonState extends State<GlassIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final dark = ThemeController.of(context).dark;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _pressed ? iosFillPressed(dark) : iosFill(dark),
          ),
          child: Icon(
            widget.icon,
            size: widget.size * 0.5,
            color: widget.color ?? Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

/// iOS 分组标题（小号加粗次要文字）。
class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 16, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
          color: onSurface.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

/// iOS 简洁指标卡片：数值变化时淡入上滑切换。
class MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final Color? color;
  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: scheme.onSurface.withValues(alpha: 0.58),
            ),
          ),
          const SizedBox(height: 5),
          ClipRect(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.35),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.centerLeft,
                children: [...previous, if (current != null) current],
              ),
              child: FittedBox(
                key: ValueKey<String>(value),
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: color ?? scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// iOS 设置列表风格的操作行：图标 + 标题 + 副标题 + 右侧箭头。
class GlassActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Color? iconColor;

  const GlassActionRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final dark = ThemeController.of(context).dark;
    final scheme = Theme.of(context).colorScheme;
    final c = iconColor ?? scheme.primary;
    return GlassCard(
      radius: 22,
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: c.withValues(alpha: dark ? 0.24 : 0.12),
              ),
              child: Icon(icon, size: 19, color: c),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.chevron_right,
              size: 15,
              color: scheme.onSurface.withValues(alpha: 0.28),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== 输入控件（标签在框上方，与框保持间距） ====================

TextStyle _labelStyle(BuildContext context) {
  final onSurface = Theme.of(context).colorScheme.onSurface;
  return TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    color: onSurface.withValues(alpha: 0.62),
  );
}

InputDecoration _glassInput(BuildContext context, {String? suffix}) {
  final dark = ThemeController.of(context).dark;
  final scheme = Theme.of(context).colorScheme;
  final radius = BorderRadius.circular(12);
  final baseBorder = OutlineInputBorder(
    borderRadius: radius,
    borderSide: BorderSide(
      color: dark
          ? Colors.white.withValues(alpha: 0.06)
          : Colors.black.withValues(alpha: 0.03),
      width: 1,
    ),
  );
  return InputDecoration(
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    filled: true,
    fillColor: iosFill(dark),
    hintStyle: TextStyle(
      fontSize: 15,
      color: scheme.onSurface.withValues(alpha: 0.35),
    ),
    suffixText: suffix,
    suffixStyle: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: scheme.onSurface.withValues(alpha: 0.5),
    ),
    enabledBorder: baseBorder,
    disabledBorder: baseBorder,
    border: baseBorder,
    focusedBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: scheme.primary, width: 1.6),
    ),
  );
}

class _LabeledBox extends StatelessWidget {
  final String label;
  final Widget field;
  const _LabeledBox(this.label, this.field);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 7),
            child: Text(label, style: _labelStyle(context)),
          ),
          field,
        ],
      ),
    );
  }
}

/// 文本输入框。
class AppTextField extends StatefulWidget {
  final String label;
  final String initial;
  final ValueChanged<String> onChanged;
  final int maxLines;

  const AppTextField({
    super.key,
    required this.label,
    required this.initial,
    required this.onChanged,
    this.maxLines = 1,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _LabeledBox(
      widget.label,
      TextField(
        controller: _c,
        maxLines: widget.maxLines,
        onChanged: widget.onChanged,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        textInputAction: widget.maxLines > 1
            ? TextInputAction.newline
            : TextInputAction.done,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: scheme.onSurface,
        ),
        cursorColor: scheme.primary,
        decoration: _glassInput(context),
      ),
    );
  }
}

/// 数字输入框：仅接受数字与小数。
class NumberField extends StatefulWidget {
  final String label;
  final String initial;
  final ValueChanged<String> onChanged;
  final String suffix;
  final bool allowNegative;

  const NumberField({
    super.key,
    required this.label,
    required this.initial,
    required this.onChanged,
    this.suffix = '',
    this.allowNegative = false,
  });

  @override
  State<NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<NumberField> {
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final re = widget.allowNegative
        ? RegExp(r'^-?\d*\.?\d*$')
        : RegExp(r'^\d*\.?\d*$');
    return _LabeledBox(
      widget.label,
      TextField(
        controller: _c,
        keyboardType: TextInputType.numberWithOptions(
          decimal: true,
          signed: widget.allowNegative,
        ),
        inputFormatters: [
          TextInputFormatter.withFunction((oldValue, newValue) {
            return re.hasMatch(newValue.text) ? newValue : oldValue;
          }),
        ],
        onChanged: widget.onChanged,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        textInputAction: TextInputAction.done,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: scheme.onSurface,
        ),
        cursorColor: scheme.primary,
        decoration: _glassInput(
          context,
          suffix: widget.suffix.isEmpty ? null : widget.suffix,
        ),
      ),
    );
  }
}

/// 玻璃下拉选择框（iOS 风格）。
class AppDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) display;
  final ValueChanged<T> onChanged;

  const AppDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.display,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final dark = ThemeController.of(context).dark;
    final scheme = Theme.of(context).colorScheme;
    return _LabeledBox(
      label,
      Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: iosFill(dark),
          border: Border.all(
            color: dark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.03),
            width: 1,
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            isDense: true,
            hint: Text(
              '请选择',
              style: TextStyle(
                fontSize: 15,
                color: scheme.onSurface.withValues(alpha: 0.35),
              ),
            ),
            icon: Icon(
              CupertinoIcons.chevron_down,
              size: 16,
              color: scheme.onSurface.withValues(alpha: 0.45),
            ),
            dropdownColor: iosCardSurface(dark),
            borderRadius: BorderRadius.circular(14),
            menuMaxHeight: 360,
            itemHeight: 50,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: scheme.onSurface,
            ),
            items: items
                .map(
                  (e) => DropdownMenuItem<T>(
                    value: e,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(display(e), overflow: TextOverflow.ellipsis),
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
      ),
    );
  }
}

// ==================== 弹窗 ====================

/// 统一表单弹窗：iOS 圆角面板 + 标题 + 可滚动内容 + 取消/保存。
class GlassDialogShell extends StatelessWidget {
  final String title;
  final Widget child;
  final String confirmText;
  final VoidCallback onConfirm;
  final String cancelText;

  const GlassDialogShell({
    super.key,
    required this.title,
    required this.child,
    required this.onConfirm,
    this.confirmText = '保存',
    this.cancelText = '取消',
  });

  @override
  Widget build(BuildContext context) {
    final dark = ThemeController.of(context).dark;
    final scheme = Theme.of(context).colorScheme;
    final maxH = MediaQuery.of(context).size.height * 0.82;
    final r = BorderRadius.circular(26);
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 480, maxHeight: maxH),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.scale(scale: 0.94 + 0.06 * t, child: child),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: r,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: dark ? 0.5 : 0.16),
                  blurRadius: 36,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: r,
              child: GlassBlur(
                sigma: 30,
                child: Container(
                  decoration: BoxDecoration(
                    color: (dark ? const Color(0xFF1C1C1E) : Colors.white)
                        .withValues(alpha: 0.96),
                    border: Border.all(
                      color: dark
                          ? Colors.white.withValues(alpha: 0.10)
                          : Colors.black.withValues(alpha: 0.05),
                      width: 0.6,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                          child: child,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 8, 16, 14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: TextButton.styleFrom(
                                foregroundColor: scheme.onSurface.withValues(
                                  alpha: 0.6,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                              child: Text(
                                cancelText,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            GlassButton(
                              text: confirmText,
                              onTap: onConfirm,
                              fontSize: 15,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// iOS 风格确认弹窗（删除、恢复等破坏性操作）：系统弹窗外观 + 缩放弹出。
Future<bool?> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = '确定',
  Color? confirmColor,
}) {
  final dark = ThemeController.of(context).dark;
  final scheme = Theme.of(context).colorScheme;
  final divider = iosSeparator(dark);
  return showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 36),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: dark ? 0.5 : 0.18),
                  blurRadius: 32,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: GlassBlur(
                sigma: 30,
                child: Container(
                  decoration: BoxDecoration(
                    color: (dark ? const Color(0xFF1C1C1E) : Colors.white)
                        .withValues(alpha: 0.97),
                    border: Border.all(
                      color: dark
                          ? Colors.white.withValues(alpha: 0.10)
                          : Colors.black.withValues(alpha: 0.04),
                      width: 0.6,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                        child: Column(
                          children: [
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                              ),
                            ),
                            if (message.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  message,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.4,
                                    color: scheme.onSurface.withValues(
                                      alpha: 0.62,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Divider(height: 0.5, thickness: 0.5, color: divider),
                      SizedBox(
                        height: 48,
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => Navigator.pop(ctx, false),
                                child: Center(
                                  child: Text(
                                    '取消',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w500,
                                      color: scheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Container(width: 0.5, height: 48, color: divider),
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => Navigator.pop(ctx, true),
                                child: Center(
                                  child: Text(
                                    confirmText,
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: confirmColor ?? scheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

// ==================== iOS 液态玻璃日期选择器 ====================

/// 底部弹出的 iOS 滚轮日期选择器（替代 Material 日历弹窗），返回毫秒时间戳。
Future<int?> showGlassDatePicker(
  BuildContext context, {
  required int initialMs,
  int firstYear = 2000,
  int lastYear = 2100,
}) async {
  final dark = ThemeController.of(context).dark;
  final scheme = Theme.of(context).colorScheme;
  final now = DateTime.now();
  final raw = DateTime.fromMillisecondsSinceEpoch(
    initialMs <= 0 ? now.millisecondsSinceEpoch : initialMs,
  );
  final first = DateTime(firstYear);
  final last = DateTime(lastYear, 12, 31, 23, 59, 59);
  final safeInitial = raw.isBefore(first)
      ? first
      : (raw.isAfter(last) ? last : raw);
  DateTime picked = DateTime(
    safeInitial.year,
    safeInitial.month,
    safeInitial.day,
  );

  final result = await showCupertinoModalPopup<int>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: dark ? 0.5 : 0.26),
    builder: (ctx) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            color: iosCardSurface(dark),
            border: Border(
              top: BorderSide(color: iosSeparator(dark), width: 0.5),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  width: 38,
                  height: 5,
                  decoration: BoxDecoration(
                    color: scheme.onSurface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(ctx),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Text(
                              '取消',
                              style: TextStyle(
                                fontSize: 16,
                                color: scheme.primary.withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        '选择日期',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () =>
                              Navigator.pop(ctx, picked.millisecondsSinceEpoch),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Text(
                              '完成',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 216,
                  child: CupertinoTheme(
                    data: CupertinoThemeData(
                      brightness: dark ? Brightness.dark : Brightness.light,
                      primaryColor: scheme.primary,
                      textTheme: CupertinoTextThemeData(
                        dateTimePickerTextStyle: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.date,
                      initialDateTime: safeInitial,
                      minimumDate: first,
                      maximumDate: last,
                      backgroundColor: Colors.transparent,
                      onDateTimeChanged: (d) {
                        picked = DateTime(d.year, d.month, d.day);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      );
    },
  );
  return result;
}

// ==================== iOS 分段控件 ====================

/// iOS 分段控件（UISegmentedControl）：灰色胶囊轨道 + 滑块滑动动画。
class IosSegmentedControl extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  const IosSegmentedControl({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final dark = ThemeController.of(context).dark;
    final label = iosLabel(dark);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF2C2C2E) : const Color(0x1F767680),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                alignment: Alignment(
                  labels.length <= 1 ? 0 : -1 + 2 * index / (labels.length - 1),
                  0,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1 / labels.length,
                  heightFactor: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: dark ? const Color(0xFF636366) : Colors.white,
                      borderRadius: BorderRadius.circular(8.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: dark ? 0.0 : 0.12,
                          ),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 1,
                          offset: const Offset(0, 0.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: index == i
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: index == i
                              ? label
                              : label.withValues(alpha: dark ? 0.7 : 0.62),
                        ),
                        child: Text(labels[i], textAlign: TextAlign.center),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ==================== 通用工具 ====================

String fmtMoney(double v) {
  final neg = v < 0;
  final fixed = v.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final intStr = parts[0];
  final buf = StringBuffer();
  for (var i = 0; i < intStr.length; i++) {
    if (i > 0 && (intStr.length - i) % 3 == 0) buf.write(',');
    buf.write(intStr[i]);
  }
  return '${neg ? '-' : ''}¥${buf.toString()}.${parts[1]}';
}

String fmtInt(int v) {
  final s = v.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return '${v < 0 ? '-' : ''}$buf';
}

// ==================== 日期工具 ====================

String fmtDate(int ms) {
  if (ms <= 0) return '';
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

int parseDate(String s) {
  if (s.trim().isEmpty) return 0;
  try {
    final d = DateTime.parse(s.trim());
    return DateTime(d.year, d.month, d.day).millisecondsSinceEpoch;
  } catch (_) {
    return 0;
  }
}

String monthKeyOf(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${d.year}-${d.month.toString().padLeft(2, '0')}';
}

int dayStart(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return DateTime(d.year, d.month, d.day).millisecondsSinceEpoch;
}

int monthStart(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return DateTime(d.year, d.month, 1).millisecondsSinceEpoch;
}

int addDays(int ms, int n) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return DateTime(d.year, d.month, d.day + n).millisecondsSinceEpoch;
}

int addMonths(int ms, int n) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return DateTime(d.year, d.month + n, 1).millisecondsSinceEpoch;
}

class EmptyHint extends StatelessWidget {
  final String text;
  const EmptyHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: onSurface.withValues(alpha: 0.45),
          ),
        ),
      ),
    );
  }
}
