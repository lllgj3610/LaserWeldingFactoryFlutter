import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../finance/dec.dart';
import '../../finance/finance_engine.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

class ProfitScreen extends StatefulWidget {
  final AppState state;
  const ProfitScreen({super.key, required this.state});

  @override
  State<ProfitScreen> createState() => _ProfitScreenState();
}

class _ProfitScreenState extends State<ProfitScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: IosSegmentedControl(
            labels: const ['快速利润计算', '保本与报价测算'],
            index: tab,
            onChanged: (i) => setState(() => tab = i),
          ),
        ),
        Expanded(
          child: tab == 0
              ? const _QuickProfit()
              : _BreakevenCalculator(state: widget.state),
        ),
      ],
    );
  }
}

class _ProfitRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isPercent;
  const _ProfitRow(this.label, this.value, {this.isPercent = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurface
                    .withValues(alpha: 0.82),
              ),
            ),
          ),
          Text(
            isPercent ? '${value.toStringAsFixed(2)}%' : fmtMoney(value),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: profitColor(value),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickProfit extends StatefulWidget {
  const _QuickProfit();

  @override
  State<_QuickProfit> createState() => _QuickProfitState();
}

class _QuickProfitState extends State<_QuickProfit> {
  String unitPrice = '0.50';
  bool inclVat = true;
  String qty = '10000';
  String vatRate = '0.13';
  String workers = '6';
  String wage = '25';
  String hours = '8';
  String consumables = '';
  String depreciation = '';
  String otherDirect = '';
  String discountRate = '';
  bool discountBaseTaxed = false;
  String rent = '';
  String utilities = '';
  String repair = '';
  String management = '';
  String office = '';
  String otherOp = '';
  String incomeTax = '';
  bool showDetail = false;

  Dec? _d(String s) => s.trim().isEmpty ? null : Dec.tryParse(s);

  ProfitResult _calc() {
    return FinanceEngine.calculate(
      ProfitInput(
        unitPrice: Dec.parse(unitPrice.isEmpty ? '0' : unitPrice),
        priceMode: inclVat ? PriceMode.includingVat : PriceMode.excludingVat,
        quantity: int.tryParse(qty) ?? 0,
        vatRate: Dec.parse(vatRate.isEmpty ? '0.13' : vatRate),
        workerCount: int.tryParse(workers),
        hourlyWage: _d(wage),
        workHours: _d(hours),
        consumables: _d(consumables),
        depreciation: _d(depreciation),
        otherDirectCost: _d(otherDirect),
        discountRate: _d(discountRate),
        discountBase: discountBaseTaxed
            ? DiscountBase.taxedRevenue
            : DiscountBase.untaxedRevenue,
        rent: _d(rent),
        utilities: _d(utilities),
        repair: _d(repair),
        managementFee: _d(management),
        officeFee: _d(office),
        otherOperatingExpense: _d(otherOp),
        incomeTaxRate: _d(incomeTax),
      ),
    );
  }

  Widget _check(String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      children: [
        Checkbox(
          value: value,
          onChanged: (v) => setState(() => onChanged(v ?? false)),
        ),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _calc();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('收入参数'),
          NumberField(
            label: '加工单价',
            initial: unitPrice,
            onChanged: (v) => setState(() => unitPrice = v),
          ),
          _check('单价含税', inclVat, (v) => inclVat = v),
          NumberField(
            label: '加工数量',
            initial: qty,
            onChanged: (v) => setState(() => qty = v),
          ),
          NumberField(
            label: '增值税税率',
            initial: vatRate,
            suffix: '如 0.13',
            onChanged: (v) => setState(() => vatRate = v),
          ),
          const SectionTitle('人工参数'),
          NumberField(
            label: '员工人数',
            initial: workers,
            onChanged: (v) => setState(() => workers = v),
          ),
          NumberField(
            label: '每小时工资',
            initial: wage,
            onChanged: (v) => setState(() => wage = v),
          ),
          NumberField(
            label: '每天工作小时',
            initial: hours,
            onChanged: (v) => setState(() => hours = v),
          ),
          const SectionTitle('直接生产成本（留空=未设置）'),
          NumberField(
            label: '耗材成本',
            initial: consumables,
            onChanged: (v) => setState(() => consumables = v),
          ),
          NumberField(
            label: '设备折旧',
            initial: depreciation,
            onChanged: (v) => setState(() => depreciation = v),
          ),
          NumberField(
            label: '其他直接成本',
            initial: otherDirect,
            onChanged: (v) => setState(() => otherDirect = v),
          ),
          const SectionTitle('合规商务折让'),
          NumberField(
            label: '折扣比例',
            initial: discountRate,
            suffix: '如 0.02',
            onChanged: (v) => setState(() => discountRate = v),
          ),
          _check(
            '按含税收入计算（默认按未税）',
            discountBaseTaxed,
            (v) => discountBaseTaxed = v,
          ),
          const SectionTitle('期间经营费用（留空=未设置）'),
          NumberField(
            label: '房租分摊',
            initial: rent,
            onChanged: (v) => setState(() => rent = v),
          ),
          NumberField(
            label: '水电分摊',
            initial: utilities,
            onChanged: (v) => setState(() => utilities = v),
          ),
          NumberField(
            label: '设备维修',
            initial: repair,
            onChanged: (v) => setState(() => repair = v),
          ),
          NumberField(
            label: '管理费用',
            initial: management,
            onChanged: (v) => setState(() => management = v),
          ),
          NumberField(
            label: '办公费用',
            initial: office,
            onChanged: (v) => setState(() => office = v),
          ),
          NumberField(
            label: '其他经营费用',
            initial: otherOp,
            onChanged: (v) => setState(() => otherOp = v),
          ),
          NumberField(
            label: '所得税率',
            initial: incomeTax,
            suffix: '如 0.05',
            onChanged: (v) => setState(() => incomeTax = v),
          ),
          const SizedBox(height: 12),
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '计算结果（未税口径）',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                _ProfitRow('含税收入', result.taxIncludedRevenue.toDouble()),
                _ProfitRow('未税收入', result.taxExcludedRevenue.toDouble()),
                _ProfitRow('销项税额(仅披露,不扣除)', result.outputVat.toDouble()),
                _ProfitRow('商务折让', result.discountAmount.toDouble()),
                _ProfitRow('净加工收入', result.netRevenue.toDouble()),
                const Divider(height: 16),
                _ProfitRow('人工成本', result.laborCost.toDouble()),
                _ProfitRow('直接生产成本', result.directProductionCost.toDouble()),
                _ProfitRow('毛利润', result.grossProfit.toDouble()),
                _ProfitRow(
                  '毛利率',
                  result.grossMargin.toDouble(),
                  isPercent: true,
                ),
                const Divider(height: 16),
                _ProfitRow('经营费用', result.operatingExpense.toDouble()),
                _ProfitRow('经营利润', result.operatingProfit.toDouble()),
                _ProfitRow(
                  '经营利润率',
                  result.operatingMargin.toDouble(),
                  isPercent: true,
                ),
                _ProfitRow('估算净利润', result.estimatedNetProfit.toDouble()),
                _ProfitRow(
                  '净利润率',
                  result.netMargin.toDouble(),
                  isPercent: true,
                ),
                _ProfitRow('预计月利润', result.estimatedMonthlyProfit.toDouble()),
                if (result.unsetFields.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    '未设置项（按0参与，非真实零成本）：${result.unsetFields.join('、')}',
                    style: const TextStyle(color: warningOrange, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          GlassButton(
            text: showDetail ? '隐藏计算明细' : '查看计算明细（可追溯每笔成本）',
            expand: true,
            onTap: () => setState(() => showDetail = !showDetail),
          ),
          if (showDetail)
            ...result.details.map(
              (line) => GlassCard(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.all(10),
                radius: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${line.group} · ${line.label}${line.isSet ? '' : '（未设置）'}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: line.isSet
                            ? Theme.of(context).colorScheme.onSurface
                            : warningOrange,
                      ),
                    ),
                    Text(
                      '公式：${line.formula}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.onSurface
                            .withValues(alpha: 0.6),
                      ),
                    ),
                    Text(
                      '结果：${line.isPercent ? '${line.value.plain()}%' : fmtMoney(line.value.toDouble())}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BreakevenCalculator extends StatefulWidget {
  final AppState state;
  const _BreakevenCalculator({required this.state});

  @override
  State<_BreakevenCalculator> createState() => _BreakevenCalculatorState();
}

class _BreakevenCalculatorState extends State<_BreakevenCalculator> {
  String price = '0.50';
  bool inclVat = true;
  String targetQty = '10000';
  String workers = '6';
  String wage = '25';
  String hours = '8';
  String fixed = '800';
  String variable = '500';
  String devices = '4';
  int mode = 0; // 0正向 1反向
  String targetProfit = '1000';
  String saveName = '';

  Dec _bd(String s) => Dec.parse(s.isEmpty ? '0' : s);

  BreakevenResult _calc() {
    return FinanceEngine.calcBreakeven(
      BreakevenInput(
        unitPrice: _bd(price),
        priceMode: inclVat ? PriceMode.includingVat : PriceMode.excludingVat,
        vatRate: Dec.parse('0.13'),
        targetQuantity: int.tryParse(targetQty) ?? 0,
        workerCount: int.tryParse(workers) ?? 0,
        hourlyWage: _bd(wage),
        workHours: _bd(hours),
        dailyFixedCost: _bd(fixed),
        dailyVariableCost: _bd(variable),
        deviceCount: int.tryParse(devices) ?? 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = _calc();
    final target = _bd(targetProfit);
    final qForProfit = FinanceEngine.quantityForTargetProfit(
      r.unitPriceNet,
      r.unitVariableCost,
      r.dailyFixedCostTotal,
      target,
    );
    final minPrice = FinanceEngine.minPriceForQuantityAndProfit(
      int.tryParse(targetQty) ?? 0,
      r.unitVariableCost,
      r.dailyFixedCostTotal,
      target,
    );
    final laborCost = FinanceEngine.laborCostForWorkers(
      int.tryParse(workers) ?? 0,
      _bd(wage),
      _bd(hours),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IosSegmentedControl(
            labels: const ['正向测算', '反向测算'],
            index: mode,
            onChanged: (i) => setState(() => mode = i),
          ),
          const SizedBox(height: 10),
          NumberField(
            label: '加工单价',
            initial: price,
            onChanged: (v) => setState(() => price = v),
          ),
          Row(
            children: [
              Checkbox(
                value: inclVat,
                onChanged: (v) => setState(() => inclVat = v ?? true),
              ),
              const Expanded(
                child: Text('单价含税', style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
          NumberField(
            label: '目标加工数量',
            initial: targetQty,
            onChanged: (v) => setState(() => targetQty = v),
          ),
          NumberField(
            label: '员工人数',
            initial: workers,
            onChanged: (v) => setState(() => workers = v),
          ),
          NumberField(
            label: '每小时工资',
            initial: wage,
            onChanged: (v) => setState(() => wage = v),
          ),
          NumberField(
            label: '工作小时',
            initial: hours,
            onChanged: (v) => setState(() => hours = v),
          ),
          NumberField(
            label: '每日固定成本',
            initial: fixed,
            onChanged: (v) => setState(() => fixed = v),
          ),
          NumberField(
            label: '每日变动成本',
            initial: variable,
            onChanged: (v) => setState(() => variable = v),
          ),
          NumberField(
            label: '设备台数',
            initial: devices,
            onChanged: (v) => setState(() => devices = v),
          ),
          const SizedBox(height: 12),
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '测算结果',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                _ProfitRow('未税单价', r.unitPriceNet.toDouble()),
                _ProfitRow('单位变动成本', r.unitVariableCost.toDouble()),
                _ProfitRow('每日固定成本合计(含人工)', r.dailyFixedCostTotal.toDouble()),
                _ProfitRow('每日保本产量', r.dailyBreakEvenQuantity.toDouble()),
                _ProfitRow('每小时保本产量', r.hourlyBreakEvenQuantity.toDouble()),
                const Divider(height: 16),
                const Text(
                  '达到目标毛利所需日产量：',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                for (final g in [10, 20, 30, 40])
                  _ProfitRow(
                    '  $g% 毛利',
                    (r.quantityForMargins[g] ?? Dec.zero).toDouble(),
                  ),
                const Divider(height: 16),
                _ProfitRow(
                  '每台设备每天需完成(保本)',
                  r.perDeviceBreakEvenQuantity.toDouble(),
                ),
                _ProfitRow('目标产量下总利润', r.profitAtTarget.toDouble()),
                _ProfitRow('每台设备每天利润', r.perDeviceProfitAtTarget.toDouble()),
                const Divider(height: 16),
                const Text(
                  '最低合理加工单价：',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                for (final g in [10, 20, 30, 40])
                  _ProfitRow(
                    '  $g% 毛利(${inclVat ? '含税' : '未税'})',
                    (r.minReasonablePriceByMode[g] ?? Dec.zero).toDouble(),
                  ),
              ],
            ),
          ),
          if (mode == 1) ...[
            const SizedBox(height: 12),
            const SectionTitle('反向计算'),
            NumberField(
              label: '目标利润',
              initial: targetProfit,
              onChanged: (v) => setState(() => targetProfit = v),
            ),
            _ProfitRow('达目标利润所需产量', qForProfit.toDouble()),
            _ProfitRow('该产量下最低未税报价', minPrice.toDouble()),
            _ProfitRow('人员人工成本', laborCost.toDouble()),
          ],
          const SizedBox(height: 12),
          AppTextField(
            label: '方案名称',
            initial: saveName,
            onChanged: (v) => setState(() => saveName = v),
          ),
          const SizedBox(height: 8),
          GlassButton(
            text: '保存报价方案以便比较',
            expand: true,
            onTap: () async {
              if (saveName.trim().isEmpty) {
                showToast('请先填写方案名称');
                return;
              }
              await widget.state.saveQuote(
                QuotePlan(
                  name: saveName,
                  summary:
                      '保本产量${r.dailyBreakEvenQuantity.plain()} / 目标利润${r.profitAtTarget.plain()}',
                  inputJson: 'price=$price,qty=$targetQty,workers=$workers',
                ),
              );
              setState(() => saveName = '');
            },
          ),
        ],
      ),
    );
  }
}
