import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../data/repository.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

class CustomerScreen extends StatefulWidget {
  final AppState state;
  const CustomerScreen({super.key, required this.state});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '客户档案（${s.customers.length}）',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const Text(
                '快速添加仅需公司名；添加后可在订单中直接引用',
                style: TextStyle(fontSize: 11, color: iosGray),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: GlassButton(
                  text: '＋ 快速添加',
                  expand: true,
                  onTap: () => _openQuickForm(context, s),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GlassButton(
                  text: '＋ 新增客户',
                  expand: true,
                  onTap: () => _openCustomerForm(context, s, null),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: s.customers.isEmpty
              ? const EmptyHint('暂无客户，点击上方按钮添加')
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: s.customers.length,
                  itemBuilder: (context, i) {
                    final c = s.customers[i];
                    final st = Repository.customerStats(
                      c.id,
                      s.orders,
                      s.receivables,
                    );
                    return GlassCard(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      padding: const EdgeInsets.all(12),
                      onTap: () => _openCustomerForm(context, s, c),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${c.code} ${c.name}'.trim(),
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
                                onTap: () => s.deleteCustomer(c),
                              ),
                            ],
                          ),
                          Text(
                            '联系人：${c.contact} ${c.phone}　状态：${c.status}　账期：${c.paymentTermsDays}天',
                            style: const TextStyle(fontSize: 12),
                          ),
                          Text(
                            '订单${st.orderCount}笔　数量${st.totalQty}　累计收入${fmtMoney(st.totalRevenue)}　毛利率${st.avgGrossMargin.toStringAsFixed(1)}%',
                            style: const TextStyle(fontSize: 12),
                          ),
                          Text(
                            '历史利润${fmtMoney(st.totalProfit)}　未收款${fmtMoney(st.unpaid)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: st.unpaid > 0 ? warningOrange : iosGray,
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
            text: '导出客户数据 Excel',
            expand: true,
            onTap: () => s.exportCustomers(),
          ),
        ),
      ],
    );
  }
}

Future<void> _openQuickForm(BuildContext context, AppState s) async {
  String name = '';
  String phone = '';
  String terms = '30';
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => GlassDialogShell(
        title: '快速添加客户',
        onConfirm: () async {
          if (name.trim().isEmpty) {
            showToast('公司名称必填');
            return;
          }
          await s.saveCustomer(
            Customer(
              name: name.trim(),
              phone: phone.trim(),
              paymentTermsDays: int.tryParse(terms) ?? 30,
            ),
          );
          if (ctx.mounted) Navigator.pop(ctx);
        },
        child: Column(
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '仅填公司名即可保存，后续可在完整档案中补充联系人、地址等。',
                style: TextStyle(fontSize: 12, color: iosGray),
              ),
            ),
            AppTextField(
              label: '公司名称 *',
              initial: name,
              onChanged: (v) => setSt(() => name = v),
            ),
            AppTextField(
              label: '电话（选填）',
              initial: phone,
              onChanged: (v) => setSt(() => phone = v),
            ),
            NumberField(
              label: '账期天数',
              initial: terms,
              onChanged: (v) => setSt(() => terms = v),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _openCustomerForm(
  BuildContext context,
  AppState s,
  Customer? editing,
) async {
  String code = editing?.code ?? '';
  String name = editing?.name ?? '';
  String contact = editing?.contact ?? '';
  String phone = editing?.phone ?? '';
  String address = editing?.address ?? '';
  String status = editing?.status ?? '合作中';
  String terms = (editing?.paymentTermsDays ?? 30).toString();
  String invoice = editing?.invoiceRequirement ?? '';
  String vat = (editing?.vatRate ?? 0.13).toString();
  String note = editing?.note ?? '';

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => GlassDialogShell(
        title: editing == null ? '新增客户' : '编辑客户',
        onConfirm: () async {
          if (name.trim().isEmpty) {
            showToast('公司名称必填');
            return;
          }
          await s.saveCustomer(
            Customer(
              id: editing?.id ?? 0,
              code: code,
              name: name,
              contact: contact,
              phone: phone,
              address: address,
              status: status,
              paymentTermsDays: int.tryParse(terms) ?? 30,
              invoiceRequirement: invoice,
              vatRate: double.tryParse(vat) ?? 0.13,
              note: note,
              createdAt: editing?.createdAt,
            ),
          );
          if (ctx.mounted) Navigator.pop(ctx);
        },
        child: Column(
          children: [
            AppTextField(
              label: '客户编号',
              initial: code,
              onChanged: (v) => setSt(() => code = v),
            ),
            AppTextField(
              label: '公司名称 *',
              initial: name,
              onChanged: (v) => setSt(() => name = v),
            ),
            AppTextField(
              label: '联系人',
              initial: contact,
              onChanged: (v) => setSt(() => contact = v),
            ),
            AppTextField(
              label: '电话',
              initial: phone,
              onChanged: (v) => setSt(() => phone = v),
            ),
            AppTextField(
              label: '地址',
              initial: address,
              onChanged: (v) => setSt(() => address = v),
            ),
            AppTextField(
              label: '合作状态',
              initial: status,
              onChanged: (v) => setSt(() => status = v),
            ),
            NumberField(
              label: '付款周期(天)',
              initial: terms,
              onChanged: (v) => setSt(() => terms = v),
            ),
            AppTextField(
              label: '开票要求',
              initial: invoice,
              onChanged: (v) => setSt(() => invoice = v),
            ),
            NumberField(
              label: '税率',
              initial: vat,
              onChanged: (v) => setSt(() => vat = v),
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
