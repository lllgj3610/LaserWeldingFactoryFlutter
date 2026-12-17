import 'dart:convert';

import '../data/models.dart';
import '../data/repository.dart';

class BackupResult {
  final bool ok;
  final String message;
  final Map<String, dynamic>? data;
  BackupResult(this.ok, this.message, [this.data]);
}

/// 备份与恢复：单个 JSON 文件，格式与 Android 版完全一致，可跨平台互相导入。
class BackupManager {
  static const String appId = 'laser-welding-factory';

  static Map<String, dynamic> buildPayload({
    required List<Customer> customers,
    required List<Order> orders,
    required List<Device> devices,
    required List<Employee> employees,
    required List<WageRecord> wages,
    required List<IncomeRecord> incomes,
    required List<ExpenseRecord> expenses,
    required List<Receivable> receivables,
    required List<QuotePlan> quotes,
    required List<Setting> settings,
    required List<IncomingMaterial> incomingMaterials,
    required List<DeliveryRecord> deliveries,
    required List<PayrollSheet> payrollSheets,
    required List<PayrollItem> payrollItems,
  }) {
    List<Map<String, dynamic>> conv(List list) => list
        .map((e) => (e as dynamic).toMap() as Map<String, dynamic>)
        .toList();
    return {
      'version': 1,
      'app': appId,
      'exportedAt': DateTime.now().millisecondsSinceEpoch,
      'customers': conv(customers),
      'orders': conv(orders),
      'devices': conv(devices),
      'employees': conv(employees),
      'wages': conv(wages),
      'incomes': conv(incomes),
      'expenses': conv(expenses),
      'receivables': conv(receivables),
      'quotes': conv(quotes),
      'settings': conv(settings),
      'incomingMaterials': conv(incomingMaterials),
      'deliveries': conv(deliveries),
      'payrollSheets': conv(payrollSheets),
      'payrollItems': conv(payrollItems),
    };
  }

  static String encode(Map<String, dynamic> payload) =>
      const JsonEncoder.withIndent('  ').convert(payload);

  /// 仅校验、不写入。恢复必须由用户在二次确认后触发。
  static BackupResult validate(String text) {
    try {
      final dynamic decoded = jsonDecode(text);
      if (decoded is! Map) return BackupResult(false, '文件内容不是有效的备份格式');
      final data = Map<String, dynamic>.from(decoded);
      if (data['app'] != appId) return BackupResult(false, '不是本应用的有效备份文件');
      if (data['version'] != 1)
        return BackupResult(false, '备份版本不兼容：${data['version']}');
      final orders = (data['orders'] as List?) ?? const [];
      final customers = (data['customers'] as List?) ?? const [];
      final custIds = customers.map((c) => (c as Map)['id']).toSet();
      final badOrder = orders.any((o) {
        final m = o as Map;
        return (m['orderNo'] ?? '').toString().isEmpty ||
            ((m['customerId'] as num?)?.toInt() ?? 0) <= 0;
      });
      if (badOrder) return BackupResult(false, '订单数据存在缺失字段，已停止恢复以防数据损坏');
      final orphanCount = orders
          .where((o) => !custIds.contains((o as Map)['customerId']))
          .length;
      final buf = StringBuffer()
        ..write('校验通过。包含：客户 ${customers.length}、订单 ${orders.length}、')
        ..write('设备 ${((data['devices'] as List?) ?? const []).length}、')
        ..write('员工 ${((data['employees'] as List?) ?? const []).length}、')
        ..write('工资 ${((data['wages'] as List?) ?? const []).length}、')
        ..write('收入 ${((data['incomes'] as List?) ?? const []).length}、')
        ..write('支出 ${((data['expenses'] as List?) ?? const []).length}、')
        ..write('应收 ${((data['receivables'] as List?) ?? const []).length}、')
        ..write(
          '来料 ${((data['incomingMaterials'] as List?) ?? const []).length}、',
        )
        ..write('送货 ${((data['deliveries'] as List?) ?? const []).length}、')
        ..write(
          '工资表 ${((data['payrollSheets'] as List?) ?? const []).length}（明细 ${((data['payrollItems'] as List?) ?? const []).length}）条记录。',
        );
      if (orphanCount > 0) buf.write('\n注意：$orphanCount 条订单未找到对应客户档案。');
      return BackupResult(true, buf.toString(), data);
    } catch (e) {
      return BackupResult(false, '解析失败：$e');
    }
  }

  /// 清空旧数据并写入备份（调用前必须已获得用户确认）。
  static Future<void> restore(
    Repository repo,
    Map<String, dynamic> data,
  ) async {
    await repo.clearAll();
    List<Map<String, dynamic>> listOf(String key) =>
        ((data[key] as List?) ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

    for (final m in listOf('customers')) {
      await repo.restoreInsert('customers', Customer.fromMap(m).toMap());
    }
    for (final m in listOf('orders')) {
      await repo.restoreInsert('orders', Order.fromMap(m).toMap());
    }
    for (final m in listOf('devices')) {
      await repo.restoreInsert('devices', Device.fromMap(m).toMap());
    }
    for (final m in listOf('employees')) {
      await repo.restoreInsert('employees', Employee.fromMap(m).toMap());
    }
    for (final m in listOf('wages')) {
      await repo.restoreInsert('wage_records', WageRecord.fromMap(m).toMap());
    }
    for (final m in listOf('incomes')) {
      await repo.restoreInsert(
        'income_records',
        IncomeRecord.fromMap(m).toMap(),
      );
    }
    for (final m in listOf('expenses')) {
      await repo.restoreInsert(
        'expense_records',
        ExpenseRecord.fromMap(m).toMap(),
      );
    }
    for (final m in listOf('receivables')) {
      await repo.restoreInsert('receivables', Receivable.fromMap(m).toMap());
    }
    for (final m in listOf('quotes')) {
      await repo.restoreInsert('quote_plans', QuotePlan.fromMap(m).toMap());
    }
    for (final m in listOf('incomingMaterials')) {
      await repo.restoreInsert(
        'incoming_materials',
        IncomingMaterial.fromMap(m).toMap(),
      );
    }
    for (final m in listOf('deliveries')) {
      await repo.restoreInsert(
        'delivery_records',
        DeliveryRecord.fromMap(m).toMap(),
      );
    }
    for (final m in listOf('payrollSheets')) {
      await repo.restoreInsert(
        'payroll_sheets',
        PayrollSheet.fromMap(m).toMap(),
      );
    }
    for (final m in listOf('payrollItems')) {
      await repo.restoreInsert('payroll_items', PayrollItem.fromMap(m).toMap());
    }
    for (final m in listOf('settings')) {
      final s = Setting.fromMap(m);
      await repo.setSetting(s.key, s.value);
    }
  }
}
