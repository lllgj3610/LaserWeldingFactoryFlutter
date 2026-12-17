import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../export/backup.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

class MineScreen extends StatefulWidget {
  final AppState state;
  final ValueChanged<String> onNavigate;
  const MineScreen({super.key, required this.state, required this.onNavigate});

  @override
  State<MineScreen> createState() => _MineScreenState();
}

class _MineScreenState extends State<MineScreen> {
  BackupResult? validateResult;

  Future<void> _pickBackup() async {
    try {
      const typeGroup = XTypeGroup(label: 'JSON 备份文件', extensions: ['json']);
      final XFile? file = await openFile(acceptedTypeGroups: [typeGroup]);
      if (file == null) return;
      final text = await File(file.path).readAsString();
      final result = BackupManager.validate(text);
      if (!mounted) return;
      setState(() => validateResult = result);
      if (result.ok) {
        final ok = await showConfirmDialog(
          context,
          title: '确认恢复数据',
          message: '此操作将清空当前所有数据并用备份文件覆盖，且不可撤销。'
              '共 ${(result.data!['customers'] as List?)?.length ?? 0} 个客户、'
              '${(result.data!['orders'] as List?)?.length ?? 0} 个订单。建议先手动备份当前数据。',
          confirmText: '确认恢复',
        );
        if (ok == true) {
          await widget.state.restoreBackup(result.data!);
        }
      }
    } catch (e) {
      if (mounted) setState(() => validateResult = BackupResult(false, '读取文件失败：$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final tc = ThemeController.of(context);
    final now = DateTime.now().millisecondsSinceEpoch;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('系统设置',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
          const SizedBox(height: 8),
          const SectionTitle('外观'),
          const Text('主题模式', style: TextStyle(fontSize: 14)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            children: [
              for (final e in [
                [null, '跟随系统'],
                [false, '浅色'],
                [true, '深色'],
              ])
                ChoiceChip(
                  label: Text(e[1] as String, style: const TextStyle(fontSize: 12)),
                  selected: tc.mode == e[0],
                  onSelected: (_) => tc.onModeChanged(e[0] as bool?),
                ),
            ],
          ),
          const SizedBox(height: 6),
          const SectionTitle('客户管理'),
          const Text('添加客户名称后，可在「订单 → 新增订单」中直接选择引用。', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 6),
          GlassButton(
            text: '进入客户管理（新增 / 编辑客户）',
            expand: true,
            onTap: () => widget.onNavigate('customer'),
          ),
          const SectionTitle('数据导出（Excel）'),
          _exportBtn('导出客户数据', s.exportCustomers),
          _exportBtn('导出订单数据', s.exportOrders),
          _exportBtn('导出每日工资记录', s.exportWages),
          _exportBtn('导出月度工资表', s.exportPayroll),
          _exportBtn('导出财务明细', s.exportFinance),
          _exportBtn('导出月度利润报表', () => s.exportMonthlyReport(monthStart(now), now)),
          const SectionTitle('备份与恢复'),
          const Text('数据保存在本机，建议定期备份。恢复前会进行完整性检查，确认后才覆盖现有数据。',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 6),
          _exportBtn('手动备份（导出全部数据）', s.exportBackup),
          _exportBtn('数据恢复（从备份文件）', _pickBackup),
          if (validateResult != null)
            GlassCard(
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    validateResult!.ok ? '校验通过' : '校验失败',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: validateResult!.ok ? profitGreen : lossRed,
                    ),
                  ),
                  Text(validateResult!.message, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          const SectionTitle('关于'),
          const Text('激光焊接工厂经营助手 v3.0', style: TextStyle(fontSize: 13)),
          const SizedBox(height: 4),
          const Text(
            '所有利润核算统一采用未税收入口径；增值税销项税额仅作披露，不作为成本扣除。',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _exportBtn(String text, Future<void> Function() action) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: GlassButton(text: text, expand: true, onTap: action),
    );
  }
}
