/// 统一财务计算引擎（唯一公式来源），与 Android 版 FinanceEngine 逐条一致。
///
/// 设计原则：
/// 1. 所有页面/模块必须调用本引擎，禁止各自编写利润公式。
/// 2. 收入统一折算为未税收入核算；增值税销项税额仅作披露，绝不作为成本/费用重复扣除。
/// 3. 未填写的成本项以 null 表示「未设置」，计算时按 0 参与但保留「未设置」标记与明细。
/// 4. 每一步都生成计算明细（CalcLine），可追溯来源。
library;

import 'dec.dart';

enum PriceMode { includingVat, excludingVat }

enum DiscountBase { untaxedRevenue, taxedRevenue }

class CalcLine {
  final String group;
  final String label;
  final String formula;
  final Dec value;
  final bool isSet;
  final bool isPercent;
  CalcLine(
    this.group,
    this.label,
    this.formula,
    this.value, {
    this.isSet = true,
    this.isPercent = false,
  });
}

class ProfitInput {
  final Dec unitPrice;
  final PriceMode priceMode;
  final int quantity;
  final Dec vatRate;
  final int? workerCount;
  final Dec? hourlyWage;
  final Dec? workHours;
  final Dec? consumables;
  final Dec? depreciation;
  final Dec? otherDirectCost;
  final Dec? discountRate;
  final DiscountBase discountBase;
  final Dec? discountAmountOverride;
  final Dec? rent;
  final Dec? utilities;
  final Dec? repair;
  final Dec? managementFee;
  final Dec? officeFee;
  final Dec? otherOperatingExpense;
  final Dec? incomeTaxRate;
  final int monthlyWorkingDays;

  ProfitInput({
    required this.unitPrice,
    this.priceMode = PriceMode.includingVat,
    required this.quantity,
    Dec? vatRate,
    this.workerCount,
    this.hourlyWage,
    this.workHours,
    this.consumables,
    this.depreciation,
    this.otherDirectCost,
    this.discountRate,
    this.discountBase = DiscountBase.untaxedRevenue,
    this.discountAmountOverride,
    this.rent,
    this.utilities,
    this.repair,
    this.managementFee,
    this.officeFee,
    this.otherOperatingExpense,
    this.incomeTaxRate,
    this.monthlyWorkingDays = 22,
  }) : vatRate = vatRate ?? Dec.parse('0.13');
}

class ProfitResult {
  final Dec taxIncludedRevenue;
  final Dec taxExcludedRevenue;
  final Dec outputVat;
  final Dec discountAmount;
  final Dec netRevenue;
  final Dec laborCost;
  final Dec directProductionCost;
  final Dec grossProfit;
  final Dec grossMargin;
  final Dec operatingExpense;
  final Dec operatingProfit;
  final Dec operatingMargin;
  final Dec incomeTax;
  final Dec estimatedNetProfit;
  final Dec netMargin;
  final Dec estimatedMonthlyProfit;
  final List<String> unsetFields;
  final List<CalcLine> details;

  ProfitResult(
    this.taxIncludedRevenue,
    this.taxExcludedRevenue,
    this.outputVat,
    this.discountAmount,
    this.netRevenue,
    this.laborCost,
    this.directProductionCost,
    this.grossProfit,
    this.grossMargin,
    this.operatingExpense,
    this.operatingProfit,
    this.operatingMargin,
    this.incomeTax,
    this.estimatedNetProfit,
    this.netMargin,
    this.estimatedMonthlyProfit,
    this.unsetFields,
    this.details,
  );
}

class BreakevenInput {
  final Dec unitPrice;
  final PriceMode priceMode;
  final Dec vatRate;
  final int targetQuantity;
  final int workerCount;
  final Dec hourlyWage;
  final Dec workHours;
  final Dec dailyFixedCost;
  final Dec dailyVariableCost;
  final int deviceCount;
  final Dec? incomeTaxRate;

  BreakevenInput({
    required this.unitPrice,
    this.priceMode = PriceMode.includingVat,
    Dec? vatRate,
    required this.targetQuantity,
    this.workerCount = 0,
    Dec? hourlyWage,
    Dec? workHours,
    Dec? dailyFixedCost,
    Dec? dailyVariableCost,
    this.deviceCount = 4,
    this.incomeTaxRate,
  }) : vatRate = vatRate ?? Dec.parse('0.13'),
       hourlyWage = hourlyWage ?? Dec.zero,
       workHours = workHours ?? Dec.parse('8'),
       dailyFixedCost = dailyFixedCost ?? Dec.zero,
       dailyVariableCost = dailyVariableCost ?? Dec.zero;
}

