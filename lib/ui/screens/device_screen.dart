import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

class DeviceScreen extends StatefulWidget {
  final AppState state;
  const DeviceScreen({super.key, required this.state});

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '激光焊接设备（${s.devices.length}）',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              GlassButton(
                text: '＋ 新增设备',
                onTap: () => _openDeviceForm(context, s, null),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: s.devices.isEmpty
              ? const EmptyHint('暂无设备，点击「＋ 新增设备」添加')
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 12),
                  itemCount: s.devices.length,
                  itemBuilder: (context, i) {
                    final d = s.devices[i];
                    return GlassCard(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      padding: const EdgeInsets.all(12),
                      onTap: () => _openDeviceForm(context, s, d),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${d.code} ${d.name}'.trim(),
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
                                onTap: () => s.deleteDevice(d),
                              ),
                            ],
                          ),
                          Text(
                            '购买${fmtDate(d.purchaseDate)}　原值${fmtMoney(d.originalValue)}　折旧${d.depreciationYears}年　月折旧${fmtMoney(d.monthlyDepreciation)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          Text(
                            '状态：${d.status}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

Future<void> _openDeviceForm(
  BuildContext context,
  AppState s,
  Device? editing,
) async {
  String code = editing?.code ?? '';
  String name = editing?.name ?? '';
  String purchase = fmtDate(editing?.purchaseDate ?? 0);
  String value = (editing?.originalValue ?? 0.0).toString();
  String years = (editing?.depreciationYears ?? 3).toString();
  String monthly = (editing?.monthlyDepreciation ?? 0.0).toString();
  String status = editing?.status ?? '正常';

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => GlassDialogShell(
        title: editing == null ? '新增设备' : '编辑设备',
        onConfirm: () async {
          if (name.trim().isEmpty) {
            showToast('设备名称必填');
            return;
          }
          await s.saveDevice(
            Device(
              id: editing?.id ?? 0,
              code: code,
              name: name,
              purchaseDate: parseDate(purchase),
              originalValue: double.tryParse(value) ?? 0,
              depreciationYears: int.tryParse(years) ?? 3,
              monthlyDepreciation: double.tryParse(monthly) ?? 0,
              status: status,
            ),
          );
          if (ctx.mounted) Navigator.pop(ctx);
        },
        child: Column(
          children: [
            AppTextField(
              label: '设备编号',
              initial: code,
              onChanged: (v) => setSt(() => code = v),
            ),
            AppTextField(
              label: '设备名称 *',
              initial: name,
              onChanged: (v) => setSt(() => name = v),
            ),
            AppTextField(
              label: '购买日期',
              initial: purchase,
              onChanged: (v) => setSt(() => purchase = v),
            ),
            NumberField(
              label: '设备原值',
              initial: value,
              onChanged: (v) => setSt(() => value = v),
            ),
            NumberField(
              label: '折旧年限(年)',
              initial: years,
              onChanged: (v) => setSt(() => years = v),
            ),
            NumberField(
              label: '每月折旧金额',
              initial: monthly,
              onChanged: (v) => setSt(() => monthly = v),
            ),
            AppTextField(
              label: '设备状态',
              initial: status,
              onChanged: (v) => setSt(() => status = v),
            ),
          ],
        ),
      ),
    ),
  );
}
