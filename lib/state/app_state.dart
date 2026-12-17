import 'dart:io';

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repository.dart';
import '../export/backup.dart';
import '../export/xlsx.dart';
import '../finance/dec.dart';
import '../finance/finance_engine.dart';

/// 全局 SnackBar 入口：任何位置都可调用 [showToast]。
final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

void showToast(String msg) {
  final m = messengerKey.currentState;
  if (m == null) return;
  m.hideCurrentSnackBar();
  m.showSnackBar(
    SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ),
  );
}

class Summary {
  final double incomeTaxed;
  final double incomeUntaxed;
  final double laborCost;
  final double directCost;
  final double operatingExpense;
  final double grossProfit;
  final double grossMargin;
  final double operatingProfit;
  final double netProfit;
  final double netMargin;
  final double receivable;
  final double overdue;

  const Summary({
    this.incomeTaxed = 0,
    this.incomeUntaxed = 0,
    this.laborCost = 0,
    this.directCost = 0,
    this.operatingExpense = 0,
    this.grossProfit = 0,
    this.grossMargin = 0,
    this.operatingProfit = 0,
    this.netProfit = 0,
    this.netMargin = 0,
    this.receivable = 0,
    this.overdue = 0,
  });
}

/// 全局业务状态：持有全部业务列表，写入数据库后刷新并通知 UI。
class AppState extends ChangeNotifier {
  final Repository repo = Repository();

  bool loading = true;
  List<Customer> customers = [];
  List<Order> orders = [];
  List<Device> devices = [];
  List<Employee> employees = [];
  List<WageRecord> wages = [];
  List<IncomeRecord> incomes = [];
  List<ExpenseRecord> expenses = [];
  List<Receivable> receivables = [];
  List<IncomingMaterial> incoming = [];
  List<DeliveryRecord> deliveries = [];
  List<PayrollSheet> payrollSheets = [];
  List<PayrollItem> payrollItems = [];
  List<QuotePlan> quotes = [];
  List<Setting> settings = [];

  Future<void> init() async {
    await reload();
    loading = false;
    notifyListeners();
  }

  Future<void> reload() async {
    final results = await Future.wait([
      repo.loadCustomers(),
      repo.loadOrders(),
      repo.loadDevices(),
      repo.loadEmployees(),
      repo.loadWages(),
      repo.loadIncomes(),
      repo.loadExpenses(),
      repo.loadReceivables(),
      repo.loadIncoming(),
      repo.loadDeliveries(),
      repo.loadPayrollSheets(),
      repo.loadPayrollItems(),
      repo.loadQuotes(),
    ]);
    customers = results[0] as List<Customer>;
    orders = results[1] as List<Order>;
    devices = results[2] as List<Device>;
    employees = results[3] as List<Employee>;
    wages = results[4] as List<WageRecord>;
    incomes = results[5] as List<IncomeRecord>;
    expenses = results[6] as List<ExpenseRecord>;
    receivables = results[7] as List<Receivable>;
    incoming = results[8] as List<IncomingMaterial>;
    deliveries = results[9] as List<DeliveryRecord>;
    payrollSheets = results[10] as List<PayrollSheet>;
    payrollItems = results[11] as List<PayrollItem>;
    quotes = results[12] as List<QuotePlan>;
    notifyListeners();
  }

  List<PayrollItem> itemsOfSheet(int sheetId) =>
      payrollItems.where((i) => i.sheetId == sheetId).toList();