class BreakevenResult {
  final Dec unitPriceNet;
  final Dec unitVariableCost;
  final Dec dailyFixedCostTotal;
  final Dec dailyBreakEvenQuantity;
  final Dec hourlyBreakEvenQuantity;
  final Map<int, Dec> quantityForMargins;
  final Dec perDeviceBreakEvenQuantity;
  final Dec profitAtTarget;
  final Dec perDeviceProfitAtTarget;
  final Map<int, Dec> minReasonablePriceByMode;

  BreakevenResult(
    this.unitPriceNet,
    this.unitVariableCost,
    this.dailyFixedCostTotal,
    this.dailyBreakEvenQuantity,
    this.hourlyBreakEvenQuantity,
    this.quantityForMargins,
    this.perDeviceBreakEvenQuantity,
    this.profitAtTarget,
    this.perDeviceProfitAtTarget,
    this.minReasonablePriceByMode,
  );
}

class FinanceEngine {
  static final Dec _hundred = Dec.parse('100');

  static Dec _money(Dec v) => v.round2();
  static Dec _ratio(Dec v) => v.roundTo(4);
  static Dec _percent(Dec v) => v.roundTo(2);
  static Dec _nz(Dec? v) => v ?? Dec.zero;
  static Dec _div(Dec a, Dec b) => b.isZero ? Dec.zero : a / b;
  static String _fmt(Dec v) => v.plain();

