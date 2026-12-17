import 'package:flutter/material.dart';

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
    final systemDark = MediaQuery.of(context).platformBrightness == Brightness.dark;
    final dark = darkMode ?? systemDark;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return MaterialApp(
          title: '激光焊接工厂经营助手',
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: messengerKey,
          theme: buildAppTheme(dark),
          home: ThemeController(
            dark: dark,
            mode: darkMode,
            onModeChanged: (v) => setState(() => darkMode = v),
            child: AppShell(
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
    ['home', '首页', Icons.home_rounded],
    ['profit', '利润', Icons.calculate_rounded],
    ['order', '订单', Icons.receipt_long_rounded],
    ['finance', '财务', Icons.account_balance_wallet_rounded],
    ['mine', '我的', Icons.person_rounded],
  ];

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    Widget body;
    if (s.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (subRoute != null) {
      body = _SubScreen(route: subRoute!, state: s, onBack: () => setState(() => subRoute = null));
    } else {
      body = Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: tab,
              children: [
                HomeScreen(state: s, onNavigate: (r) => setState(() => subRoute = r)),
                ProfitScreen(state: s),
                OrderScreen(state: s),
                FinanceScreen(state: s),
                MineScreen(state: s, onNavigate: (r) => setState(() => subRoute = r)),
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
    }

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

  const _GlassBottomBar({required this.index, required this.items, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final dark = ThemeController.of(context).dark;
    final primary = Theme.of(context).colorScheme.primary;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      child: GlassCard(
        radius: 28,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => onSelect(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          items[i][2] as IconData,
                          size: 24,
                          color: index == i ? primary : onSurface.withOpacity(dark ? 0.7 : 0.55),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          items[i][1] as String,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: index == i ? FontWeight.bold : FontWeight.normal,
                            color: index == i ? primary : onSurface.withOpacity(dark ? 0.7 : 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SubScreen extends StatelessWidget {
  final String route;
  final AppState state;
  final VoidCallback onBack;

  const _SubScreen({required this.route, required this.state, required this.onBack});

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
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: [
              GlassIconButton(icon: Icons.arrow_back_rounded, onTap: onBack, size: 42),
              const SizedBox(width: 12),
              Text(_title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        Expanded(child: _page()),
      ],
    );
  }
}
