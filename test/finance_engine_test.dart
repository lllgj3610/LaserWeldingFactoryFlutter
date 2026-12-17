import 'package:flutter_test/flutter_test.dart';
import 'package:laser_welding_factory_app/finance/dec.dart';
import 'package:laser_welding_factory_app/finance/finance_engine.dart';

Dec d(String s) => Dec.parse(s);

void expectMoney(String expected, Dec actual) {
  expect(actual.round2().toStringAsFixed(2), expected);
}

void main() {
  test('含税报价转未税收入与销项税额', () {
    final r = FinanceEngine.calculate(ProfitInput(
      unitPrice: d('113'),
      priceMode: PriceMode.includingVat,
      quantity: 100,
      vatRate: d('0.13'),
    ));
    expectMoney('11300.00', r.taxIncludedRevenue);
    expectMoney('10000.00', r.taxExcludedRevenue);
    expectMoney('1300.00', r.outputVat);
  });

  test('未税报价转含税收入与销项税额', () {
    final r = FinanceEngine.calculate(ProfitInput(
      unitPrice: d('10'),
      priceMode: PriceMode.excludingVat,
      quantity: 1000,
      vatRate: d('0.13'),
    ));
    expectMoney('10000.00', r.taxExcludedRevenue);
    expectMoney('11300.00', r.taxIncludedRevenue);
    expectMoney('1300.00', r.outputVat);
  });

  test('按未税收入计算商务折让', () {
    final r = FinanceEngine.calculate(ProfitInput(
      unitPrice: d('10'),
      priceMode: PriceMode.excludingVat,
      quantity: 1000,
      discountRate: d('0.02'),
      discountBase: DiscountBase.untaxedRevenue,
    ));
    expectMoney('200.00', r.discountAmount);
    expectMoney('9800.00', r.netRevenue);
  });

  test('按含税收入计算商务折让', () {
    final r = FinanceEngine.calculate(ProfitInput(
      unitPrice: d('113'),
      priceMode: PriceMode.includingVat,
      quantity: 100,
      discountRate: d('0.01'),
      discountBase: DiscountBase.taxedRevenue,
    ));
    expectMoney('113.00', r.discountAmount);
    expectMoney('9887.00', r.netRevenue);
  });

  test('人工成本按人数乘时薪乘工时', () {
    final r = FinanceEngine.calculate(ProfitInput(
      unitPrice: d('10'),
      priceMode: PriceMode.excludingVat,
      quantity: 1000,
      workerCount: 3,
      hourlyWage: d('25'),
      workHours: d('8'),
    ));
    expectMoney('600.00', r.laborCost);
  });

  test('直接生产成本含耗材折旧', () {
    final r = FinanceEngine.calculate(ProfitInput(
      unitPrice: d('10'),
      priceMode: PriceMode.excludingVat,
      quantity: 1000,
      workerCount: 3,
      hourlyWage: d('25'),
      workHours: d('8'),
      consumables: d('200'),
      depreciation: d('300'),
      otherDirectCost: d('50'),
    ));
    expectMoney('1150.00', r.directProductionCost);
  });

  test('毛利润与毛利率', () {
    final r = FinanceEngine.calculate(ProfitInput(
      unitPrice: d('10'),
      priceMode: PriceMode.excludingVat,
      quantity: 1000,
      workerCount: 3,
      hourlyWage: d('25'),
      workHours: d('8'),
      consumables: d('200'),
      depreciation: d('300'),
      otherDirectCost: d('50'),
    ));
    expectMoney('8850.00', r.grossProfit);
    expectMoney('88.50', r.grossMargin);
  });

  test('经营利润与估算净利润增值税不重复扣除', () {
    final r = FinanceEngine.calculate(ProfitInput(
      unitPrice: d('10'),
      priceMode: PriceMode.excludingVat,
      quantity: 1000,
      workerCount: 3,
      hourlyWage: d('25'),
      workHours: d('8'),
      consumables: d('200'),
      depreciation: d('300'),
      otherDirectCost: d('50'),
      rent: d('500'),
      utilities: d('200'),
      repair: d('100'),
      managementFee: d('300'),
      officeFee: d('50'),
      otherOperatingExpense: d('50'),
      incomeTaxRate: d('0.05'),
    ));
    expectMoney('1200.00', r.operatingExpense);
    expectMoney('7650.00', r.operatingProfit);
    expectMoney('382.50', r.incomeTax);
    expectMoney('7267.50', r.estimatedNetProfit);
  });

  test('未填写成本项标记为未设置', () {
    final r = FinanceEngine.calculate(ProfitInput(
      unitPrice: d('10'),
      priceMode: PriceMode.excludingVat,
      quantity: 100,
    ));
    expect(r.unsetFields.contains('耗材成本'), isTrue);
    expect(r.unsetFields.contains('设备折旧'), isTrue);
    expect(r.unsetFields.contains('所得税率'), isTrue);
    expect(r.details.any((x) => x.label == '耗材成本' && !x.isSet), isTrue);
  });

  test('含税报价全链路净利润', () {
    final r = FinanceEngine.calculate(ProfitInput(
      unitPrice: d('113'),
      priceMode: PriceMode.includingVat,
      quantity: 100,
      discountRate: d('0.01'),
      discountBase: DiscountBase.taxedRevenue,
      workerCount: 3,
      hourlyWage: d('25'),
      workHours: d('8'),
      consumables: d('200'),
      depreciation: d('300'),
      incomeTaxRate: d('0'),
    ));
    expectMoney('8787.00', r.grossProfit);
    expectMoney('8787.00', r.estimatedNetProfit);
  });

  test('保本产量计算', () {
    final input = BreakevenInput(
      unitPrice: d('1.13'),
      priceMode: PriceMode.includingVat,
      vatRate: d('0.13'),
      targetQuantity: 1000,
      workerCount: 2,
      hourlyWage: d('20'),
      workHours: d('8'),
      dailyFixedCost: d('800'),
      dailyVariableCost: d('200'),
      deviceCount: 4,
    );
    final r = FinanceEngine.calcBreakeven(input);
    expectMoney('1.00', r.unitPriceNet);
    expectMoney('0.20', r.unitVariableCost);
    expectMoney('1120.00', r.dailyFixedCostTotal);
    expectMoney('1400.00', r.dailyBreakEvenQuantity);
  });

  test('达到目标毛利率所需产量', () {
    final input = BreakevenInput(
      unitPrice: d('1.13'),
      priceMode: PriceMode.includingVat,
      vatRate: d('0.13'),
      targetQuantity: 1000,
      workerCount: 2,
      hourlyWage: d('20'),
      workHours: d('8'),
      dailyFixedCost: d('800'),
      dailyVariableCost: d('200'),
      deviceCount: 4,
    );
    final r = FinanceEngine.calcBreakeven(input);
    expectMoney('1866.67', r.quantityForMargins[20]!);
  });

  test('已知目标利润求产量', () {
    final q = FinanceEngine.quantityForTargetProfit(d('1'), d('0.2'), d('1120'), d('880'));
    expectMoney('2500.00', q);
  });

  test('已知人员求人工成本', () {
    final c = FinanceEngine.laborCostForWorkers(5, d('22'), d('10'));
    expectMoney('1100.00', c);
  });

  test('已知产量求最低报价含目标利润', () {
    final p = FinanceEngine.minPriceForQuantityAndProfit(1000, d('0.2'), d('1120'), d('1000'));
    expectMoney('2.32', p);
  });
}