  /// 核心：完整利润计算。所有利润展示统一调用此函数。
  static ProfitResult calculate(ProfitInput input) {
    final details = <CalcLine>[];
    final unset = <String>[];

    // ===== 1. 收入与增值税 =====
    final qty = Dec.of(input.quantity);
    final Dec taxIncludedRevenue;
    final Dec taxExcludedRevenue;
    if (input.priceMode == PriceMode.includingVat) {
      taxIncludedRevenue = _money(input.unitPrice * qty);
      taxExcludedRevenue = _money(
        _div(taxIncludedRevenue, Dec.one + input.vatRate),
      );
      details.add(
        CalcLine(
          '收入',
          '含税收入',
          '含税单价(${_fmt(input.unitPrice)}) × 数量(${input.quantity})',
          taxIncludedRevenue,
        ),
      );
      details.add(
        CalcLine(
          '收入',
          '未税收入',
          '含税收入 ÷ (1 + 税率${_fmt(input.vatRate)})',
          taxExcludedRevenue,
        ),
      );
    } else {
      taxExcludedRevenue = _money(input.unitPrice * qty);
      taxIncludedRevenue = _money(
        taxExcludedRevenue * (Dec.one + input.vatRate),
      );
      details.add(
        CalcLine(
          '收入',
          '未税收入',
          '未税单价(${_fmt(input.unitPrice)}) × 数量(${input.quantity})',
          taxExcludedRevenue,
        ),
      );
      details.add(
        CalcLine(
          '收入',
          '含税收入',
          '未税收入 × (1 + 税率${_fmt(input.vatRate)})',
          taxIncludedRevenue,
        ),
      );
    }
    final outputVat = _money(taxIncludedRevenue - taxExcludedRevenue);
    details.add(CalcLine('收入', '销项税额(仅披露,不扣除)', '含税收入 - 未税收入', outputVat));

    // ===== 2. 合规商务折让 =====
    final Dec discountAmount;
    if (input.discountAmountOverride != null) {
      discountAmount = _money(input.discountAmountOverride!);
      details.add(CalcLine('折让', '商务折让', '手动指定折扣金额', discountAmount));
    } else if (input.discountRate != null && input.discountRate! > Dec.zero) {
      final base = input.discountBase == DiscountBase.taxedRevenue
          ? taxIncludedRevenue
          : taxExcludedRevenue;
      discountAmount = _money(base * input.discountRate!);
      final baseName = input.discountBase == DiscountBase.taxedRevenue
          ? '含税收入'
          : '未税收入';
      details.add(
        CalcLine(
          '折让',
          '商务折让',
          '$baseName(${_fmt(base)}) × 折扣比例(${_fmt(input.discountRate!)})',
          discountAmount,
        ),
      );
    } else {
      discountAmount = Dec.zero;
      details.add(CalcLine('折让', '商务折让', '未设置折扣', Dec.zero, isSet: false));
      unset.add('商务折让');
    }
    final netRevenue = _money(taxExcludedRevenue - discountAmount);
    details.add(CalcLine('收入', '净加工收入', '未税收入 - 商务折让', netRevenue));

    // ===== 3. 人工成本 =====
    final Dec laborCost;
    if (input.workerCount != null &&
        input.hourlyWage != null &&
        input.workHours != null) {
      laborCost = _money(
        Dec.of(input.workerCount!) * input.hourlyWage! * input.workHours!,
      );
      details.add(
        CalcLine(
          '人工',
          '人工成本',
          '人数(${input.workerCount}) × 时薪(${_fmt(input.hourlyWage!)}) × 工时(${_fmt(input.workHours!)})',
          laborCost,
        ),
      );
    } else {
      laborCost = Dec.zero;
      details.add(
        CalcLine('人工', '人工成本', '人数/时薪/工时有未设置项，按0参与', Dec.zero, isSet: false),
      );
      if (input.workerCount == null) unset.add('员工人数');
      if (input.hourlyWage == null) unset.add('每小时工资');
      if (input.workHours == null) unset.add('工作小时');
    }

    // ===== 4. 直接生产成本 =====
    final consumables = _costLine(
      details,
      unset,
      '直接成本',
      '耗材成本',
      input.consumables,
      '直接投入',
    );
    final depreciation = _costLine(
      details,
      unset,
      '直接成本',
      '设备折旧',
      input.depreciation,
      '生产设备折旧(仅计一次)',
    );
    final otherDirect = _costLine(
      details,
      unset,
      '直接成本',
      '其他直接生产成本',
      input.otherDirectCost,
      '直接投入',
    );
    final directProductionCost = _money(
      laborCost + consumables + depreciation + otherDirect,
    );
    details.add(
      CalcLine(
        '直接成本',
        '直接生产成本合计',
        '人工 + 耗材 + 折旧 + 其他直接成本',
        directProductionCost,
      ),
    );

    // ===== 5. 毛利润 =====
    final grossProfit = _money(netRevenue - directProductionCost);
    final grossMargin = netRevenue.isZero
        ? Dec.zero
        : _percent(_div(grossProfit, netRevenue) * _hundred);
    details.add(CalcLine('利润', '毛利润', '净加工收入 - 直接生产成本', grossProfit));
    details.add(
      CalcLine('利润', '毛利率', '毛利润 ÷ 净加工收入 × 100%', grossMargin, isPercent: true),
    );

    // ===== 6. 期间经营费用 =====
    final rent = _costLine(
      details,
      unset,
      '经营费用',
      '厂房租金(分摊)',
      input.rent,
      '公共成本分摊',
    );
    final utilities = _costLine(
      details,
      unset,
      '经营费用',
      '水电费用(分摊)',
      input.utilities,
      '公共成本分摊',
    );
    final repair = _costLine(
      details,
      unset,
      '经营费用',
      '设备维修',
      input.repair,
      '期间费用',
    );
    final management = _costLine(
      details,
      unset,
      '经营费用',
      '管理费用',
      input.managementFee,
      '期间费用(老板工资可归此类,勿与人工重复)',
    );
    final office = _costLine(
      details,
      unset,
      '经营费用',
      '办公费用',
      input.officeFee,
      '期间费用',
    );
    final otherOp = _costLine(
      details,
      unset,
      '经营费用',
      '其他经营费用',
      input.otherOperatingExpense,
      '期间费用',
    );
    final operatingExpense = _money(
      rent + utilities + repair + management + office + otherOp,
    );
    details.add(
      CalcLine('经营费用', '经营费用合计', '租金+水电+维修+管理+办公+其他', operatingExpense),
    );

    // ===== 7. 经营利润 =====
    final operatingProfit = _money(grossProfit - operatingExpense);
    final operatingMargin = netRevenue.isZero
        ? Dec.zero
        : _percent(_div(operatingProfit, netRevenue) * _hundred);
    details.add(CalcLine('利润', '经营利润', '毛利润 - 经营费用', operatingProfit));
    details.add(
      CalcLine(
        '利润',
        '经营利润率',
        '经营利润 ÷ 净加工收入 × 100%',
        operatingMargin,
        isPercent: true,
      ),
    );

    // ===== 8. 估算净利润（所得税，增值税不重复扣除） =====
    final Dec incomeTax;
    if (input.incomeTaxRate != null) {
      final taxable = operatingProfit > Dec.zero ? operatingProfit : Dec.zero;
      incomeTax = _money(taxable * input.incomeTaxRate!);
      details.add(
        CalcLine(
          '税费',
          '所得税',
          'max(0, 经营利润${_fmt(operatingProfit)}) × 所得税率(${_fmt(input.incomeTaxRate!)})',
          incomeTax,
        ),
      );
    } else {
      incomeTax = Dec.zero;
      details.add(
        CalcLine(
          '税费',
          '所得税',
          '所得税率未设置，按0参与(请按实际税务情况设置)',
          Dec.zero,
          isSet: false,
        ),
      );
      unset.add('所得税率');
    }
    final estimatedNetProfit = _money(operatingProfit - incomeTax);
    final netMargin = netRevenue.isZero
        ? Dec.zero
        : _percent(_div(estimatedNetProfit, netRevenue) * _hundred);
    details.add(
      CalcLine('利润', '估算净利润', '经营利润 - 所得税(增值税销项已剔除,不重复扣除)', estimatedNetProfit),
    );
    details.add(
      CalcLine(
        '利润',
        '净利润率',
        '估算净利润 ÷ 净加工收入 × 100%',
        netMargin,
        isPercent: true,
      ),
    );

    final estimatedMonthlyProfit = _money(
      estimatedNetProfit * Dec.of(input.monthlyWorkingDays),
    );
    details.add(
      CalcLine(
        '利润',
        '预计月利润(估算)',
        '估算净利润 × 每月工作天数(${input.monthlyWorkingDays})',
        estimatedMonthlyProfit,
      ),
    );

    final unsetDistinct = <String>[];
    for (final s in unset) {
      if (!unsetDistinct.contains(s)) unsetDistinct.add(s);
    }

    return ProfitResult(
      taxIncludedRevenue,
      taxExcludedRevenue,
      outputVat,
      discountAmount,
      netRevenue,
      laborCost,
      directProductionCost,
      grossProfit,
      grossMargin,
      operatingExpense,
      operatingProfit,
      operatingMargin,
      incomeTax,
      estimatedNetProfit,
      netMargin,
      estimatedMonthlyProfit,
      unsetDistinct,
      details,
    );
  }

