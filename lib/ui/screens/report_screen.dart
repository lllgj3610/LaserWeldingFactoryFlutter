import 'package:flutter/material.dart';

import '../../data/repository.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

class ReportScreen extends StatelessWidget {
  final AppState state;
  const ReportScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state;
    final custMap = {for (final c in s.customers) c.id: c};

    // 客户利润排名
    final custRank = s.customers.map((c) {
      final myOrders = s.orders.where((o) => o.customerId == c.id).toList();
      var profit = 0.0, rev = 0.0, gross = 0.0;
      for (final o in myOrders) {
        final p = Repository.orderProfit(o);
        profit += p.estimatedNetProfit.toDouble();
        rev += p.netRevenue.toDouble();
        gross += p.grossProfit.toDouble();
      }
      final margin = rev > 0 ? gross / rev * 100 : 0.0;
      return _CustRank(c.name, profit, margin);
    }).toList()..sort((a, b) => b.profit.compareTo(a.profit));

    // 订单利润排名（亏损在前）
    final orderRank = s.orders.map((o) {
      final p = Repository.orderProfit(o);
      return _OrderRank(
        o.orderNo,
        custMap[o.customerId]?.name ?? '',
        p.estimatedNetProfit.toDouble(),
        p.grossMargin.toDouble(),
      );
    }).toList()..sort((a, b) => a.profit.compareTo(b.profit));

    // 员工人工成本分析
    final wageMap = <int, double>{};
    for (final w in s.wages) {
      wageMap[w.employeeId] = (wageMap[w.employeeId] ?? 0) + w.amount;
    }
    final wageByEmp = wageMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // 经营问题提示
    final issues = <String>[];
    for (final c in custRank) {
      if (c.profit < 0)
        issues.add('客户「${c.name}」累计利润为负（${fmtMoney(c.profit)}），建议复核报价');
    }
    for (final c in custRank) {
      if (c.margin >= 1.0 && c.margin <= 10.0 && c.profit > 0) {
        issues.add('客户「${c.name}」毛利率偏低（${c.margin.toStringAsFixed(1)}%）');
      }
    }
    for (final o in orderRank) {
      if (o.profit < 0) issues.add('订单 ${o.no} 实际亏损 ${fmtMoney(o.profit)}');
    }
    final totalWage = s.wages.fold<double>(0, (a, w) => a + w.amount);
    final totalRev = s.orders.fold<double>(
      0,
      (a, o) => a + Repository.orderProfit(o).netRevenue.toDouble(),
    );
    if (totalRev > 0 && totalWage / totalRev > 0.3) {
      issues.add(
        '人工成本占比偏高（${(totalWage / totalRev * 100).toStringAsFixed(1)}%），需关注效率',
      );
    }
    if (issues.isEmpty) issues.add('暂未发现明显经营问题，继续保持。');

    final now = DateTime.now().millisecondsSinceEpoch;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '月度经营分析',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 10),
          GlassCard(
            padding: const EdgeInsets.all(12),
            radius: 18,
            tint: warningOrange.withValues(alpha: 0.12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '经营问题自动提示',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: warningOrange,
                  ),
                ),
                for (final i in issues)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('• $i', style: const TextStyle(fontSize: 13)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const SectionTitle('客户利润排名'),
          for (var i = 0; i < custRank.length; i++)
            _rankRow(
              context,
              '${i + 1}. ${custRank[i].name}　毛利率${custRank[i].margin.toStringAsFixed(1)}%',
              custRank[i].profit,
            ),
          const SectionTitle('订单利润排名（亏损优先）'),
          for (final o in orderRank.take(15))
            _rankRow(
              context,
              '${o.no} ${o.cust}　毛利率${o.margin.toStringAsFixed(1)}%',
              o.profit,
            ),
          const SectionTitle('员工人工成本分析'),
          for (final e in wageByEmp)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_empName(e.key), style: const TextStyle(fontSize: 13)),
                  Text(fmtMoney(e.value), style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          const SizedBox(height: 16),
          GlassButton(
            text: '导出本月利润报表 Excel',
            expand: true,
            onTap: () => s.exportMonthlyReport(monthStart(now), now),
          ),
          const SizedBox(height: 8),
          GlassButton(
            text: '导出财务明细 Excel',
            expand: true,
            onTap: s.exportFinance,
          ),
        ],
      ),
    );
  }

  String _empName(int id) {
    for (final e in state.employees) {
      if (e.id == id) return e.name;
    }
    return '员工$id';
  }

  Widget _rankRow(BuildContext context, String label, double profit) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, style: const TextStyle(fontSize: 13))),
          Text(
            fmtMoney(profit),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: profitColor(profit),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustRank {
  final String name;
  final double profit;
  final double margin;
  _CustRank(this.name, this.profit, this.margin);
}

class _OrderRank {
  final String no;
  final String cust;
  final double profit;
  final double margin;
  _OrderRank(this.no, this.cust, this.profit, this.margin);
}
