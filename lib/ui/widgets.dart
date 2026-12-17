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
  bool updateShouldNotify(ThemeController oldWidget) => dark != oldWidget.dark || mode != oldWidget.mode;
}

// ==================== 液态玻璃组件 ====================

/// 玻璃卡片：半透明渐变、模糊背景、高光描边、柔和阴影、大圆角。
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
    this.radius = 22,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final dark = ThemeController.of(context).dark;
    Widget content = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: GlassBlur(
        sigma: 16,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? [tint ?? const Color(0xCC223048), tint ?? const Color(0x88101728)]
                  : [tint ?? const Color(0xE6FFFFFF), tint ?? const Color(0xB8FFFFFF)],
            ),
            border: Border.all(
              color: dark ? Colors.white.withOpacity(0.18) : Colors.white.withOpacity(0.85),
              width: 1,
            ),
          ),
          child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
        ),
      ),
    );
    if (onTap != null) {
      content = InkWell(onTap: onTap, borderRadius: BorderRadius.circular(radius), child: content);
      content = Material(color: Colors.transparent, child: content);
    }
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(dark ? 0.35 : 0.10),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: content,
    );
  }
}

/// 胶囊玻璃按钮（蓝色渐变 + 高光描边）。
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
    final radius = BorderRadius.circular(50);
    final content = Container(
      width: expand ? double.infinity : null,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          colors: dark
              ? [const Color(0x807FC4FF), const Color(0x504A9BFF)]
              : [const Color(0xE61565C0), const Color(0xCC0D47A1)],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.55), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
    return GestureDetector(
      onTap: onTap,
      child: Opacity(opacity: onTap == null ? 0.5 : 1, child: content),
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dark ? Colors.white.withOpacity(0.12) : Colors.white.withOpacity(0.6),
            border: Border.all(color: dark ? Colors.white24 : Colors.white, width: 1),
          ),
          child: Icon(icon, size: size * 0.56, color: color ?? (dark ? Colors.white : const Color(0xFF10233B))),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final Color? color;
  const MetricCard({super.key, required this.title, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    final dark = ThemeController.of(context).dark;
    return GlassCard(
      padding: const EdgeInsets.all(12),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 12, color: (dark ? Colors.white : const Color(0xFF10233B)).withOpacity(0.65))),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color ?? (dark ? Colors.white : const Color(0xFF10233B)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== 输入控件（标签在框上方，与框保持 6px 间距） ====================

TextStyle _labelStyle(BuildContext context) => TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.75),
    );

InputDecoration _glassInput(BuildContext context, {String? suffix}) {
  final dark = ThemeController.of(context).dark;
  return InputDecoration(
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    filled: true,
    fillColor: dark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.55),
    suffixText: suffix,
    suffixStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 12),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: dark ? Colors.white.withOpacity(0.22) : const Color(0xFF607A94).withOpacity(0.35),
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.6),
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
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(left: 4, bottom: 6), child: Text(label, style: _labelStyle(context))),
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
    return _LabeledBox(
      widget.label,
      TextField(
        controller: _c,
        maxLines: widget.maxLines,
        onChanged: widget.onChanged,
        style: const TextStyle(fontSize: 14),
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
    final re = widget.allowNegative ? RegExp(r'^-?\d*\.?\d*$') : RegExp(r'^\d*\.?\d*$');
    return _LabeledBox(
      widget.label,
      TextField(
        controller: _c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: false),
        inputFormatters: [
          TextInputFormatter.withFunction((oldValue, newValue) {
            return re.hasMatch(newValue.text) ? newValue : oldValue;
          }),
        ],
        onChanged: widget.onChanged,
        style: const TextStyle(fontSize: 14),
        decoration: _glassInput(context, suffix: widget.suffix.isEmpty ? null : widget.suffix),
      ),
    );
  }
}

/// 玻璃下拉选择框。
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
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: dark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.55),
          border: Border.all(
            color: dark ? Colors.white.withOpacity(0.22) : const Color(0xFF607A94).withOpacity(0.35),
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            icon: Icon(Icons.expand_more, color: scheme.onSurface.withOpacity(0.7)),
            dropdownColor: dark ? const Color(0xFF1C2638) : Colors.white,
            style: TextStyle(fontSize: 14, color: scheme.onSurface),
            items: items
                .map((e) => DropdownMenuItem<T>(value: e, child: Text(display(e), overflow: TextOverflow.ellipsis)))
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
    final maxH = MediaQuery.of(context).size.height * 0.82;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 460, maxHeight: maxH),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? [const Color(0xF01F2B40), const Color(0xF0131C2C)]
                  : [const Color(0xFAFFFFFF), const Color(0xF0EEF4FF)],
            ),
            border: Border.all(color: dark ? Colors.white.withOpacity(0.22) : Colors.white, width: 1.2),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 30, offset: const Offset(0, 12))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: child,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(cancelText, style: const TextStyle(color: Colors.grey)),
                    ),
                    const SizedBox(width: 4),
                    GlassButton(text: confirmText, onTap: onConfirm, fontSize: 14),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 轻提示风格的确认对话框（用于删除、恢复等破坏性操作）。
Future<bool?> showConfirmDialog(BuildContext context, {required String title, required String message, String confirmText = '确定', Color? confirmColor}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: ThemeController.of(ctx).dark ? const Color(0xFF1C2638) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      content: Text(message, style: const TextStyle(fontSize: 13)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消', style: TextStyle(color: Colors.grey))),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmText, style: TextStyle(color: confirmColor ?? lossRed, fontWeight: FontWeight.bold)),
        ),
      ],
    ),
  );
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
  return '${neg ? '-' : ''}¥$buf.${parts[1]}';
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(text, style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
      ),
    );
  }
}