  static Dec _costLine(
    List<CalcLine> details,
    List<String> unset,
    String group,
    String label,
    Dec? value,
    String note,
  ) {
    if (value != null) {
      details.add(
        CalcLine(group, label, '$note：${_fmt(value)}', _money(value)),
      );
      return _money(value);
    }
    details.add(
      CalcLine(group, label, '$note：未设置，按0参与', Dec.zero, isSet: false),
    );
    unset.add(label);
    return Dec.zero;
  }

  // ==================== 保本与报价测算 ====================
  static BreakevenResult calcBreakeven(BreakevenInput input) {
    final unitPriceNet = input.priceMode == PriceMode.includingVat
        ? _div(input.unitPrice, Dec.one + input.vatRate)
        : input.unitPrice;
    final dailyLabor =
        Dec.of(input.workerCount) * input.hourlyWage * input.workHours;
    final dailyFixedTotal = _nz(input.dailyFixedCost) + dailyLabor;
    final unitVar = input.targetQuantity <= 0
        ? Dec.zero
        : _div(_nz(input.dailyVariableCost), Dec.of(input.targetQuantity));
    final contribution = unitPriceNet - unitVar;

    final breakEvenDaily = contribution <= Dec.zero
        ? Dec.zero
        : _div(dailyFixedTotal, contribution);
    final breakEvenHourly = input.workHours <= Dec.zero
        ? Dec.zero
        : _div(breakEvenDaily, input.workHours);

    final quantityForMargins = <int, Dec>{};
    for (final g in [10, 20, 30, 40]) {
      final gr = _div(Dec.of(g), _hundred);
      final denom = unitPriceNet * (Dec.one - gr) - unitVar;
      quantityForMargins[g] = denom <= Dec.zero
          ? Dec.zero
          : _money(_div(dailyFixedTotal, denom));
    }

    final perDevice = input.deviceCount <= 0
        ? Dec.zero
        : _div(breakEvenDaily, Dec.of(input.deviceCount));
    final targetQ = Dec.of(input.targetQuantity);
    final profitAtTarget = _money(contribution * targetQ - dailyFixedTotal);
    final perDeviceProfit = input.deviceCount <= 0
        ? Dec.zero
        : _money(_div(profitAtTarget, Dec.of(input.deviceCount)));

    final minPriceMap = <int, Dec>{};
    for (final g in [10, 20, 30, 40]) {
      final gr = _div(Dec.of(g), _hundred);
      final numerator = dailyFixedTotal + unitVar * targetQ;
      final denominator = targetQ * (Dec.one - gr);
      final netPrice = denominator <= Dec.zero
          ? Dec.zero
          : _money(_div(numerator, denominator));
      minPriceMap[g] = input.priceMode == PriceMode.includingVat
          ? _money(netPrice * (Dec.one + input.vatRate))
          : netPrice;
    }

    return BreakevenResult(
      _money(unitPriceNet),
      _money(unitVar),
      _money(dailyFixedTotal),
      _money(breakEvenDaily),
      _money(breakEvenHourly),
      quantityForMargins,
      _money(perDevice),
      profitAtTarget,
      perDeviceProfit,
      minPriceMap,
    );
  }

