import 'package:flutter_test/flutter_test.dart';
import 'package:laser_welding_factory_app/data/models.dart';
import 'package:laser_welding_factory_app/data/repository.dart';

IncomingMaterial inc(String mk, int cid, String no) =>
    IncomingMaterial(customerId: cid, date: 1764547200000, monthKey: mk, materialNo: no, quantity: 1);

DeliveryRecord del(String mk, int cid, String no) =>
    DeliveryRecord(customerId: cid, date: 1764547200000, monthKey: mk, materialNo: no, quantity: 1);

void main() {
  test('同一月份同一料号来料累加送货递减', () {
    final incoming = [inc('2026-12', 1, 'MAT-A'), inc('2026-12', 1, 'MAT-A'), inc('2026-12', 1, 'MAT-A')];
    final deliveries = [del('2026-12', 1, 'MAT-A'), del('2026-12', 1, 'MAT-A')];
    final rows = Repository.ledgerRows(incoming, deliveries);
    expect(rows.length, 1);
    expect(rows.first.incomingQty, 3);
    expect(rows.first.deliveryQty, 2);
    expect(rows.first.balance, 1);
  });

  test('不同料号客户月份互不混淆', () {
    final incoming = [
      inc('2026-12', 1, 'MAT-A'), inc('2026-12', 1, 'MAT-A'),
      inc('2026-12', 2, 'MAT-A'), inc('2026-11', 1, 'MAT-A'),
    ];
    final rows = Repository.ledgerRows(incoming, []);
    expect(rows.length, 3);
    int bal(String mk, int cid, String no) =>
        rows.firstWhere((r) => r.monthKey == mk && r.customerId == cid && r.materialNo == no).balance;
    expect(bal('2026-12', 1, 'MAT-A'), 2);
    expect(bal('2026-12', 2, 'MAT-A'), 1);
    expect(bal('2026-11', 1, 'MAT-A'), 1);
  });

  test('送货多于来料时结存为负', () {
    final rows = Repository.ledgerRows([inc('2026-12', 1, 'MAT-A')], [del('2026-12', 1, 'MAT-A'), del('2026-12', 1, 'MAT-A')]);
    expect(rows.first.balance, -1);
  });
}