  // ---------- 汇总统计 ----------
  Summary summaryFor(int from, int to) {
    final inc = incomes.where((i) => i.date >= from && i.date <= to).toList();
    final exp = expenses.where((e) => e.date >= from && e.date <= to).toList();
    final wage = wages.where((w) => w.date >= from && w.date <= to).toList();
    final untaxed = inc.fold<double>(0, (s, i) => s + i.untaxedAmount);
    final taxed = inc.fold<double>(0, (s, i) => s + i.taxedAmount);
    final labor = wage.fold<double>(0, (s, w) => s + w.amount);
    final directNonLabor = exp
        .where((e) => e.category == '耗材' || e.category == '折旧')
        .fold<double>(0, (s, e) => s + e.amount);
    final operating = exp
        .where(
          (e) =>
              e.category != '耗材' && e.category != '折旧' && e.category != '所得税',
        )
        .fold<double>(0, (s, e) => s + e.amount);
    final incomeTax = exp
        .where((e) => e.category == '所得税')
        .fold<double>(0, (s, e) => s + e.amount);
    final direct = labor + directNonLabor;
    final gross = untaxed - direct;
    final opProfit = gross - operating;
    final net = opProfit - incomeTax;
    final margin = untaxed > 0 ? gross / untaxed * 100 : 0.0;
    final netMargin = untaxed > 0 ? net / untaxed * 100 : 0.0;
    final now = DateTime.now().millisecondsSinceEpoch;
    final unpaid = receivables.fold<double>(
      0,
      (s, r) => s + r.amount - r.receivedAmount,
    );
    final overdue = receivables
        .where(
          (r) =>
              r.dueDate > 0 && r.dueDate < now && r.receivedAmount < r.amount,
        )
        .fold<double>(0, (s, r) => s + r.amount - r.receivedAmount);
    return Summary(
      incomeTaxed: taxed,
      incomeUntaxed: untaxed,
      laborCost: labor,
      directCost: direct,
      operatingExpense: operating,
      grossProfit: gross,
      grossMargin: margin,
      operatingProfit: opProfit,
      netProfit: net,
      netMargin: netMargin,
      receivable: unpaid,
      overdue: overdue,
    );
  }

  // ---------- 增删改 ----------
  Future<void> _save(String done, Future<void> Function() op) async {
    await op();
    await reload();
    showToast(done);
  }

  Future<void> saveCustomer(Customer c) =>
      _save('客户已保存', () => repo.saveCustomer(c).then((_) {}));
  Future<void> deleteCustomer(Customer c) =>
      _save('客户已删除', () => repo.deleteCustomer(c));
  Future<void> saveOrder(Order o) =>
      _save('订单已保存', () => repo.saveOrder(o).then((_) {}));
  Future<void> deleteOrder(Order o) =>
      _save('订单已删除', () => repo.deleteOrder(o));
  Future<void> saveDevice(Device d) =>
      _save('设备已保存', () => repo.saveDevice(d).then((_) {}));
  Future<void> deleteDevice(Device d) =>
      _save('设备已删除', () => repo.deleteDevice(d));
  Future<void> saveEmployee(Employee e) =>
      _save('员工已保存', () => repo.saveEmployee(e).then((_) {}));
  Future<void> deleteEmployee(Employee e) =>
      _save('员工已删除', () => repo.deleteEmployee(e));
  Future<void> saveWage(WageRecord w) =>
      _save('工资记录已保存', () => repo.saveWage(w).then((_) {}));
  Future<void> deleteWage(WageRecord w) =>
      _save('工资记录已删除', () => repo.deleteWage(w));
  Future<void> saveIncome(IncomeRecord i) =>
      _save('收入记录已保存', () => repo.saveIncome(i).then((_) {}));
  Future<void> deleteIncome(IncomeRecord i) =>
      _save('收入记录已删除', () => repo.deleteIncome(i));
  Future<void> saveExpense(ExpenseRecord e) =>
      _save('支出记录已保存', () => repo.saveExpense(e).then((_) {}));
  Future<void> deleteExpense(ExpenseRecord e) =>
      _save('支出记录已删除', () => repo.deleteExpense(e));
  Future<void> saveReceivable(Receivable r) =>
      _save('应收记录已保存', () => repo.saveReceivable(r).then((_) {}));
  Future<void> deleteReceivable(Receivable r) =>
      _save('应收记录已删除', () => repo.deleteReceivable(r));
  Future<void> saveIncoming(IncomingMaterial i) =>
      _save('来料记录已保存', () => repo.saveIncoming(i).then((_) {}));
  Future<void> deleteIncoming(IncomingMaterial i) =>
      _save('来料记录已删除', () => repo.deleteIncoming(i));
  Future<void> saveDelivery(DeliveryRecord d) =>
      _save('送货记录已保存', () => repo.saveDelivery(d).then((_) {}));
  Future<void> deleteDelivery(DeliveryRecord d) =>
      _save('送货记录已删除', () => repo.deleteDelivery(d));
  Future<void> savePayrollSheet(PayrollSheet s) =>
      _save('工资表已保存', () => repo.savePayrollSheet(s).then((_) {}));
  Future<void> deletePayrollSheet(PayrollSheet s) =>
      _save('工资表已删除', () => repo.deletePayrollSheet(s));
  Future<void> savePayrollItem(PayrollItem i) =>
      _save('工资行已保存', () => repo.savePayrollItem(i).then((_) {}));
  Future<void> deletePayrollItem(PayrollItem i) =>
      _save('工资行已删除', () => repo.deletePayrollItem(i));
  Future<void> saveQuote(QuotePlan q) =>
      _save('报价方案已保存', () => repo.saveQuote(q).then((_) {}));
  Future<void> deleteQuote(QuotePlan q) =>
      _save('报价方案已删除', () => repo.deleteQuote(q));

