import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

class HomeScreen extends StatefulWidget {
  final AppState state;
  final ValueChanged<String> onNavigate;

  const HomeScreen({super.key, required this.state, required this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _labels = [
    '今天',
    '昨天',
    '本月',
    '上月',
    '近7天',
    '近30天',
    '近90天',
    '近12月',
    '自定义',
  ];
  int range = 2;
  late int customFrom;
  late int customTo;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now().millisecondsSinceEpoch;
    customFrom = monthStart(now);
    customTo = now;
  }

  (int, int) _range() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final todayStart = dayStart(now);
    switch (range) {
      case 0:
        return (todayStart, now);
      case 1:
        return (addDays(todayStart, -1), todayStart - 1);
      case 2:
        return (monthStart(now), now);
      case 3:
        final thisMonthStart = monthStart(now);
        return (addMonths(thisMonthStart, -1), thisMonthStart - 1);
      case 4:
        return (addDays(todayStart, -6), now);
      case 5:
        return (addDays(todayStart, -29), now);
      case 6:
        return (addDays(todayStart, -89), now);
      case 7:
        return (addMonths(monthStart(now), -11), now);
      default:
        return (customFrom, customTo);
    }
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showGlassDatePicker(
      context,
      initialMs: isFrom ? customFrom : customTo,
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          customFrom = picked;
        } else {
          customTo = picked + 86399999;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final (from, to) = _range();
    final summary = s.summaryFor(from, to);
    final dark = ThemeController.of(context).dark;
    final hintColor = (dark ? Colors.white : const Color(0xFF10233B))
        .withOpacity(0.7);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '经营助手',
            style: Theme.of(context).textTheme.headlineLarge
                ?.copyWith(fontSize: 32),
          ),
          const SizedBox(height: 2),
          Text(
            '激光焊接工厂经营概览',
            style: TextStyle(
              fontSize: 13,
              color: hintColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '时间范围',
            style: TextStyle(
              fontSize: 13,
              color: hintColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _labels.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: ChoiceChip(
                      label: Text(
                        _labels[i],
                        style: const TextStyle(fontSize: 12),
                      ),
                      selected: range == i,
                      onSelected: (_) => setState(() => range = i),
                    ),
                  ),
              ],
            ),
          ),
          if (range == 8) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: GlassButton(
                    text: '起 ${fmtDate(from)}',
                    onTap: () => _pickDate(isFrom: true),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: GlassButton(
                    text: '止 ${fmtDate(to)}',
                    onTap: () => _pickDate(isFrom: false),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          SectionTitle('${_labels[range]}核心指标'),
          _pair(
            MetricCard(title: '含税收入', value: fmtMoney(summary.incomeTaxed)),
            MetricCard(title: '未税收入', value: fmtMoney(summary.incomeUntaxed)),
          ),
          _pair(
            MetricCard(title: '人工成本', value: fmtMoney(summary.laborCost)),
            MetricCard(title: '生产成本', value: fmtMoney(summary.directCost)),
          ),
          _pair(
            MetricCard(
              title: '毛利润',
              value: fmtMoney(summary.grossProfit),
              color: summary.grossProfit >= 0 ? profitGreen : lossRed,
            ),
            MetricCard(
              title: '毛利率',
              value: '${summary.grossMargin.toStringAsFixed(2)}%',
              color: summary.grossMargin >= 0 ? profitGreen : lossRed,
            ),
          ),
          _pair(
            MetricCard(
              title: '经营利润',
              value: fmtMoney(summary.operatingProfit),
              color: summary.operatingProfit >= 0 ? profitGreen : lossRed,
            ),
            MetricCard(
              title: '估算净利润',
              value: fmtMoney(summary.netProfit),
              color: summary.netProfit >= 0 ? profitGreen : lossRed,
            ),
          ),
          _pair(
            MetricCard(
              title: '净利润率',
              value: '${summary.netMargin.toStringAsFixed(2)}%',
              color: summary.netMargin >= 0 ? profitGreen : lossRed,
            ),
            MetricCard(
              title: '应收账款',
              value: fmtMoney(summary.receivable),
              color: warningOrange,
            ),
          ),
          if (summary.overdue > 0) ...[
            const SizedBox(height: 10),
            GlassCard(
              padding: const EdgeInsets.all(12),
              child: Text(
                '⚠ 逾期账款 ${fmtMoney(summary.overdue)}，请及时催收',
                style: const TextStyle(color: lossRed, fontSize: 13),
              ),
            ),
          ],
          const SizedBox(height: 14),
          SectionTitle('快捷入口'),
          _pair(
            GlassButton(
              text: '客户',
              expand: true,
              onTap: () => widget.onNavigate('customer'),
            ),
            GlassButton(
              text: '员工',
              expand: true,
              onTap: () => widget.onNavigate('employee'),
            ),
          ),
          const SizedBox(height: 6),
          _pair(
            GlassButton(
              text: '设备',
              expand: true,
              onTap: () => widget.onNavigate('device'),
            ),
            GlassButton(
              text: '报表',
              expand: true,
              onTap: () => widget.onNavigate('report'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pair(Widget a, Widget b) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: a),
          const SizedBox(width: 8),
          Expanded(child: b),
        ],
      ),
    );
  }
}
