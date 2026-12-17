import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../finance/dec.dart';
import '../finance/finance_engine.dart';
import 'models.dart';

/// 本地 SQLite 数据库（sqflite），表结构与 Android 版 Room 数据库字段一致。
class Repository {
  static Database? _db;

  static Future<Database> _open() async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'laser_welding_factory.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE customers ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, code TEXT NOT NULL DEFAULT \'\', '
          'name TEXT NOT NULL, contact TEXT NOT NULL DEFAULT \'\', phone TEXT NOT NULL DEFAULT \'\', '
          'address TEXT NOT NULL DEFAULT \'\', status TEXT NOT NULL DEFAULT \'合作中\', '
          'paymentTermsDays INTEGER NOT NULL DEFAULT 30, invoiceRequirement TEXT NOT NULL DEFAULT \'\', '
          'vatRate REAL NOT NULL DEFAULT 0.13, note TEXT NOT NULL DEFAULT \'\', createdAt INTEGER NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE orders ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, orderNo TEXT NOT NULL, customerId INTEGER NOT NULL, '
          'productName TEXT NOT NULL DEFAULT \'\', productModel TEXT NOT NULL DEFAULT \'\', '
          'unitPrice REAL NOT NULL, priceIncludesVat INTEGER NOT NULL DEFAULT 1, vatRate REAL NOT NULL DEFAULT 0.13, '
          'quantity INTEGER NOT NULL, completedQuantity INTEGER NOT NULL DEFAULT 0, '
          'orderDate INTEGER NOT NULL DEFAULT 0, deliveryDate INTEGER NOT NULL DEFAULT 0, '
          'status TEXT NOT NULL DEFAULT \'待生产\', note TEXT NOT NULL DEFAULT \'\', '
          'workerCount INTEGER, hourlyWage REAL, workHours REAL, consumables REAL, depreciation REAL, '
          'discountRate REAL, discountBase TEXT NOT NULL DEFAULT \'UNTAXED_REVENUE\', managementFee REAL, '
          'rent REAL, utilities REAL, repair REAL, otherExpense REAL, incomeTaxRate REAL, '
          'createdAt INTEGER NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE devices ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, code TEXT NOT NULL DEFAULT \'\', name TEXT NOT NULL, '
          'purchaseDate INTEGER NOT NULL DEFAULT 0, originalValue REAL NOT NULL DEFAULT 0, '
          'depreciationYears INTEGER NOT NULL DEFAULT 3, monthlyDepreciation REAL NOT NULL DEFAULT 0, '
          'status TEXT NOT NULL DEFAULT \'正常\')',
        );
        await db.execute(
          'CREATE TABLE employees ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, position TEXT NOT NULL DEFAULT \'\', '
          'wageType TEXT NOT NULL DEFAULT \'HOURLY\', hourlyWage REAL NOT NULL DEFAULT 0, '
          'fixedMonthlyWage REAL NOT NULL DEFAULT 0, pieceRate REAL NOT NULL DEFAULT 0, '
          'hireDate INTEGER NOT NULL DEFAULT 0, status TEXT NOT NULL DEFAULT \'在职\')',
        );
        await db.execute(
          'CREATE TABLE wage_records ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, date INTEGER NOT NULL, employeeId INTEGER NOT NULL, '
          'workHours REAL NOT NULL DEFAULT 0, overtimeHours REAL NOT NULL DEFAULT 0, '
          'wageRate REAL NOT NULL DEFAULT 0, amount REAL NOT NULL, pieceQty INTEGER NOT NULL DEFAULT 0, '
          'note TEXT NOT NULL DEFAULT \'\')',
        );
        await db.execute(
          'CREATE TABLE income_records ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, date INTEGER NOT NULL, customerId INTEGER NOT NULL DEFAULT 0, '
          'orderId INTEGER NOT NULL DEFAULT 0, taxedAmount REAL NOT NULL DEFAULT 0, '
          'untaxedAmount REAL NOT NULL, vatRate REAL NOT NULL DEFAULT 0.13, note TEXT NOT NULL DEFAULT \'\')',
        );
        await db.execute(
          'CREATE TABLE expense_records ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, date INTEGER NOT NULL, category TEXT NOT NULL, '
          'amount REAL NOT NULL, orderId INTEGER NOT NULL DEFAULT 0, note TEXT NOT NULL DEFAULT \'\')',
        );
        await db.execute(
          'CREATE TABLE receivables ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, customerId INTEGER NOT NULL, orderId INTEGER NOT NULL DEFAULT 0, '
          'reconcileDate INTEGER NOT NULL DEFAULT 0, amount REAL NOT NULL, receivedAmount REAL NOT NULL DEFAULT 0, '
          'dueDate INTEGER NOT NULL DEFAULT 0, receivedDate INTEGER NOT NULL DEFAULT 0, '
          'invoiceDate INTEGER NOT NULL DEFAULT 0, paymentTermsDays INTEGER NOT NULL DEFAULT 0, '
          'note TEXT NOT NULL DEFAULT \'\')',
        );
        await db.execute(
          'CREATE TABLE incoming_materials ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, customerId INTEGER NOT NULL, date INTEGER NOT NULL, '
          'monthKey TEXT NOT NULL DEFAULT \'\', materialNo TEXT NOT NULL, quantity INTEGER NOT NULL, '
          'note TEXT NOT NULL DEFAULT \'\', createdAt INTEGER NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE delivery_records ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, customerId INTEGER NOT NULL, date INTEGER NOT NULL, '
          'monthKey TEXT NOT NULL DEFAULT \'\', materialNo TEXT NOT NULL, quantity INTEGER NOT NULL, '
          'note TEXT NOT NULL DEFAULT \'\', createdAt INTEGER NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE payroll_sheets ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, monthKey TEXT NOT NULL, title TEXT NOT NULL, '
          'createdAt INTEGER NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE payroll_items ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, sheetId INTEGER NOT NULL, name TEXT NOT NULL, '
          'amount REAL NOT NULL DEFAULT 0, note TEXT NOT NULL DEFAULT \'\')',
        );
        await db.execute(
          'CREATE TABLE quote_plans ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, createdAt INTEGER NOT NULL, '
          'inputJson TEXT NOT NULL DEFAULT \'\', summary TEXT NOT NULL DEFAULT \'\')',
        );
        await db.execute(
          'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
        );
      },
    );
    return _db!;
  }

  Future<List<Map<String, dynamic>>> _all(
    String table, [
    String order = '',
  ]) async {
    final db = await _open();
    return db.query(table, orderBy: order.isEmpty ? null : order);
  }

  Future<int> _save(String table, Map<String, dynamic> map) async {
    final db = await _open();
    if (map['id'] == null) {
      return db.insert(table, map);
    }
    final id = map['id'] as int;
    await db.update(table, map, where: 'id = ?', whereArgs: [id]);
    return id;
  }

  Future<void> _delete(String table, int id) async {
    final db = await _open();
    await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  // ---------- 读取 ----------
  Future<List<Customer>> loadCustomers() async => (await _all(
    'customers',
    'createdAt DESC',
  )).map(Customer.fromMap).toList();
  Future<List<Order>> loadOrders() async =>
      (await _all('orders', 'createdAt DESC')).map(Order.fromMap).toList();
  Future<List<Device>> loadDevices() async =>
      (await _all('devices', 'id DESC')).map(Device.fromMap).toList();
  Future<List<Employee>> loadEmployees() async =>
      (await _all('employees', 'id DESC')).map(Employee.fromMap).toList();
  Future<List<WageRecord>> loadWages() async => (await _all(
    'wage_records',
    'date DESC',
  )).map(WageRecord.fromMap).toList();
  Future<List<IncomeRecord>> loadIncomes() async => (await _all(
    'income_records',
    'date DESC',
  )).map(IncomeRecord.fromMap).toList();
  Future<List<ExpenseRecord>> loadExpenses() async => (await _all(
    'expense_records',
    'date DESC',
  )).map(ExpenseRecord.fromMap).toList();
  Future<List<Receivable>> loadReceivables() async =>
      (await _all('receivables', 'id DESC')).map(Receivable.fromMap).toList();
  Future<List<IncomingMaterial>> loadIncoming() async => (await _all(
    'incoming_materials',
    'date DESC',
  )).map(IncomingMaterial.fromMap).toList();
  Future<List<DeliveryRecord>> loadDeliveries() async => (await _all(
    'delivery_records',
    'date DESC',
  )).map(DeliveryRecord.fromMap).toList();
  Future<List<PayrollSheet>> loadPayrollSheets() async => (await _all(
    'payroll_sheets',
    'createdAt DESC',
  )).map(PayrollSheet.fromMap).toList();
  Future<List<PayrollItem>> loadPayrollItems() async =>
      (await _all('payroll_items', 'id ASC')).map(PayrollItem.fromMap).toList();
  Future<List<QuotePlan>> loadQuotes() async => (await _all(
    'quote_plans',
    'createdAt DESC',
  )).map(QuotePlan.fromMap).toList();

  // ---------- 写入 ----------
  Future<int> saveCustomer(Customer c) => _save('customers', c.toMap());
  Future<void> deleteCustomer(Customer c) => _delete('customers', c.id);
  Future<int> saveOrder(Order o) => _save('orders', o.toMap());
  Future<void> deleteOrder(Order o) => _delete('orders', o.id);
  Future<int> saveDevice(Device d) => _save('devices', d.toMap());
  Future<void> deleteDevice(Device d) => _delete('devices', d.id);
  Future<int> saveEmployee(Employee e) => _save('employees', e.toMap());
  Future<void> deleteEmployee(Employee e) => _delete('employees', e.id);
  Future<int> saveWage(WageRecord w) => _save('wage_records', w.toMap());
  Future<void> deleteWage(WageRecord w) => _delete('wage_records', w.id);
  Future<int> saveIncome(IncomeRecord i) => _save('income_records', i.toMap());
  Future<void> deleteIncome(IncomeRecord i) => _delete('income_records', i.id);
  Future<int> saveExpense(ExpenseRecord e) =>
      _save('expense_records', e.toMap());
  Future<void> deleteExpense(ExpenseRecord e) =>
      _delete('expense_records', e.id);
  Future<int> saveReceivable(Receivable r) => _save('receivables', r.toMap());
  Future<void> deleteReceivable(Receivable r) => _delete('receivables', r.id);
  Future<int> saveIncoming(IncomingMaterial i) =>
      _save('incoming_materials', i.toMap());
  Future<void> deleteIncoming(IncomingMaterial i) =>
      _delete('incoming_materials', i.id);
  Future<int> saveDelivery(DeliveryRecord d) =>
      _save('delivery_records', d.toMap());
  Future<void> deleteDelivery(DeliveryRecord d) =>
      _delete('delivery_records', d.id);
  Future<int> savePayrollSheet(PayrollSheet s) =>
      _save('payroll_sheets', s.toMap());
  Future<int> savePayrollItem(PayrollItem i) =>
      _save('payroll_items', i.toMap());
  Future<void> deletePayrollItem(PayrollItem i) =>
      _delete('payroll_items', i.id);
  Future<int> saveQuote(QuotePlan q) => _save('quote_plans', q.toMap());
  Future<void> deleteQuote(QuotePlan q) => _delete('quote_plans', q.id);

  /// 恢复备份专用：带原主键插入（REPLACE），保持表间关联。
  Future<void> restoreInsert(String table, Map<String, dynamic> map) async {
    final db = await _open();
    await db.insert(table, map, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deletePayrollSheet(PayrollSheet s) async {
    final db = await _open();
    await db.delete('payroll_items', where: 'sheetId = ?', whereArgs: [s.id]);
    await db.delete('payroll_sheets', where: 'id = ?', whereArgs: [s.id]);
  }

  Future<String> nextOrderNo() async {
    final db = await _open();
    final rows = await db.query(
      'orders',
      columns: ['orderNo'],
      orderBy: 'orderNo DESC',
      limit: 1,
    );
    final last = rows.isEmpty ? '' : (rows.first['orderNo'] ?? '').toString();
    final n = last.isEmpty
        ? 1
        : (int.tryParse(last.replaceFirst('DD', '')) ?? 0) + 1;
    return 'DD${n.toString().padLeft(6, '0')}';
  }

  Future<String> getSetting(String key, String def) async {
    final db = await _open();
    final rows = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isEmpty ? def : rows.first['value'].toString();
  }

  Future<void> setSetting(String key, String value) async {
    final db = await _open();
    await db.insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// 清空全部业务数据（仅恢复备份前调用，由 UI 二次确认后触发）。
  Future<void> clearAll() async {
    final db = await _open();
    const tables = [
      'customers',
      'orders',
      'devices',
      'employees',
      'wage_records',
      'income_records',
      'expense_records',
      'receivables',
      'incoming_materials',
      'delivery_records',
      'payroll_sheets',
      'payroll_items',
      'quote_plans',
      'settings',
    ];
    for (final t in tables) {
      await db.delete(t);
    }
  }

  // ---------- 业务计算（与 Android Repository 一致） ----------

  /// 订单利润：调用统一财务引擎。
  static ProfitResult orderProfit(Order o) {
    return FinanceEngine.calculate(
      ProfitInput(
        unitPrice: Dec.of(o.unitPrice),
        priceMode: o.priceIncludesVat
            ? PriceMode.includingVat
            : PriceMode.excludingVat,
        quantity: o.quantity,
        vatRate: Dec.of(o.vatRate),
        workerCount: o.workerCount,
        hourlyWage: o.hourlyWage == null ? null : Dec.of(o.hourlyWage!),
        workHours: o.workHours == null ? null : Dec.of(o.workHours!),
        consumables: o.consumables == null ? null : Dec.of(o.consumables!),
        depreciation: o.depreciation == null ? null : Dec.of(o.depreciation!),
        discountRate: o.discountRate == null ? null : Dec.of(o.discountRate!),
        discountBase: o.discountBase == 'TAXED_REVENUE'
            ? DiscountBase.taxedRevenue
            : DiscountBase.untaxedRevenue,
        managementFee: o.managementFee == null
            ? null
            : Dec.of(o.managementFee!),
        rent: o.rent == null ? null : Dec.of(o.rent!),
        utilities: o.utilities == null ? null : Dec.of(o.utilities!),
        repair: o.repair == null ? null : Dec.of(o.repair!),
        otherOperatingExpense: o.otherExpense == null
            ? null
            : Dec.of(o.otherExpense!),
        incomeTaxRate: o.incomeTaxRate == null
            ? null
            : Dec.of(o.incomeTaxRate!),
      ),
    );
  }

  static CustomerStats customerStats(
    int customerId,
    List<Order> orders,
    List<Receivable> receivables,
  ) {
    final myOrders = orders.where((o) => o.customerId == customerId).toList();
    var totalQty = 0;
    var totalRevenue = 0.0;
    var totalProfit = 0.0;
    var weightedRevenue = 0.0;
    var weightedMargin = 0.0;
    for (final o in myOrders) {
      final r = orderProfit(o);
      totalQty += o.quantity;
      totalRevenue += r.taxExcludedRevenue.toDouble();
      totalProfit += r.estimatedNetProfit.toDouble();
      weightedRevenue += r.netRevenue.toDouble();
      weightedMargin += r.grossMargin.toDouble() * r.netRevenue.toDouble();
    }
    final avgMargin = weightedRevenue > 0
        ? weightedMargin / weightedRevenue
        : 0.0;
    final unpaid = receivables
        .where((r) => r.customerId == customerId)
        .fold<double>(0, (s, r) => s + r.amount - r.receivedAmount);
    return CustomerStats(
      myOrders.length,
      totalQty,
      totalRevenue,
      totalProfit,
      avgMargin,
      unpaid,
    );
  }

  /// 来料送货台账结存：按「月份+客户+料号」聚合，来料累加、送货递减。
  static List<LedgerRow> ledgerRows(
    List<IncomingMaterial> incoming,
    List<DeliveryRecord> deliveries,
  ) {
    final inc = <String, int>{};
    final del = <String, int>{};
    String key(IncomingMaterial i) =>
        '${i.monthKey}|${i.customerId}|${i.materialNo}';
    String keyD(DeliveryRecord d) =>
        '${d.monthKey}|${d.customerId}|${d.materialNo}';
    for (final i in incoming) {
      inc[key(i)] = (inc[key(i)] ?? 0) + i.quantity;
    }
    for (final d in deliveries) {
      del[keyD(d)] = (del[keyD(d)] ?? 0) + d.quantity;
    }
    final keys = <String>{...inc.keys, ...del.keys};
    final rows = keys.map((k) {
      final parts = k.split('|');
      final i = inc[k] ?? 0;
      final d = del[k] ?? 0;
      return LedgerRow(
        parts[0],
        int.tryParse(parts[1]) ?? 0,
        parts[2],
        i,
        d,
        i - d,
      );
    }).toList();
    rows.sort((a, b) {
      final c1 = b.monthKey.compareTo(a.monthKey);
      if (c1 != 0) return c1;
      final c2 = a.customerId.compareTo(b.customerId);
      if (c2 != 0) return c2;
      return a.materialNo.compareTo(b.materialNo);
    });
    return rows;
  }

  static List<CustomerReceivable> receivablesByCustomer(
    List<Receivable> receivables,
  ) {
    final map = <int, List<Receivable>>{};
    for (final r in receivables) {
      map.putIfAbsent(r.customerId, () => []).add(r);
    }
    final list = map.entries
        .map(
          (e) => CustomerReceivable(
            e.key,
            e.value.fold<double>(0, (s, r) => s + r.amount),
            e.value.fold<double>(0, (s, r) => s + r.amount - r.receivedAmount),
            e.value.length,
          ),
        )
        .toList();
    list.sort((a, b) => b.unreceived.compareTo(a.unreceived));
    return list;
  }

  /// 到期日 = 开票日 + 账期天数。
  static int dueDateFrom(int invoiceDateMillis, int termsDays) =>
      invoiceDateMillis <= 0 ? 0 : invoiceDateMillis + termsDays * 86400000;
}

class CustomerStats {
  final int orderCount;
  final int totalQty;
  final double totalRevenue;
  final double totalProfit;
  final double avgGrossMargin;
  final double unpaid;
  CustomerStats(
    this.orderCount,
    this.totalQty,
    this.totalRevenue,
    this.totalProfit,
    this.avgGrossMargin,
    this.unpaid,
  );
}

class LedgerRow {
  final String monthKey;
  final int customerId;
  final String materialNo;
  final int incomingQty;
  final int deliveryQty;
  final int balance;
  LedgerRow(
    this.monthKey,
    this.customerId,
    this.materialNo,
    this.incomingQty,
    this.deliveryQty,
    this.balance,
  );
}

class CustomerReceivable {
  final int customerId;
  final double taxableTotal;
  final double unreceived;
  final int count;
  CustomerReceivable(
    this.customerId,
    this.taxableTotal,
    this.unreceived,
    this.count,
  );
}
