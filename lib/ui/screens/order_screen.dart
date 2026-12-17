import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../data/repository.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

const _orderStatus = ['待生产', '生产中', '已完成', '已交货', '已对账', '已开票', '已收款'];

double? _num(String s) => s.trim().isEmpty ? null : double.tryParse(s.trim());
int? _int(String s) => s.trim().isEmpty ? null : int.tryParse(s.trim());

class OrderScreen extends StatefulWidget {
  final AppState state;
  const OrderScreen({super.key, required this.state});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: IosSegmentedControl(
            labels: const ['订单', '来料送货台账'],
            index: tab,
            onChanged: (i) => setState(() => tab = i),
          ),
        ),
        Expanded(
          child: tab == 0
              ? _OrderListTab(state: widget.state)
              : _LedgerTab(state: widget.state),
        ),
      ],
    );
  }
}

// ==================== 订单列表 ====================

class _OrderListTab extends StatefulWidget {
  final AppState state;
  const _OrderListTab({required this.state});

  @override
  State<_OrderListTab> createState() => _OrderListTabState();
}

class _OrderListTabState extends State<_OrderListTab> {
  int? filterCust; // null = 全部
  String nextNo = '';

  @override
  void initState() {
    super.initState();
    _loadNo();
  }

  Future<void> _loadNo() async {
    final n = await widget.state.nextOrderNo();
    if (mounted) setState(() => nextNo = n);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final custMap = {for (final c in s.customers) c.id: c};
    final shown = s.orders
        .where((o) => filterCust == null || o.customerId == filterCust)
        .toList();
    final filterItems = <int?>[null, ...s.customers.map((c) => c.id)];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppDropdown<int?>(
                  label: '客户筛选',
                  value: filterCust,
                  items: filterItems,
                  display: (id) =>
                      id == null ? '全部客户' : (custMap[id]?.name ?? '全部客户'),
                  onChanged: (v) => setState(() => filterCust = v),
                ),
              ),
              const SizedBox(width: 8),
              GlassButton(
                text: '＋ 新增',
                onTap: () async {
                  await _openOrderForm(
                    context,
                    s,
                    null,
                    nextNo.isEmpty ? await s.nextOrderNo() : nextNo,
                  );
                  _loadNo();
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? const EmptyHint('暂无订单，点击「＋ 新增」创建')
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: shown.length,
                  itemBuilder: (context, i) {
                    final o = shown[i];
                    final p = s.calcProfitForOrder(o);
                    final net = p.estimatedNetProfit.toDouble();
                    return GlassCard(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      onTap: () => _openOrderForm(context, s, o, nextNo),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${o.orderNo}　${custMap[o.customerId]?.name ?? ''}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              GlassIconButton(
                                icon: Icons.delete_outline,
                                size: 32,
                                color: lossRed,
                                onTap: () => s.deleteOrder(o),
                              ),
                            ],
                          ),
                          Text(
                            '${o.productName} ${o.productModel}　单价${o.unitPrice}${o.priceIncludesVat ? '含税' : '未税'}　数量${o.quantity}(已完成${o.completedQuantity})',
                            style: const TextStyle(fontSize: 12),
                          ),
                          Text(
                            '下单${fmtDate(o.orderDate)}　交货${fmtDate(o.deliveryDate)}　状态：${o.status}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '未税收入 ${fmtMoney(p.taxExcludedRevenue.toDouble())}　毛利率 ${p.grossMargin.plain()}%',
                                style: const TextStyle(fontSize: 12),
                              ),
                              Text(
                                '净利润 ${fmtMoney(net)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: net > 0
                                      ? profitGreen
                                      : (net < 0 ? lossRed : iosGray),
                                ),
                              ),
                            ],
                          ),
                          if (net < 0)
                            const Text(
                              '⚠ 该订单实际亏损，请复核报价与成本',
                              style: TextStyle(
                                color: warningOrange,
                                fontSize: 11,
                              ),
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
            text: '导出订单数据 Excel',
            expand: true,
            onTap: () => s.exportOrders(),
          ),
        ),
      ],
    );
  }
}

