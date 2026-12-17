import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'state/app_state.dart';
import 'ui/screens/customer_screen.dart';
import 'ui/screens/device_screen.dart';
import 'ui/screens/employee_screen.dart';
import 'ui/screens/finance_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/mine_screen.dart';
import 'ui/screens/order_screen.dart';
import 'ui/screens/profit_screen.dart';
import 'ui/screens/report_screen.dart';
import 'ui/theme.dart';
import 'ui/widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LaserApp());
}

class LaserApp extends StatefulWidget {
  const LaserApp({super.key});

  @override
  State<LaserApp> createState() => _LaserAppState();
}

class _LaserAppState extends State<LaserApp> {
  final AppState state = AppState();
  bool? darkMode; // null = 跟随系统

  @override
  void initState() {
    super.initState();
    state.init();
  }

  @override
  Widget build(BuildContext context) {
    final systemDark =
        MediaQuery.of(context).platformBrightness == Brightness.dark;
    final dark = darkMode ?? systemDark;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        // ThemeController 必须位于 MaterialApp 之上：
        // 弹窗（showDialog / 日期选择）挂在 Navigator 的 Overlay 下，不在 home 内，
        // 若 ThemeController 只包在 home 里，弹窗内 ThemeController.of(context) 会取到 null。
        return ThemeController(
          dark: dark,
          mode: darkMode,
          onModeChanged: (v) => setState(() => darkMode = v),
          child: MaterialApp(
            title: '激光焊接工厂经营助手',
            debugShowCheckedModeBanner: false,
            locale: const Locale('zh', 'CN'),
            supportedLocales: const [Locale('zh', 'CN')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            scaffoldMessengerKey: messengerKey,
            theme: buildAppTheme(dark),
            themeAnimationDuration: const Duration(milliseconds: 280),
            themeAnimationCurve: Curves.easeOutCubic,
            home: AppShell(
              state: state,
              dark: dark,
              darkMode: darkMode,
              onDarkModeChange: (v) => setState(() => darkMode = v),
            ),
          ),
        );
      },
    );
  }
}

class AppShell extends StatefulWidget {
  final AppState state;
  final bool dark;
  final bool? darkMode;
  final ValueChanged<bool?> onDarkModeChange;

  const AppShell({
    super.key,
    required this.state,
    required this.dark,
    required this.darkMode,
    required this.onDarkModeChange,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int tab = 0;
  String? subRoute;

  static const _tabs = [
    ['home', '首页', CupertinoIcons.house_fill],
    ['profit', '利润', CupertinoIcons.chart_pie_fill],
    ['order', '订单', CupertinoIcons.doc_text_fill],
    ['finance', '财务', CupertinoIcons.creditcard_fill],
    ['mine', '我的', CupertinoIcons.person_crop_circle_fill],
  ];

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final pages = <Widget>[
      HomeScreen(state: s, onNavigate: (r) => setState(() => subRoute = r)),
      ProfitScreen(state: s),
      OrderScreen(state: s),
      FinanceScreen(state: s),
      MineScreen(state: s, onNavigate: (r) => setState(() => subRoute = r)),
    ];

    // 五个主页面常驻（保留输入/滚动状态），切换时淡入淡出 + 轻微上移；
    // 隐藏页不响应点击、暂停动画。
    final tabsBody = Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              for (var i = 0; i < pages.length; i++)
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: tab != i,
                    child: TickerMode(
                      enabled: tab == i,
                      child: AnimatedOpacity(
                        opacity: tab == i ? 1 : 0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        child: AnimatedSlide(
                          offset: tab == i
                              ? Offset.zero
                              : const Offset(0, 0.012),
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                          child: pages[i],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        _GlassBottomBar(
          index: tab,
          items: _tabs,
          onSelect: (i) => setState(() => tab = i),
        ),
      ],
    );

    final body = Stack(
      children: [
        Positioned.fill(
          child: s.loading
              ? const Center(child: CircularProgressIndicator())
              : IgnorePointer(
                  ignoring: subRoute != null,
                  child: AnimatedOpacity(
                    opacity: subRoute == null ? 1 : 0,
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOut,
                    child: AnimatedSlide(
                      offset: subRoute == null
                          ? Offset.zero
                          : const Offset(-0.08, 0),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      child: tabsBody,
                    ),
                  ),
                ),
        ),
        // 二级页面：iOS 风格右侧推入 + 淡入
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.12, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: subRoute == null
                ? const SizedBox.shrink(key: ValueKey('tabs'))
                : KeyedSubtree(
                    key: ValueKey(subRoute),
                    child: _SubScreen(
                      route: subRoute!,
                      state: s,
                      onBack: () => setState(() => subRoute = null),
                    ),
                  ),
          ),
        ),
      ],
    );

    // 必须提供 Material/Scaffold 祖先：
    // 1) 没有 Material 时，Text 会继承 WidgetsApp 的兜底错误样式（红色等宽字体 + 黄色双下划线）；
    // 2) Scaffold 还负责 SnackBar 显示与键盘弹出时的布局避让。
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(child: GlassBackdrop(dark: widget.dark)),
          SafeArea(child: body),
        ],
      ),
    );
  }
}

