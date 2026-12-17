import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../data/repository.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

const _expenseCategories = [
  '工资',
  '房租',
  '水电',
  '耗材',
  '折旧',
  '设备维修',
  '管理费用',
  '办公费用',
  '所得税',
  '其他',
];

class FinanceScreen extends StatefulWidget {
  final AppState state;
  const FinanceScreen({super.key, required this.state});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: GlassCard(
            radius: 18,
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                _tabBtn('收入', 0),
                _tabBtn('支出', 1),
                _tabBtn('应收', 2),
                _tabBtn('工资表', 3),
              ],
            ),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: tab,
            children: [
              _IncomeTab(state: s),
              _ExpenseTab(state: s),
              _ReceivableTab(state: s),
              _PayrollTab(state: s),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tabBtn(String label, int idx) {
    final selected = tab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => tab = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected
                ? Theme.of(context).colorScheme.primary.withOpacity(0.18)
                : Colors.transparent,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopTotalCard extends StatelessWidget {
  final String title;
  final String amount;
  final Color color;
  final String buttonText;
  final VoidCallback onAdd;

  const _TopTotalCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.buttonText,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    amount,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GlassButton(text: buttonText, onTap: onAdd),
        ],
      ),
    );
  }
}

// ==================== 收入 ====================

class _IncomeTab extends StatelessWidget {
  final AppState state;
  const _IncomeTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state;
    final custMap = {for (final c in s.customers) c.id: c};
    final total = s.incomes.fold<double>(0, (a, i) => a + i.untaxedAmount);
    return Column(
      children: [
        _TopTotalCard(
          title: '收入合计（未税）',
          amount: fmtMoney(total),
          color: profitGreen,
          buttonText: '＋ 新增收入',
          onAdd: () => _openIncomeForm(context, s),
        ),
        Expanded(
          child: s.incomes.isEmpty
              ? const EmptyHint('暂无收入记录')
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: s.incomes.length,
                  itemBuilder: (context, i) {
                    final r = s.incomes[i];
                    final cname =
                        custMap[r.customerId]?.name ?? '订单${r.orderId}';
                    return GlassCard(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${fmtDate(r.date)}　$cname',
                                  style: const TextStyle(fontSize: 13),
                                ),
                                Text(
                                  '含税${fmtMoney(r.taxedAmount)}　未税${fmtMoney(r.untaxedAmount)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          GlassIconButton(
                            icon: Icons.delete_outline,
                            size: 32,
                            color: lossRed,
                            onTap: () => s.deleteIncome(r),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

Future<void> _openIncomeForm(BuildContext context, AppState s) async {
  final customers = s.customers;
  String date = fmtDate(DateTime.now().millisecondsSinceEpoch);
  String custId = (customers.isNotEmpty ? customers.first.id : 0).toString();
  String order = '';
  String taxed = '';
  String untaxed = '';
  String vat = '0.13';

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) {
        final selectedCust = customers
            .where((c) => c.id.toString() == custId)
            .toList();
        return GlassDialogShell(
          title: '新增收入记录',
          onConfirm: () async {
            final cid = int.tryParse(custId) ?? 0;
            if (cid == 0) {
              showToast('请选择客户');
              return;
            }
            await s.saveIncome(
              IncomeRecord(
                date: parseDate(date),
                customerId: cid,
                orderId: int.tryParse(order) ?? 0,
                taxedAmount: double.tryParse(taxed) ?? 0,
                untaxedAmount: double.tryParse(untaxed) ?? 0,
                vatRate: double.tryParse(vat) ?? 0.13,
              ),
            );
            if (ctx.mounted) Navigator.pop(ctx);
          },
          child: Column(
            children: [
              AppTextField(
                label: '日期',
                initial: date,
                onChanged: (v) => setSt(() => date = v),
              ),
              AppDropdown<Customer>(
                label: '客户',
                value: selectedCust.isEmpty ? null : selectedCust.first,
                items: customers,
                display: (c) => c.name,
                onChanged: (c) => setSt(() => custId = c.id.toString()),
              ),
              AppTextField(
                label: '订单编号',
                initial: order,
                onChanged: (v) => setSt(() => order = v),
              ),
              NumberField(
                label: '含税金额',
                initial: taxed,
                onChanged: (v) => setSt(() {
                  taxed = v;
                  final n = double.tryParse(v);
                  if (n != null) {
                    final rate = double.tryParse(vat) ?? 0.13;
                    untaxed = (n / (1 + rate)).toStringAsFixed(2);
                  }
                }),
              ),
              NumberField(
                label: '未税金额(自动)',
                initial: untaxed,
                onChanged: (v) => setSt(() => untaxed = v),
              ),
              NumberField(
                label: '税率',
                initial: vat,
                onChanged: (v) => setSt(() => vat = v),
              ),
            ],
          ),
        );
      },
    ),
  );
}

// ==================== 支出 ====================

class _ExpenseTab extends StatelessWidget {
  final AppState state;
  const _ExpenseTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state;
    final total = s.expenses.fold<double>(0, (a, e) => a + e.amount);
    return Column(
      children: [
        _TopTotalCard(
          title: '支出合计',
          amount: fmtMoney(total),
          color: lossRed,
          buttonText: '＋ 新增支出',
          onAdd: () => _openExpenseForm(context, s),
        ),
        Expanded(
          child: s.expenses.isEmpty
              ? const EmptyHint('暂无支出记录')
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: s.expenses.length,
                  itemBuilder: (context, i) {
                    final e = s.expenses[i];
                    return GlassCard(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${fmtDate(e.date)}　${e.category}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                                if (e.note.isNotEmpty)
                                  Text(
                                    e.note,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            fmtMoney(e.amount),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 4),
                          GlassIconButton(
                            icon: Icons.delete_outline,
                            size: 32,
                            color: lossRed,
                            onTap: () => s.deleteExpense(e),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          child: GlassButton(
            text: '导出财务明细 Excel',
            expand: true,
            onTap: () => s.exportFinance(),
          ),
        ),
      ],
    );
  }
}

Future<void> _openExpenseForm(BuildContext context, AppState s) async {
  String date = fmtDate(DateTime.now().millisecondsSinceEpoch);
  String category = _expenseCategories[0];
  String amount = '';
  String note = '';

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => GlassDialogShell(
        title: '新增支出记录',
        onConfirm: () async {
          final a = double.tryParse(amount) ?? 0;
          if (a <= 0) {
            showToast('请填写金额');
            return;
          }
          await s.saveExpense(
            ExpenseRecord(
              date: parseDate(date),
              category: category,
              amount: a,
              note: note,
            ),
          );
          if (ctx.mounted) Navigator.pop(ctx);
        },
        child: Column(
          children: [
            AppTextField(
              label: '日期',
              initial: date,
              onChanged: (v) => setSt(() => date = v),
            ),
            AppDropdown<String>(
              label: '费用类别',
              value: category,
              items: _expenseCategories,
              display: (v) => v,
              onChanged: (v) => setSt(() => category = v),
            ),
            NumberField(
              label: '金额 *',
              initial: amount,
              onChanged: (v) => setSt(() => amount = v),
            ),
            AppTextField(
              label: '备注',
              initial: note,
              onChanged: (v) => setSt(() => note = v),
            ),
          ],
        ),
      ),
    ),
  );
}

// ==================== 应收账款 ====================

class _ReceivableTab extends StatefulWidget {
  final AppState state;
  const _ReceivableTab({required this.state});

  @override
  State<_ReceivableTab> createState() => _ReceivableTabState();
}

class _ReceivableTabState extends State<_ReceivableTab> {
  bool showSummary = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final custMap = {for (final c in s.customers) c.id: c};
    final list = s.receivables;
    final now = DateTime.now().millisecondsSinceEpoch;
    final unpaid = list.fold<double>(
      0,
      (a, r) => a + r.amount - r.receivedAmount,
    );
    final overdue = list
        .where(
          (r) =>
              r.dueDate > 0 && r.dueDate < now && r.receivedAmount < r.amount,
        )
        .fold<double>(0, (a, r) => a + r.amount - r.receivedAmount);
    final taxableTotal = list.fold<double>(0, (a, r) => a + r.amount);
    final byCustomer = Repository.receivablesByCustomer(list);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: Row(
            children: [
              Expanded(
                child: MetricCard(
                  title: '未收合计',
                  value: fmtMoney(unpaid),
                  color: warningOrange,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MetricCard(
                  title: '已逾期',
                  value: fmtMoney(overdue),
                  color: lossRed,
                ),
              ),
            ],
          ),
        ),
        GlassCard(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          padding: const EdgeInsets.all(12),
          onTap: () => setState(() => showSummary = !showSummary),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('客户含税合计', style: TextStyle(fontSize: 13)),
                  Text(
                    fmtMoney(taxableTotal),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              Text(
                '点击${showSummary ? '收起' : '查看'}各客户未结余额',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              if (showSummary) ...[
                const SizedBox(height: 8),
                for (final c in byCustomer)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${custMap[c.customerId]?.name ?? '客户${c.customerId}'}（${c.count}笔）',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          '含税${fmtMoney(c.taxableTotal)} 未结${fmtMoney(c.unreceived)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: c.unreceived > 0
                                ? warningOrange
                                : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: GlassButton(
            text: '＋ 新增应收账款',
            expand: true,
            onTap: () => _openReceivableForm(context, s),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const EmptyHint('暂无应收账款')
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final r = list[i];
                    final remain = r.amount - r.receivedAmount;
                    final overDays = (r.dueDate > 0 && remain > 0)
                        ? ((now - r.dueDate) ~/ 86400000).clamp(0, 99999)
                        : 0;
                    final stateText = remain <= 0
                        ? '已结清'
                        : (overDays > 0
                              ? '已逾期${overDays}天'
                              : (r.dueDate > 0 &&
                                        r.dueDate - now <= 7 * 86400000
                                    ? '即将到期'
                                    : '未到期'));
                    final stColor = overDays > 0
                        ? lossRed
                        : (remain <= 0 ? profitGreen : warningOrange);
                    return GlassCard(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${custMap[r.customerId]?.name ?? '客户${r.customerId}'}　订单${r.orderId}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                                Text(
                                  '应收${fmtMoney(r.amount)}　已收${fmtMoney(r.receivedAmount)}　未收${fmtMoney(remain)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                Text(
                                  '开票${fmtDate(r.invoiceDate)}　账期${r.paymentTermsDays}天　到期${fmtDate(r.dueDate)}　$stateText',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: stColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GlassIconButton(
                            icon: Icons.delete_outline,
                            size: 32,
                            color: lossRed,
                            onTap: () => s.deleteReceivable(r),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

Future<void> _openReceivableForm(BuildContext context, AppState s) async {
  final customers = s.customers;
  String custId = (customers.isNotEmpty ? customers.first.id : 0).toString();
  String order = '';
  String amount = '';
  String received = '0';
  String invoiceDate = fmtDate(DateTime.now().millisecondsSinceEpoch);
  String terms = (customers.isNotEmpty ? customers.first.paymentTermsDays : 30)
      .toString();
  String due = fmtDate(DateTime.now().millisecondsSinceEpoch + 30 * 86400000);

  void recalcDue() {
    final d = parseDate(invoiceDate);
    final t = int.tryParse(terms) ?? 0;
    if (d > 0) due = fmtDate(Repository.dueDateFrom(d, t));
  }

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) {
        final selectedCust = customers
            .where((c) => c.id.toString() == custId)
            .toList();
        return GlassDialogShell(
          title: '新增应收账款',
          onConfirm: () async {
            final cid = int.tryParse(custId) ?? 0;
            if (cid == 0) {
              showToast('请选择客户');
              return;
            }
            await s.saveReceivable(
              Receivable(
                customerId: cid,
                orderId: int.tryParse(order) ?? 0,
                amount: double.tryParse(amount) ?? 0,
                receivedAmount: double.tryParse(received) ?? 0,
                reconcileDate: parseDate(invoiceDate),
                invoiceDate: parseDate(invoiceDate),
                paymentTermsDays: int.tryParse(terms) ?? 0,
                dueDate: parseDate(due),
              ),
            );
            if (ctx.mounted) Navigator.pop(ctx);
          },
          child: Column(
            children: [
              AppDropdown<Customer>(
                label: '客户',
                value: selectedCust.isEmpty ? null : selectedCust.first,
                items: customers,
                display: (c) => c.name,
                onChanged: (c) => setSt(() {
                  custId = c.id.toString();
                  terms = c.paymentTermsDays.toString();
                  recalcDue();
                }),
              ),
              AppTextField(
                label: '订单编号',
                initial: order,
                onChanged: (v) => setSt(() => order = v),
              ),
              AppTextField(
                label: '开票发生日期',
                initial: invoiceDate,
                onChanged: (v) => setSt(() {
                  invoiceDate = v;
                  recalcDue();
                }),
              ),
              NumberField(
                label: '账期天数',
                initial: terms,
                onChanged: (v) => setSt(() {
                  terms = v;
                  recalcDue();
                }),
              ),
              AppTextField(
                label: '约定付款到期日',
                initial: due,
                onChanged: (v) => setSt(() => due = v),
              ),
              NumberField(
                label: '应收账款金额 *',
                initial: amount,
                onChanged: (v) => setSt(() => amount = v),
              ),
              NumberField(
                label: '已收金额',
                initial: received,
                onChanged: (v) => setSt(() => received = v),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  '到期日 = 开票日期 + 账期天数（可手动修改）',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

// ==================== 月度工资表 ====================

class _PayrollTab extends StatefulWidget {
  final AppState state;
  const _PayrollTab({required this.state});

  @override
  State<_PayrollTab> createState() => _PayrollTabState();
}

class _PayrollTabState extends State<_PayrollTab> {
  String filterMonth = '';

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final months =
        s.payrollSheets
            .map((e) => e.monthKey)
            .where((m) => m.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));
    final shown = s.payrollSheets
        .where((x) => filterMonth.isEmpty || x.monthKey == filterMonth)
        .toList();

    return Column(
      children: [
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              const Center(child: Text('月份', style: TextStyle(fontSize: 13))),
              const SizedBox(width: 8),
              for (final m in ['', ...months])
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: ChoiceChip(
                    label: Text(
                      m.isEmpty ? '全部' : m,
                      style: const TextStyle(fontSize: 12),
                    ),
                    selected: filterMonth == m,
                    onSelected: (_) => setState(() => filterMonth = m),
                  ),
                ),
            ],
          ),
        ),
        GlassCard(
          margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '工资表（${shown.length}）',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      '标题中的月份可自行填写，按月份查询历史。',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GlassButton(
                text: '＋ 新建工资表',
                onTap: () => _openSheetForm(context, s, null),
              ),
            ],
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? const EmptyHint('暂无工资表，点击「＋ 新建工资表」开始')
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: shown.length,
                  itemBuilder: (context, i) {
                    final sh = shown[i];
                    return GlassCard(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      padding: const EdgeInsets.all(12),
                      onTap: () => _openSheetDetail(context, s, sh),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sh.title.isEmpty ? '（未命名工资表）' : sh.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '归属月份 ${sh.monthKey}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GlassIconButton(
                            icon: Icons.delete_outline,
                            size: 32,
                            color: lossRed,
                            onTap: () => s.deletePayrollSheet(sh),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          child: GlassButton(
            text: '导出工资表 Excel',
            expand: true,
            onTap: () => s.exportPayroll(),
          ),
        ),
      ],
    );
  }
}

Future<void> _openSheetForm(
  BuildContext context,
  AppState s,
  PayrollSheet? editing,
) async {
  final now = DateTime.now();
  String title = editing?.title ?? '${now.month}月工资表';
  String monthKey = editing?.monthKey ?? monthKeyOf(now.millisecondsSinceEpoch);

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => GlassDialogShell(
        title: editing == null ? '新建工资表' : '编辑工资表',
        onConfirm: () async {
          if (title.trim().isEmpty) {
            showToast('请填写标题');
            return;
          }
          if (monthKey.trim().isEmpty) {
            showToast('请填写归属月份');
            return;
          }
          await s.savePayrollSheet(
            PayrollSheet(
              id: editing?.id ?? 0,
              monthKey: monthKey.trim(),
              title: title.trim(),
              createdAt: editing?.createdAt,
            ),
          );
          if (ctx.mounted) Navigator.pop(ctx);
        },
        child: Column(
          children: [
            AppTextField(
              label: '工资表标题 *（如：12月工资表）',
              initial: title,
              onChanged: (v) => setSt(() => title = v),
            ),
            AppTextField(
              label: '归属月份（yyyy-MM）',
              initial: monthKey,
              onChanged: (v) => setSt(() => monthKey = v),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () async {
                  final picked = await showGlassDatePicker(
                    ctx,
                    initialMs: parseDate('$monthKey-01'),
                  );
                  if (picked != null)
                    setSt(() => monthKey = monthKeyOf(picked));
                },
                child: const Text('从日历选择月份'),
              ),
            ),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '可按归属月份查询历史工资表；标题文字可随意填写。',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _openSheetDetail(
  BuildContext context,
  AppState s,
  PayrollSheet sheet,
) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) {
        final items = s.itemsOfSheet(sheet.id);
        final total = items.fold<double>(0, (a, i) => a + i.amount);
        return GlassDialogShell(
          title: sheet.title.isEmpty ? '工资表' : sheet.title,
          confirmText: '关闭',
          cancelText: '取消',
          onConfirm: () => Navigator.pop(ctx),
          child: StatefulBuilder(
            builder: (ctx2, unused) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${sheet.monthKey}　共 ${items.length} 人　合计 ${fmtMoney(total)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await _openSheetForm(context, s, sheet);
                    },
                    child: const Text('修改标题 / 月份'),
                  ),
                ),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      '暂无工资行，点下方添加。',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                for (final it in items)
                  GlassCard(
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    radius: 14,
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () async {
                              await _openItemForm(context, s, sheet.id, it);
                              setSt(() {});
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  it.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                if (it.note.isNotEmpty)
                                  Text(
                                    it.note,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Text(
                          fmtMoney(it.amount),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: profitGreen,
                          ),
                        ),
                        GlassIconButton(
                          icon: Icons.delete_outline,
                          size: 30,
                          color: lossRed,
                          onTap: () async {
                            await s.deletePayrollItem(it);
                            setSt(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                GlassButton(
                  text: '+ 添加员工工资',
                  expand: true,
                  onTap: () async {
                    await _openItemForm(context, s, sheet.id, null);
                    setSt(() {});
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

Future<void> _openItemForm(
  BuildContext context,
  AppState s,
  int sheetId,
  PayrollItem? editing,
) async {
  String name = editing?.name ?? '';
  String amount = (editing?.amount ?? 0) == 0 ? '' : editing!.amount.toString();
  String note = editing?.note ?? '';

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => GlassDialogShell(
        title: editing == null ? '添加员工工资' : '编辑员工工资',
        onConfirm: () async {
          if (name.trim().isEmpty) {
            showToast('请填写姓名');
            return;
          }
          await s.savePayrollItem(
            PayrollItem(
              id: editing?.id ?? 0,
              sheetId: sheetId,
              name: name.trim(),
              amount: double.tryParse(amount) ?? 0,
              note: note.trim(),
            ),
          );
          if (ctx.mounted) Navigator.pop(ctx);
        },
        child: Column(
          children: [
            AppTextField(
              label: '姓名 *',
              initial: name,
              onChanged: (v) => setSt(() => name = v),
            ),
            NumberField(
              label: '工资金额 *',
              initial: amount,
              onChanged: (v) => setSt(() => amount = v),
            ),
            AppTextField(
              label: '备注',
              initial: note,
              onChanged: (v) => setSt(() => note = v),
            ),
          ],
        ),
      ),
    ),
  );
}
