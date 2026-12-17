/// 所有业务实体。字段命名与 Android 版（Room/Gson）完全一致，
/// 以保证 JSON 备份文件在 Android / iOS 之间可以互相导入。
library;

int _i(dynamic v, [int fallback = 0]) {
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is bool) return v ? 1 : 0;
  return int.tryParse(v.toString()) ?? fallback;
}

double _d(dynamic v, [double fallback = 0]) {
  if (v == null) return fallback;
  if (v is num) return v.toDouble();
  if (v is bool) return v ? 1 : 0;
  return double.tryParse(v.toString()) ?? fallback;
}

int? _ni(dynamic v) => v == null ? null : _i(v);
double? _nd(dynamic v) => v == null ? null : _d(v);
String _s(dynamic v, [String fallback = '']) => v == null ? fallback : v.toString();

bool _b(dynamic v, [bool fallback = true]) {
  if (v == null) return fallback;
  if (v is bool) return v;
  if (v is num) return v != 0;
  return v.toString() == 'true' || v.toString() == '1';
}

class Customer {
  int id;
  String code;
  String name;
  String contact;
  String phone;
  String address;
  String status;
  int paymentTermsDays;
  String invoiceRequirement;
  double vatRate;
  String note;
  int createdAt;

  Customer({
    this.id = 0,
    this.code = '',
    required this.name,
    this.contact = '',
    this.phone = '',
    this.address = '',
    this.status = '合作中',
    this.paymentTermsDays = 30,
    this.invoiceRequirement = '',
    this.vatRate = 0.13,
    this.note = '',
    int? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  factory Customer.fromMap(Map<String, dynamic> m) => Customer(
        id: _i(m['id']),
        code: _s(m['code']),
        name: _s(m['name']),
        contact: _s(m['contact']),
        phone: _s(m['phone']),
        address: _s(m['address']),
        status: _s(m['status'], '合作中'),
        paymentTermsDays: _i(m['paymentTermsDays'], 30),
        invoiceRequirement: _s(m['invoiceRequirement']),
        vatRate: _d(m['vatRate'], 0.13),
        note: _s(m['note']),
        createdAt: _i(m['createdAt']) == 0 ? DateTime.now().millisecondsSinceEpoch : _i(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'id': id == 0 ? null : id,
        'code': code,
        'name': name,
        'contact': contact,
        'phone': phone,
        'address': address,
        'status': status,
        'paymentTermsDays': paymentTermsDays,
        'invoiceRequirement': invoiceRequirement,
        'vatRate': vatRate,
        'note': note,
        'createdAt': createdAt,
      };
}

class Order {
  int id;
  String orderNo;
  int customerId;
  String productName;
  String productModel;
  double unitPrice;
  bool priceIncludesVat;
  double vatRate;
  int quantity;
  int completedQuantity;
  int orderDate;
  int deliveryDate;
  String status;
  String note;
  int? workerCount;
  double? hourlyWage;
  double? workHours;
  double? consumables;
  double? depreciation;
  double? discountRate;
  String discountBase;
  double? managementFee;
  double? rent;
  double? utilities;
  double? repair;
  double? otherExpense;
  double? incomeTaxRate;
  int createdAt;

  Order({
    this.id = 0,
    required this.orderNo,
    required this.customerId,
    this.productName = '',
    this.productModel = '',
    this.unitPrice = 0,
    this.priceIncludesVat = true,
    this.vatRate = 0.13,
    this.quantity = 0,
    this.completedQuantity = 0,
    this.orderDate = 0,
    this.deliveryDate = 0,
    this.status = '待生产',
    this.note = '',
    this.workerCount,
    this.hourlyWage,
    this.workHours,
    this.consumables,
    this.depreciation,
    this.discountRate,
    this.discountBase = 'UNTAXED_REVENUE',
    this.managementFee,
    this.rent,
    this.utilities,
    this.repair,
    this.otherExpense,
    this.incomeTaxRate,
    int? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  factory Order.fromMap(Map<String, dynamic> m) => Order(
        id: _i(m['id']),
        orderNo: _s(m['orderNo']),
        customerId: _i(m['customerId']),
        productName: _s(m['productName']),
        productModel: _s(m['productModel']),
        unitPrice: _d(m['unitPrice']),
        priceIncludesVat: _b(m['priceIncludesVat'], true),
        vatRate: _d(m['vatRate'], 0.13),
        quantity: _i(m['quantity']),
        completedQuantity: _i(m['completedQuantity']),
        orderDate: _i(m['orderDate']),
        deliveryDate: _i(m['deliveryDate']),
        status: _s(m['status'], '待生产'),
        note: _s(m['note']),
        workerCount: _ni(m['workerCount']),
        hourlyWage: _nd(m['hourlyWage']),
        workHours: _nd(m['workHours']),
        consumables: _nd(m['consumables']),
        depreciation: _nd(m['depreciation']),
        discountRate: _nd(m['discountRate']),
        discountBase: _s(m['discountBase'], 'UNTAXED_REVENUE'),
        managementFee: _nd(m['managementFee']),
        rent: _nd(m['rent']),
        utilities: _nd(m['utilities']),
        repair: _nd(m['repair']),
        otherExpense: _nd(m['otherExpense']),
        incomeTaxRate: _nd(m['incomeTaxRate']),
        createdAt: _i(m['createdAt']) == 0 ? DateTime.now().millisecondsSinceEpoch : _i(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'id': id == 0 ? null : id,
        'orderNo': orderNo,
        'customerId': customerId,
        'productName': productName,
        'productModel': productModel,
        'unitPrice': unitPrice,
        'priceIncludesVat': priceIncludesVat ? 1 : 0,
        'vatRate': vatRate,
        'quantity': quantity,
        'completedQuantity': completedQuantity,
        'orderDate': orderDate,
        'deliveryDate': deliveryDate,
        'status': status,
        'note': note,
        'workerCount': workerCount,
        'hourlyWage': hourlyWage,
        'workHours': workHours,
        'consumables': consumables,
        'depreciation': depreciation,
        'discountRate': discountRate,
        'discountBase': discountBase,
        'managementFee': managementFee,
        'rent': rent,
        'utilities': utilities,
        'repair': repair,
        'otherExpense': otherExpense,
        'incomeTaxRate': incomeTaxRate,
        'createdAt': createdAt,
      };
}

class Device {
  int id;
  String code;
  String name;
  int purchaseDate;
  double originalValue;
  int depreciationYears;
  double monthlyDepreciation;
  String status;

  Device({
    this.id = 0,
    this.code = '',
    required this.name,
    this.purchaseDate = 0,
    this.originalValue = 0,
    this.depreciationYears = 3,
    this.monthlyDepreciation = 0,
    this.status = '正常',
  });

  factory Device.fromMap(Map<String, dynamic> m) => Device(
        id: _i(m['id']),
        code: _s(m['code']),
        name: _s(m['name']),
        purchaseDate: _i(m['purchaseDate']),
        originalValue: _d(m['originalValue']),
        depreciationYears: _i(m['depreciationYears'], 3),
        monthlyDepreciation: _d(m['monthlyDepreciation']),
        status: _s(m['status'], '正常'),
      );

  Map<String, dynamic> toMap() => {
        'id': id == 0 ? null : id,
        'code': code,
        'name': name,
        'purchaseDate': purchaseDate,
        'originalValue': originalValue,
        'depreciationYears': depreciationYears,
        'monthlyDepreciation': monthlyDepreciation,
        'status': status,
      };
}

class Employee {
  int id;
  String name;
  String position;
  String wageType;
  double hourlyWage;
  double fixedMonthlyWage;
  double pieceRate;
  int hireDate;
  String status;

  Employee({
    this.id = 0,
    required this.name,
    this.position = '',
    this.wageType = 'HOURLY',
    this.hourlyWage = 0,
    this.fixedMonthlyWage = 0,
    this.pieceRate = 0,
    this.hireDate = 0,
    this.status = '在职',
  });

  factory Employee.fromMap(Map<String, dynamic> m) => Employee(
        id: _i(m['id']),
        name: _s(m['name']),
        position: _s(m['position']),
        wageType: _s(m['wageType'], 'HOURLY'),
        hourlyWage: _d(m['hourlyWage']),
        fixedMonthlyWage: _d(m['fixedMonthlyWage']),
        pieceRate: _d(m['pieceRate']),
        hireDate: _i(m['hireDate']),
        status: _s(m['status'], '在职'),
      );

  Map<String, dynamic> toMap() => {
        'id': id == 0 ? null : id,
        'name': name,
        'position': position,
        'wageType': wageType,
        'hourlyWage': hourlyWage,
        'fixedMonthlyWage': fixedMonthlyWage,
        'pieceRate': pieceRate,
        'hireDate': hireDate,
        'status': status,
      };
}

class WageRecord {
  int id;
  int date;
  int employeeId;
  double workHours;
  double overtimeHours;
  double wageRate;
  double amount;
  int pieceQty;
  String note;

  WageRecord({
    this.id = 0,
    required this.date,
    required this.employeeId,
    this.workHours = 0,
    this.overtimeHours = 0,
    this.wageRate = 0,
    required this.amount,
    this.pieceQty = 0,
    this.note = '',
  });

  factory WageRecord.fromMap(Map<String, dynamic> m) => WageRecord(
        id: _i(m['id']),
        date: _i(m['date']),
        employeeId: _i(m['employeeId']),
        workHours: _d(m['workHours']),
        overtimeHours: _d(m['overtimeHours']),
        wageRate: _d(m['wageRate']),
        amount: _d(m['amount']),
        pieceQty: _i(m['pieceQty']),
        note: _s(m['note']),
      );

  Map<String, dynamic> toMap() => {
        'id': id == 0 ? null : id,
        'date': date,
        'employeeId': employeeId,
        'workHours': workHours,
        'overtimeHours': overtimeHours,
        'wageRate': wageRate,
        'amount': amount,
        'pieceQty': pieceQty,
        'note': note,
      };
}

class IncomeRecord {
  int id;
  int date;
  int customerId;
  int orderId;
  double taxedAmount;
  double untaxedAmount;
  double vatRate;
  String note;

  IncomeRecord({
    this.id = 0,
    required this.date,
    this.customerId = 0,
    this.orderId = 0,
    this.taxedAmount = 0,
    required this.untaxedAmount,
    this.vatRate = 0.13,
    this.note = '',
  });

  factory IncomeRecord.fromMap(Map<String, dynamic> m) => IncomeRecord(
        id: _i(m['id']),
        date: _i(m['date']),
        customerId: _i(m['customerId']),
        orderId: _i(m['orderId']),
        taxedAmount: _d(m['taxedAmount']),
        untaxedAmount: _d(m['untaxedAmount']),
        vatRate: _d(m['vatRate'], 0.13),
        note: _s(m['note']),
      );

  Map<String, dynamic> toMap() => {
        'id': id == 0 ? null : id,
        'date': date,
        'customerId': customerId,
        'orderId': orderId,
        'taxedAmount': taxedAmount,
        'untaxedAmount': untaxedAmount,
        'vatRate': vatRate,
        'note': note,
      };
}

class ExpenseRecord {
  int id;
  int date;
  String category;
  double amount;
  int orderId;
  String note;

  ExpenseRecord({
    this.id = 0,
    required this.date,
    required this.category,
    required this.amount,
    this.orderId = 0,
    this.note = '',
  });

  factory ExpenseRecord.fromMap(Map<String, dynamic> m) => ExpenseRecord(
        id: _i(m['id']),
        date: _i(m['date']),
        category: _s(m['category']),
        amount: _d(m['amount']),
        orderId: _i(m['orderId']),
        note: _s(m['note']),
      );

  Map<String, dynamic> toMap() => {
        'id': id == 0 ? null : id,
        'date': date,
        'category': category,
        'amount': amount,
        'orderId': orderId,
        'note': note,
      };
}

class Receivable {
  int id;
  int customerId;
  int orderId;
  int reconcileDate;
  double amount;
  double receivedAmount;
  int dueDate;
  int receivedDate;
  int invoiceDate;
  int paymentTermsDays;
  String note;

  Receivable({
    this.id = 0,
    required this.customerId,
    this.orderId = 0,
    this.reconcileDate = 0,
    required this.amount,
    this.receivedAmount = 0,
    this.dueDate = 0,
    this.receivedDate = 0,
    this.invoiceDate = 0,
    this.paymentTermsDays = 0,
    this.note = '',
  });

  factory Receivable.fromMap(Map<String, dynamic> m) => Receivable(
        id: _i(m['id']),
        customerId: _i(m['customerId']),
        orderId: _i(m['orderId']),
        reconcileDate: _i(m['reconcileDate']),
        amount: _d(m['amount']),
        receivedAmount: _d(m['receivedAmount']),
        dueDate: _i(m['dueDate']),
        receivedDate: _i(m['receivedDate']),
        invoiceDate: _i(m['invoiceDate']),
        paymentTermsDays: _i(m['paymentTermsDays']),
        note: _s(m['note']),
      );

  Map<String, dynamic> toMap() => {
        'id': id == 0 ? null : id,
        'customerId': customerId,
        'orderId': orderId,
        'reconcileDate': reconcileDate,
        'amount': amount,
        'receivedAmount': receivedAmount,
        'dueDate': dueDate,
        'receivedDate': receivedDate,
        'invoiceDate': invoiceDate,
        'paymentTermsDays': paymentTermsDays,
        'note': note,
      };
}

class IncomingMaterial {
  int id;
  int customerId;
  int date;
  String monthKey;
  String materialNo;
  int quantity;
  String note;
  int createdAt;

  IncomingMaterial({
    this.id = 0,
    required this.customerId,
    required this.date,
    this.monthKey = '',
    required this.materialNo,
    required this.quantity,
    this.note = '',
    int? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  factory IncomingMaterial.fromMap(Map<String, dynamic> m) => IncomingMaterial(
        id: _i(m['id']),
        customerId: _i(m['customerId']),
        date: _i(m['date']),
        monthKey: _s(m['monthKey']),
        materialNo: _s(m['materialNo']),
        quantity: _i(m['quantity']),
        note: _s(m['note']),
        createdAt: _i(m['createdAt']) == 0 ? DateTime.now().millisecondsSinceEpoch : _i(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'id': id == 0 ? null : id,
        'customerId': customerId,
        'date': date,
        'monthKey': monthKey,
        'materialNo': materialNo,
        'quantity': quantity,
        'note': note,
        'createdAt': createdAt,
      };
}

class DeliveryRecord {
  int id;
  int customerId;
  int date;
  String monthKey;
  String materialNo;
  int quantity;
  String note;
  int createdAt;

  DeliveryRecord({
    this.id = 0,
    required this.customerId,
    required this.date,
    this.monthKey = '',
    required this.materialNo,
    required this.quantity,
    this.note = '',
    int? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  factory DeliveryRecord.fromMap(Map<String, dynamic> m) => DeliveryRecord(
        id: _i(m['id']),
        customerId: _i(m['customerId']),
        date: _i(m['date']),
        monthKey: _s(m['monthKey']),
        materialNo: _s(m['materialNo']),
        quantity: _i(m['quantity']),
        note: _s(m['note']),
        createdAt: _i(m['createdAt']) == 0 ? DateTime.now().millisecondsSinceEpoch : _i(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'id': id == 0 ? null : id,
        'customerId': customerId,
        'date': date,
        'monthKey': monthKey,
        'materialNo': materialNo,
        'quantity': quantity,
        'note': note,
        'createdAt': createdAt,
      };
}

class PayrollSheet {
  int id;
  String monthKey;
  String title;
  int createdAt;

  PayrollSheet({this.id = 0, required this.monthKey, required this.title, int? createdAt})
      : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  factory PayrollSheet.fromMap(Map<String, dynamic> m) => PayrollSheet(
        id: _i(m['id']),
        monthKey: _s(m['monthKey']),
        title: _s(m['title']),
        createdAt: _i(m['createdAt']) == 0 ? DateTime.now().millisecondsSinceEpoch : _i(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'id': id == 0 ? null : id,
        'monthKey': monthKey,
        'title': title,
        'createdAt': createdAt,
      };
}

class PayrollItem {
  int id;
  int sheetId;
  String name;
  double amount;
  String note;

  PayrollItem({this.id = 0, required this.sheetId, required this.name, this.amount = 0, this.note = ''});

  factory PayrollItem.fromMap(Map<String, dynamic> m) => PayrollItem(
        id: _i(m['id']),
        sheetId: _i(m['sheetId']),
        name: _s(m['name']),
        amount: _d(m['amount']),
        note: _s(m['note']),
      );

  Map<String, dynamic> toMap() => {
        'id': id == 0 ? null : id,
        'sheetId': sheetId,
        'name': name,
        'amount': amount,
        'note': note,
      };
}

class QuotePlan {
  int id;
  String name;
  int createdAt;
  String inputJson;
  String summary;

  QuotePlan({this.id = 0, required this.name, int? createdAt, this.inputJson = '', this.summary = ''})
      : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  factory QuotePlan.fromMap(Map<String, dynamic> m) => QuotePlan(
        id: _i(m['id']),
        name: _s(m['name']),
        createdAt: _i(m['createdAt']) == 0 ? DateTime.now().millisecondsSinceEpoch : _i(m['createdAt']),
        inputJson: _s(m['inputJson']),
        summary: _s(m['summary']),
      );

  Map<String, dynamic> toMap() => {
        'id': id == 0 ? null : id,
        'name': name,
        'createdAt': createdAt,
        'inputJson': inputJson,
        'summary': summary,
      };
}

class Setting {
  String key;
  String value;

  Setting({required this.key, required this.value});

  factory Setting.fromMap(Map<String, dynamic> m) => Setting(key: _s(m['key']), value: _s(m['value']));

  Map<String, dynamic> toMap() => {'key': key, 'value': value};
}
