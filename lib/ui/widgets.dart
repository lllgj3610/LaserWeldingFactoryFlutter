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

/// 玻璃卡片：强模糊 + 半透明渐变 + 镜面高光描边 + 柔和投影 + iOS 大圆角。
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final double radius;
  final Color? tint;

  const GlassCard({
    super.key,
    required this.child,
    this.margin,
    this.padding,
    this.onTap,
    this.radius = 26,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final dark = ThemeController.of(context).dark;
    final r = BorderRadius.circular(radius);
    final List<Color> baseColors = dark
        ? const [Color(0xB31A202C), Color(0x9910141E)]
        : const [Color(0xE6FFFFFF), Color(0xA6FFFFFF)];
    final borderColor = dark
        ? Colors.white.withValues(alpha: 0.16)
        : Colors.white.withValues(alpha: 0.92);

    Widget surface = ClipRRect(
      borderRadius: r,
      child: GlassBlur(
        sigma: 24,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: baseColors,
            ),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Stack(
            children: [
              if (tint != null)
                Positioned.fill(
                  child: IgnorePointer(child: ColoredBox(color: tint!)),
                ),
              // 顶部镜面高光（液态玻璃的上缘反光）
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 1.2,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: dark ? 0.42 : 0.95),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(padding: padding ?? EdgeInsets.zero, child: child),
            ],
          ),
        ),
      ),
    );
    if (onTap != null) {
      surface = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: surface,
      );
    }
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.40 : 0.08),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: surface,
    );
  }
}

/// iOS 胶囊主按钮（系统蓝渐变 + 顶部高光 + 细白描边）。
class GlassButton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final dark = ThemeController.of(context).dark;
    final radius = BorderRadius.circular(999);
    final enabled = onTap != null;
    final content = Container(
      width: expand ? double.infinity : null,
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: enabled
              ? (dark
                    ? [const Color(0xFF3D9BFF), const Color(0xFF0A6CFF)]
                    : [const Color(0xFF2E9BFF), const Color(0xFF0066E6)])
              : [
                  Colors.grey.withValues(alpha: 0.45),
                  Colors.grey.withValues(alpha: 0.35),
                ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.35),
          width: 0.8,
        ),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: const Color(0xFF007AFF)
                      .withValues(alpha: dark ? 0.35 : 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [
            Colors.white.withValues(alpha: 0.18),
            Colors.white.withValues(alpha: 0.0),
          ],
        ),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 17, color: Colors.white),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: content,
    );
  }
}

/// 玻璃圆形图标按钮（返回键 / 删除）。
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color? color;

  const GlassIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 36,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final dark = ThemeController.of(context).dark;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: dark
                ? [
                    Colors.white.withValues(alpha: 0.16),
                    Colors.white.withValues(alpha: 0.06),
                  ]
                : [
                    Colors.white.withValues(alpha: 0.90),
                    Colors.white.withValues(alpha: 0.55),
                  ],
          ),
          border: Border.all(
            color: dark ? Colors.white.withValues(alpha: 0.18) : Colors.white,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.25 : 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: size * 0.5,
          color: color ?? (dark ? Colors.white : const Color(0xFF1C1C1E)),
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

/// iOS 风格指标卡片。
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
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: scheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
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
  final radius = BorderRadius.circular(16);
  final enabledBorder = OutlineInputBorder(
    borderRadius: radius,
    borderSide: BorderSide(
      color: dark
          ? Colors.white.withValues(alpha: 0.12)
          : Colors.white.withValues(alpha: 0.95),
      width: 1,
    ),
  );
  return InputDecoration(
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
    filled: true,
    fillColor: dark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.72),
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
    enabledBorder: enabledBorder,
    disabledBorder: enabledBorder,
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
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: dark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.72),
          border: Border.all(
            color: dark
                ? Colors.white.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0.95),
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
            dropdownColor: dark ? const Color(0xFF1C2230) : Colors.white,
            borderRadius: BorderRadius.circular(20),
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

/// 统一玻璃弹窗：标题 + 可滚动内容 + 取消/保存按钮。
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
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 480, maxHeight: maxH),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.5 : 0.18),
                blurRadius: 40,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(34),
            child: GlassBlur(
              sigma: 30,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: dark
                        ? [const Color(0xEB1E2432), const Color(0xE6141924)]
                        : [const Color(0xF5FFFFFF), const Color(0xEBF1F5FF)],
                  ),
                  border: Border.all(
                    color: dark
                        ? Colors.white.withValues(alpha: 0.18)
                        : Colors.white,
                    width: 1.1,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 20, 22, 8),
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
                      padding: const EdgeInsets.fromLTRB(14, 6, 16, 14),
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
    );
  }
}

/// iOS 风格确认弹窗（删除、恢复等破坏性操作）：玻璃材质 + 双按钮。
Future<bool?> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = '确定',
  Color? confirmColor,
}) {
  final dark = ThemeController.of(context).dark;
  final scheme = Theme.of(context).colorScheme;
  final divider = scheme.onSurface.withValues(alpha: 0.12);
  return showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 34),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: GlassBlur(
            sigma: 30,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: dark
                      ? [const Color(0xEB222838), const Color(0xE6161B26)]
                      : [const Color(0xF7FFFFFF), const Color(0xEEF2F6FF)],
                ),
                border: Border.all(
                  color: dark
                      ? Colors.white.withValues(alpha: 0.18)
                      : Colors.white,
                  width: 1.1,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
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
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              message,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: scheme.onSurface.withValues(alpha: 0.65),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Divider(height: 0.6, thickness: 0.6, color: divider),
                  SizedBox(
                    height: 50,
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
                        Container(width: 0.6, height: 50, color: divider),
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
            borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: dark
                  ? [const Color(0xF21E2432), const Color(0xF2141924)]
                  : [const Color(0xFAFFFFFF), const Color(0xF6F1F5FF)],
            ),
            border: Border(
              top: BorderSide(
                color: dark
                    ? Colors.white.withValues(alpha: 0.18)
                    : Colors.white,
                width: 1,
              ),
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