class _GlassBottomBar extends StatelessWidget {
  final int index;
  final List<List<Object>> items;
  final ValueChanged<int> onSelect;

  const _GlassBottomBar({
    required this.index,
    required this.items,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final dark = ThemeController.of(context).dark;
    return ClipRect(
      child: GlassBlur(
        sigma: 25,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: (dark ? const Color(0xFF1C1C1E) : Colors.white).withValues(
              alpha: 0.88,
            ),
            border: Border(
              top: BorderSide(color: iosSeparator(dark), width: 0.5),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  _TabBarItem(
                    icon: items[i][2] as IconData,
                    label: items[i][1] as String,
                    selected: index == i,
                    onTap: () => onSelect(i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// iOS 原生标签栏单项：选中时图标弹跳缩放 + 颜色渐变过渡。
class _TabBarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabBarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_TabBarItem> createState() => _TabBarItemState();
}

class _TabBarItemState extends State<_TabBarItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.84), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.84, end: 1.12), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1.12, end: 1.0), weight: 35),
    ]).animate(CurvedAnimation(parent: _c, curve: Curves.easeOut));
    if (widget.selected) _c.value = 1;
  }

  @override
  void didUpdateWidget(covariant _TabBarItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final color = widget.selected ? primary : iosGray;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: _scale,
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: color),
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  builder: (context, c, _) =>
                      Icon(widget.icon, size: 24, color: c ?? color),
                ),
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: widget.selected
                      ? FontWeight.w600
                      : FontWeight.w500,
                  color: color,
                ),
                child: Text(widget.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubScreen extends StatelessWidget {
  final String route;
  final AppState state;
  final VoidCallback onBack;

  const _SubScreen({
    required this.route,
    required this.state,
    required this.onBack,
  });

  String get _title {
    switch (route) {
      case 'customer':
        return '客户管理';
      case 'employee':
        return '员工管理';
      case 'device':
        return '设备管理';
      case 'report':
        return '经营报表';
      case 'settings':
        return '系统设置';
      default:
        return '返回';
    }
  }

  Widget _page() {
    switch (route) {
      case 'customer':
        return CustomerScreen(state: state);
      case 'employee':
        return EmployeeScreen(state: state);
      case 'device':
        return DeviceScreen(state: state);
      case 'report':
        return ReportScreen(state: state);
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 16, 4),
          child: Row(
            children: [
              GlassIconButton(
                icon: CupertinoIcons.chevron_back,
                onTap: onBack,
                size: 40,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _title,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontSize: 22),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _page()),
      ],
    );
  }
}