  Future<String> nextOrderNo() => repo.nextOrderNo();

  // ---------- 导出 ----------
  Future<void> _export(
    String fileName,
    List<XlsxSheet> sheets,
    String okMsg,
  ) async {
    try {
      final f = await XlsxExporter.generate(fileName, sheets);
      final ok = await XlsxExporter.share(f);
      showToast(ok ? okMsg : '已生成文件，但暂无可打开的应用');
    } catch (e) {
      showToast('导出失败：$e');
    }
  }

  Future<void> exportCustomers() async {
    final rows = customers
        .map(
          (c) => [
            c.code,
            c.name,
            c.contact,
            c.phone,
            c.status,
            c.paymentTermsDays,
            c.vatRate,
            c.note,
          ],
        )
        .toList();
    await _export('客户数据_${XlsxExporter.timestamp()}', [
      XlsxSheet('客户', [
        '编号',
        '公司名称',
        '联系人',
        '电话',
        '状态',
        '账期(天)',
        '税率',
        '备注',
      ], rows),
    ], '客户数据已导出');
  }

  Future<void> exportOrders() async {
    final cust = {for (final c in customers) c.id: c};
    final rows = orders.map((o) {
      final p = Repository.orderProfit(o);
      return [
        o.orderNo,
        cust[o.customerId]?.name ?? '',
        o.productName,
        o.productModel,
        o.unitPrice,
        o.quantity,
        o.completedQuantity,
        o.status,
        p.taxExcludedRevenue.toDouble(),
        p.grossProfit.toDouble(),
        p.netMargin.toDouble(),
      ];
    }).toList();
    await _export('订单数据_${XlsxExporter.timestamp()}', [
      XlsxSheet('订单', [
        '订单号',
        '客户',
        '产品',
        '型号',
        '单价',
        '数量',
        '已完成',
        '状态',
        '未税收入',
        '毛利润',
        '毛利率%',
      ], rows),
    ], '订单数据已导出');
  }

  Future<void> exportWages() async {
    final emp = {for (final e in employees) e.id: e};
    final rows = wages
        .map(
          (w) => [
            w.date,
            emp[w.employeeId]?.name ?? '',
            w.workHours,
            w.overtimeHours,
            w.wageRate,
            w.amount,
            w.note,
          ],
        )
        .toList();
    await _export('工资记录_${XlsxExporter.timestamp()}', [
      XlsxSheet('工资', ['日期', '员工', '工时', '加班', '单价', '工资', '备注'], rows),
    ], '工资记录已导出');
  }

  Future<void> exportPayroll() async {
    final sheetMap = {for (final s in payrollSheets) s.id: s};
    final rows = payrollItems.map((i) {
      final s = sheetMap[i.sheetId];
      return [s?.title ?? '', s?.monthKey ?? '', i.name, i.amount, i.note];
    }).toList();
    await _export('工资表_${XlsxExporter.timestamp()}', [
      XlsxSheet('工资表', ['工资表标题', '月份', '姓名', '工资', '备注'], rows),
    ], '工资表已导出');
  }