Future<void> _openOrderForm(
  BuildContext context,
  AppState s,
  Order? editing,
  String nextNo,
) async {
  final customers = s.customers;
  String custId =
      ((editing?.customerId ?? (customers.isNotEmpty ? customers.first.id : 0)))
          .toString();
  String product = editing?.productName ?? '';
  String model = editing?.productModel ?? '';
  String price = (editing?.unitPrice ?? 0.0).toString();
  bool inclVat = editing?.priceIncludesVat ?? true;
  String qty = (editing?.quantity ?? 0).toString();
  String completed = (editing?.completedQuantity ?? 0).toString();
  String orderDate = fmtDate(
    editing?.orderDate ?? DateTime.now().millisecondsSinceEpoch,
  );
  String deliveryDate = fmtDate(editing?.deliveryDate ?? 0);
  String status = editing?.status ?? '待生产';
  String workers = editing?.workerCount?.toString() ?? '';
  String wage = editing?.hourlyWage?.toString() ?? '';
  String hours = editing?.workHours?.toString() ?? '';
  String consumables = editing?.consumables?.toString() ?? '';
  String depreciation = editing?.depreciation?.toString() ?? '';
  String discount = editing?.discountRate?.toString() ?? '';
  String management = editing?.managementFee?.toString() ?? '';
  String rent = editing?.rent?.toString() ?? '';
  String utilities = editing?.utilities?.toString() ?? '';
  String repair = editing?.repair?.toString() ?? '';
  String other = editing?.otherExpense?.toString() ?? '';
  String incomeTax = editing?.incomeTaxRate?.toString() ?? '';
  String note = editing?.note ?? '';

  Order buildOrder() => Order(
    id: editing?.id ?? 0,
    orderNo: editing?.orderNo ?? nextNo,
    customerId: int.tryParse(custId) ?? 0,
    productName: product,
    productModel: model,
    unitPrice: _num(price) ?? 0,
    priceIncludesVat: inclVat,
    quantity: int.tryParse(qty) ?? 0,
    completedQuantity: int.tryParse(completed) ?? 0,
    orderDate: parseDate(orderDate),
    deliveryDate: parseDate(deliveryDate),
    status: status,
    workerCount: _int(workers),
    hourlyWage: _num(wage),
    workHours: _num(hours),
    consumables: _num(consumables),
    depreciation: _num(depreciation),
    discountRate: _num(discount),
    managementFee: _num(management),
    rent: _num(rent),
    utilities: _num(utilities),
    repair: _num(repair),
    otherExpense: _num(other),
    incomeTaxRate: _num(incomeTax),
    note: note,
    createdAt: editing?.createdAt,
  );

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) {
        final preview = s.calcProfitForOrder(buildOrder());
        final selectedCust = customers
            .where((c) => c.id.toString() == custId)
            .toList();
        return GlassDialogShell(
          title: editing == null ? '新增订单 $nextNo' : '编辑订单 ${editing.orderNo}',
          onConfirm: () async {
            if ((int.tryParse(custId) ?? 0) == 0) {
              showToast('请选择客户');
              return;
            }
            await s.saveOrder(buildOrder());
            if (ctx.mounted) Navigator.pop(ctx);
          },
          child: Column(
            children: [
              AppDropdown<Customer>(
                label: '客户 *',
                value: selectedCust.isEmpty ? null : selectedCust.first,
                items: customers,
                display: (c) => c.name,
                onChanged: (c) => setSt(() => custId = c.id.toString()),
              ),
              AppTextField(
                label: '产品名称',
                initial: product,
                onChanged: (v) => setSt(() => product = v),
              ),
              AppTextField(
                label: '产品型号',
                initial: model,
                onChanged: (v) => setSt(() => model = v),
              ),
              NumberField(
                label: '加工单价',
                initial: price,
                onChanged: (v) => setSt(() => price = v),
              ),
              Row(
                children: [
                  Checkbox(
                    value: inclVat,
                    onChanged: (v) => setSt(() => inclVat = v ?? true),
                  ),
                  const Expanded(
                    child: Text('单价含税', style: TextStyle(fontSize: 13)),
                  ),
                ],
              ),
              NumberField(
                label: '订单数量',
                initial: qty,
                onChanged: (v) => setSt(() => qty = v),
              ),
              NumberField(
                label: '已完成数量',
                initial: completed,
                onChanged: (v) => setSt(() => completed = v),
              ),
              AppTextField(
                label: '下单日期',
                initial: orderDate,
                onChanged: (v) => setSt(() => orderDate = v),
              ),
              AppTextField(
                label: '交货日期',
                initial: deliveryDate,
                onChanged: (v) => setSt(() => deliveryDate = v),
              ),
              AppDropdown<String>(
                label: '订单状态',
                value: status,
                items: _orderStatus,
                display: (v) => v,
                onChanged: (v) => setSt(() => status = v),
              ),
              const SectionTitle('本订单成本参数（留空=未设置）'),
              NumberField(
                label: '员工人数',
                initial: workers,
                onChanged: (v) => setSt(() => workers = v),
              ),
              NumberField(
                label: '每小时工资',
                initial: wage,
                onChanged: (v) => setSt(() => wage = v),
              ),
              NumberField(
                label: '工作小时',
                initial: hours,
                onChanged: (v) => setSt(() => hours = v),
              ),
              NumberField(
                label: '耗材',
                initial: consumables,
                onChanged: (v) => setSt(() => consumables = v),
              ),
              NumberField(
                label: '设备折旧',
                initial: depreciation,
                onChanged: (v) => setSt(() => depreciation = v),
              ),
              NumberField(
                label: '折扣比例',
                initial: discount,
                onChanged: (v) => setSt(() => discount = v),
              ),
              NumberField(
                label: '管理费用',
                initial: management,
                onChanged: (v) => setSt(() => management = v),
              ),
              NumberField(
                label: '房租分摊',
                initial: rent,
                onChanged: (v) => setSt(() => rent = v),
              ),
              NumberField(
                label: '水电分摊',
                initial: utilities,
                onChanged: (v) => setSt(() => utilities = v),
              ),
              NumberField(
                label: '维修',
                initial: repair,
                onChanged: (v) => setSt(() => repair = v),
              ),
              NumberField(
                label: '其他费用',
                initial: other,
                onChanged: (v) => setSt(() => other = v),
              ),
              NumberField(
                label: '所得税率',
                initial: incomeTax,
                onChanged: (v) => setSt(() => incomeTax = v),
              ),
              AppTextField(
                label: '备注',
                initial: note,
                onChanged: (v) => setSt(() => note = v),
              ),
              GlassCard(
                margin: const EdgeInsets.only(top: 8, bottom: 4),
                padding: const EdgeInsets.all(10),
                radius: 16,
                tint: Theme.of(context).colorScheme.primary
                    .withValues(alpha: 0.10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '预计利润（实时）',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    _profitLine(
                      context,
                      '未税收入',
                      preview.taxExcludedRevenue.toDouble(),
                    ),
                    _profitLine(context, '毛利润', preview.grossProfit.toDouble()),
                    _profitLine(
                      context,
                      '毛利率',
                      preview.grossMargin.toDouble(),
                      percent: true,
                    ),
                    _profitLine(
                      context,
                      '预计净利润',
                      preview.estimatedNetProfit.toDouble(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

Widget _profitLine(
  BuildContext context,
  String label,
  double value, {
  bool percent = false,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        Text(
          percent ? '${value.toStringAsFixed(2)}%' : fmtMoney(value),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: profitColor(value),
          ),
        ),
      ],
    ),
  );
}

// ==================== 来料送货台账 ====================

class _LedgerTab extends StatefulWidget {
  final AppState state;
  const _LedgerTab({required this.state});

  @override
  State<_LedgerTab> createState() => _LedgerTabState();
}

class _LedgerTabState extends State<_LedgerTab> {
  String filterMonth = '';

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final custMap = {for (final c in s.customers) c.id: c};
    final rows = Repository.ledgerRows(
      s.incoming,
      s.deliveries,
    ).where((r) => filterMonth.isEmpty || r.monthKey == filterMonth).toList();
    final months = <String>{
      ...s.incoming.map((e) => e.monthKey),
      ...s.deliveries.map((e) => e.monthKey),
    }.where((m) => m.isNotEmpty).toList()..sort((a, b) => b.compareTo(a));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '来料送货台账',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      '同月同料号：来料累加、送货递减，结存 = 来料 − 送货',
                      style: TextStyle(fontSize: 11, color: iosGray),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GlassButton(
                text: '＋ 新增记录',
                onTap: () => _openLedgerForm(context, s),
              ),
            ],
          ),
        ),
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
          margin: const EdgeInsets.fromLTRB(12, 6, 12, 4),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '结存汇总（来料 − 送货）',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Text(
                '来料合计 ${fmtInt(rows.fold<int>(0, (a, r) => a + r.incomingQty))}　送货合计 ${fmtInt(rows.fold<int>(0, (a, r) => a + r.deliveryQty))}　结存 ${fmtInt(rows.fold<int>(0, (a, r) => a + r.balance))}',
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
        Expanded(
          child: rows.isEmpty
              ? const EmptyHint('暂无台账记录，点击「＋ 新增记录」录入来料或送货')
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: rows.length,
                  itemBuilder: (context, i) {
                    final r = rows[i];
                    final balColor = r.balance < 0
                        ? lossRed
                        : (r.balance == 0 ? iosGray : profitGreen);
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
                                  '${r.monthKey}　${custMap[r.customerId]?.name ?? '客户${r.customerId}'}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  '料号 ${r.materialNo}　来料 ${fmtInt(r.incomingQty)}　送货 ${fmtInt(r.deliveryQty)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '结存 ${fmtInt(r.balance)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: balColor,
                            ),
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
            text: '导出台账 Excel',
            expand: true,
            onTap: () => s.exportLedger(),
          ),
        ),
      ],
    );
  }
}