  // ========== 反向计算工具函数 ==========

  /// 已知单价 -> 快速利润（仅人工+固定/变动口径）。
  static Dec profitForPrice(
    Dec unitPrice,
    PriceMode priceMode,
    Dec vatRate,
    int quantity,
    Dec unitVariableCost,
    Dec dailyFixedCostTotal,
  ) {
    final net = priceMode == PriceMode.includingVat
        ? _div(unitPrice, Dec.one + vatRate)
        : unitPrice;
    final contribution = net - unitVariableCost;
    return _money(contribution * Dec.of(quantity) - dailyFixedCostTotal);
  }

  /// 已知目标利润 -> 需要产量。
  static Dec quantityForTargetProfit(
    Dec unitPriceNet,
    Dec unitVariableCost,
    Dec dailyFixedCostTotal,
    Dec targetProfit,
  ) {
    final contribution = unitPriceNet - unitVariableCost;
    return contribution <= Dec.zero
        ? Dec.zero
        : _money(_div(dailyFixedCostTotal + targetProfit, contribution));
  }

  /// 已知产量 -> 达到目标利润所需最低未税单价。
  static Dec minPriceForQuantityAndProfit(
    int quantity,
    Dec unitVariableCost,
    Dec dailyFixedCostTotal,
    Dec targetProfit,
  ) {
    if (quantity <= 0) return Dec.zero;
    final numerator =
        dailyFixedCostTotal +
        unitVariableCost * Dec.of(quantity) +
        targetProfit;
    return _money(_div(numerator, Dec.of(quantity)));
  }

  /// 已知人员数量 -> 人工成本。
  static Dec laborCostForWorkers(
    int workerCount,
    Dec hourlyWage,
    Dec workHours,
  ) => _money(Dec.of(workerCount) * hourlyWage * workHours);

  /// 已知月收入 -> 月度利润。
  static Dec monthlyProfit(
    Dec monthlyTaxExcludedRevenue,
    Dec monthlyFixedCost,
    Dec monthlyVariableCost,
    Dec? incomeTaxRate,
  ) {
    final before =
        monthlyTaxExcludedRevenue - monthlyFixedCost - monthlyVariableCost;
    final tax = (incomeTaxRate != null && before > Dec.zero)
        ? before * incomeTaxRate
        : Dec.zero;
    return _money(before - tax);
  }

  /// 供 UI 使用：金额格式化为 2 位小数字符串（不带货币符号，人民币格式化在 UI 层）。
  static String money2(Dec v) => v.round2().toStringAsFixed(2);

  /// 保留 4 位小数比率。
  static double ratio4(Dec v) => _ratio(v).toDouble();
}