  Future<void> exportFinance() async {
    final cust = {for (final c in customers) c.id: c};
    final incSheet = XlsxSheet(
      '收入',
      ['日期', '客户', '订单ID', '含税金额', '未税金额', '税率'],
      incomes
          .map(
            (i) => [
              i.date,
              cust[i.customerId]?.name ?? '',
              i.orderId,
              i.taxedAmount,
              i.untaxedAmount,
              i.vatRate,
            ],
          )
          .toList(),
    );
    final expSheet = XlsxSheet(
      '支出',
      ['日期', '类别', '金额', '订单ID', '备注'],
      expenses
          .map((e) => [e.date, e.category, e.amount, e.orderId, e.note])
          .toList(),
    );
    final arSheet = XlsxSheet(
      '应收',
      ['客户', '订单ID', '开票日', '账期(天)', '到期日', '应收', '已收', '未收'],
      receivables
          .map(
            (r) => [
              cust[r.customerId]?.name ?? '',
              r.orderId,
              r.invoiceDate,
              r.paymentTermsDays,
              r.dueDate,
              r.amount,
              r.receivedAmount,
              r.amount - r.receivedAmount,
            ],
          )
          .toList(),
    );
    await _export('财务明细_${XlsxExporter.timestamp()}', [
      incSheet,
      expSheet,
      arSheet,
    ], '财务明细已导出');
  }

  Future<void> exportMonthlyReport(int from, int to) async {
    final s = summaryFor(from, to);
    final rows = [
      ['含税收入', s.incomeTaxed],
      ['未税收入', s.incomeUntaxed],
      ['人工成本', s.laborCost],
      ['生产成本', s.directCost],
      ['经营费用', s.operatingExpense],
      ['毛利润', s.grossProfit],
      ['毛利率%', s.grossMargin],
      ['经营利润', s.operatingProfit],
      ['估算净利润', s.netProfit],
      ['净利润率%', s.netMargin],
      ['应收账款', s.receivable],
    ];
    await _export('月度利润报表_${XlsxExporter.timestamp()}', [
      XlsxSheet('月度报表', ['指标', '数值'], rows),
    ], '月度报表已导出');
  }

  Future<void> exportLedger() async {
    final cust = {for (final c in customers) c.id: c};
    final rows = Repository.ledgerRows(incoming, deliveries)
        .map(
          (r) => [
            r.monthKey,
            cust[r.customerId]?.name ?? '客户${r.customerId}',
            r.materialNo,
            r.incomingQty,
            r.deliveryQty,
            r.balance,
          ],
        )
        .toList();
    await _export('来料送货台账_${XlsxExporter.timestamp()}', [
      XlsxSheet('台账', ['月份', '客户', '料号', '来料数', '送货数', '结存数'], rows),
    ], '台账已导出');
  }

  /// 生成备份 JSON 并调起系统分享。
  Future<void> exportBackup() async {
    try {
      final payload = BackupManager.buildPayload(
        customers: customers,
        orders: orders,
        devices: devices,
        employees: employees,
        wages: wages,
        incomes: incomes,
        expenses: expenses,
        receivables: receivables,
        quotes: quotes,
        settings: settings,
        incomingMaterials: incoming,
        deliveries: deliveries,
        payrollSheets: payrollSheets,
        payrollItems: payrollItems,
      );
      final dir = await Directory.systemTemp.createTemp('backup');
      final f = File(
        '${dir.path}/factory_backup_${XlsxExporter.timestamp()}.json',
      );
      await f.writeAsString(BackupManager.encode(payload), flush: true);
      await XlsxExporter.share(f, subject: '经营数据备份');
      showToast('备份文件已生成：${f.uri.pathSegments.last}');
    } catch (e) {
      showToast('备份失败：$e');
    }
  }

  Future<void> restoreBackup(Map<String, dynamic> data) async {
    await BackupManager.restore(repo, data);
    await reload();
    showToast('数据恢复完成');
  }

  // ---------- 便捷调用财务引擎（与 Android 版口径一致） ----------
  ProfitResult calcProfitForOrder(Order o) => Repository.orderProfit(o);
  static Dec d(num? v) => v == null ? Dec.zero : Dec.of(v);
}