Future<void> _openLedgerForm(
  BuildContext context,
  AppState s, {
  int startType = 0,
}) async {
  final customers = s.customers;
  int kind = startType; // 0 来料 1 送货
  String custId = (customers.isNotEmpty ? customers.first.id : 0).toString();
  String date = fmtDate(DateTime.now().millisecondsSinceEpoch);
  String material = '';
  String qty = '';
  String note = '';

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) {
        final isIncoming = kind == 0;
        final selectedCust = customers
            .where((c) => c.id.toString() == custId)
            .toList();
        return GlassDialogShell(
          title: '新增${isIncoming ? '来料' : '送货'}记录',
          onConfirm: () async {
            final cid = int.tryParse(custId) ?? 0;
            final d = parseDate(date);
            if (cid == 0) {
              showToast('请选择客户');
              return;
            }
            if (material.trim().isEmpty) {
              showToast('请填写料号');
              return;
            }
            final q = int.tryParse(qty) ?? 0;
            if (isIncoming) {
              await s.saveIncoming(
                IncomingMaterial(
                  customerId: cid,
                  date: d,
                  monthKey: monthKeyOf(d),
                  materialNo: material.trim(),
                  quantity: q,
                  note: note,
                ),
              );
            } else {
              await s.saveDelivery(
                DeliveryRecord(
                  customerId: cid,
                  date: d,
                  monthKey: monthKeyOf(d),
                  materialNo: material.trim(),
                  quantity: q,
                  note: note,
                ),
              );
            }
            if (ctx.mounted) Navigator.pop(ctx);
          },
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const SizedBox(
                        width: double.infinity,
                        child: Text(
                          '来料（+）',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      selected: isIncoming,
                      onSelected: (_) => setSt(() => kind = 0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const SizedBox(
                        width: double.infinity,
                        child: Text(
                          '送货（−）',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      selected: !isIncoming,
                      onSelected: (_) => setSt(() => kind = 1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              AppDropdown<Customer>(
                label: '客户 *',
                value: selectedCust.isEmpty ? null : selectedCust.first,
                items: customers,
                display: (c) => c.name,
                onChanged: (c) => setSt(() => custId = c.id.toString()),
              ),
              AppTextField(
                label: '${isIncoming ? '来料' : '送货'}日期',
                initial: date,
                onChanged: (v) => setSt(() => date = v),
              ),
              AppTextField(
                label: '料号 *',
                initial: material,
                onChanged: (v) => setSt(() => material = v),
              ),
              NumberField(
                label: '${isIncoming ? '来料' : '送货'}数量 *',
                initial: qty,
                onChanged: (v) => setSt(() => qty = v),
              ),
              AppTextField(
                label: '备注',
                initial: note,
                onChanged: (v) => setSt(() => note = v),
              ),
            ],
          ),
        );
      },
    ),
  );
}
