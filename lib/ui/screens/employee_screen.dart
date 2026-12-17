import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

class EmployeeScreen extends StatefulWidget {
  final AppState state;
  const EmployeeScreen({super.key, required this.state});

  @override
  State<EmployeeScreen> createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final empMap = {for (final e in s.employees) e.id: e};
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: IosSegmentedControl(
            labels: const ['员工档案', '每日工资记录'],
            index: tab,
            onChanged: (i) => setState(() => tab = i),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: tab == 0
              ? Row(
                  children: [
                    Expanded(
                      child: GlassButton(
                        text: '＋ 仅加姓名',
                        expand: true,
                        onTap: () => _openQuickForm(context, s),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GlassButton(
                        text: '＋ 新增员工',
                        expand: true,
                        onTap: () => _openEmployeeForm(context, s, null),
                      ),
                    ),
                  ],
                )
              : GlassButton(
                  text: '＋ 新增工资记录',
                  expand: true,
                  onTap: () => _openWageForm(context, s, null),
                ),
        ),
        Expanded(
          child: tab == 0
              ? (s.employees.isEmpty
                    ? const EmptyHint('暂无员工，点击上方按钮添加')
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 8),
                        itemCount: s.employees.length,
                        itemBuilder: (context, i) {
                          final e = s.employees[i];
                          final wt = e.wageType == 'HOURLY'
                              ? '计时 ${e.hourlyWage}/小时'
                              : (e.wageType == 'FIXED'
                                    ? '固定 ${e.fixedMonthlyWage}/月'
                                    : '计件 ${e.pieceRate}/件');
                          return GlassCard(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            padding: const EdgeInsets.all(12),
                            onTap: () => _openEmployeeForm(context, s, e),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${e.name}　${e.position}',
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
                                      onTap: () => s.deleteEmployee(e),
                                    ),
                                  ],
                                ),
                                Text(
                                  '$wt　入职${fmtDate(e.hireDate)}　${e.status}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          );
                        },
                      ))
              : Column(
                  children: [
                    Expanded(
                      child: s.wages.isEmpty
                          ? const EmptyHint('暂无工资记录')
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 8),
                              itemCount: s.wages.length,
                              itemBuilder: (context, i) {
                                final w = s.wages[i];
                                return GlassCard(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  padding: const EdgeInsets.all(12),
                                  onTap: () => _openWageForm(context, s, w),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${fmtDate(w.date)}　${empMap[w.employeeId]?.name ?? ''}　工时${w.workHours} 加班${w.overtimeHours}',
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      ),
                                      Text(
                                        fmtMoney(w.amount),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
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
                        text: '导出工资记录 Excel',
                        expand: true,
                        onTap: () => s.exportWages(),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

Future<void> _openQuickForm(BuildContext context, AppState s) async {
  String name = '';
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => GlassDialogShell(
        title: '仅添加姓名',
        onConfirm: () async {
          if (name.trim().isEmpty) {
            showToast('姓名必填');
            return;
          }
          await s.saveEmployee(Employee(name: name.trim()));
          if (ctx.mounted) Navigator.pop(ctx);
        },
        child: Column(
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '仅填姓名即可建档，工资方式默认计时，可在完整档案中修改。',
                style: TextStyle(fontSize: 12, color: iosGray),
              ),
            ),
            AppTextField(
              label: '员工姓名 *',
              initial: name,
              onChanged: (v) => setSt(() => name = v),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _openEmployeeForm(
  BuildContext context,
  AppState s,
  Employee? editing,
) async {
  String name = editing?.name ?? '';
  String position = editing?.position ?? '';
  String wageType = editing?.wageType ?? 'HOURLY';
  String hourly = (editing?.hourlyWage ?? 0.0).toString();
  String fixed = (editing?.fixedMonthlyWage ?? 0.0).toString();
  String piece = (editing?.pieceRate ?? 0.0).toString();
  String hire = fmtDate(editing?.hireDate ?? 0);
  String status = editing?.status ?? '在职';

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => GlassDialogShell(
        title: editing == null ? '新增员工' : '编辑员工',
        onConfirm: () async {
          if (name.trim().isEmpty) {
            showToast('姓名必填');
            return;
          }
          await s.saveEmployee(
            Employee(
              id: editing?.id ?? 0,
              name: name,
              position: position,
              wageType: wageType,
              hourlyWage: double.tryParse(hourly) ?? 0,
              fixedMonthlyWage: double.tryParse(fixed) ?? 0,
              pieceRate: double.tryParse(piece) ?? 0,
              hireDate: parseDate(hire),
              status: status,
            ),
          );
          if (ctx.mounted) Navigator.pop(ctx);
        },
        child: Column(
          children: [
            AppTextField(
              label: '姓名 *',
              initial: name,
              onChanged: (v) => setSt(() => name = v),
            ),
            AppTextField(
              label: '岗位',
              initial: position,
              onChanged: (v) => setSt(() => position = v),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 2),
              child: Row(
                children: [
                  const Text('工资方式', style: TextStyle(fontSize: 13)),
                  const SizedBox(width: 8),
                  for (final e in [
                    ['HOURLY', '计时'],
                    ['FIXED', '固定'],
                    ['PIECE', '计件'],
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: ChoiceChip(
                        label: Text(e[1], style: const TextStyle(fontSize: 12)),
                        selected: wageType == e[0],
                        onSelected: (_) => setSt(() => wageType = e[0]),
                      ),
                    ),
                ],
              ),
            ),
            NumberField(
              label: '每小时工资',
              initial: hourly,
              onChanged: (v) => setSt(() => hourly = v),
            ),
            NumberField(
              label: '固定月工资',
              initial: fixed,
              onChanged: (v) => setSt(() => fixed = v),
            ),
            NumberField(
              label: '计件单价',
              initial: piece,
              onChanged: (v) => setSt(() => piece = v),
            ),
            AppTextField(
              label: '入职日期',
              initial: hire,
              onChanged: (v) => setSt(() => hire = v),
            ),
            AppTextField(
              label: '状态',
              initial: status,
              onChanged: (v) => setSt(() => status = v),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _openWageForm(
  BuildContext context,
  AppState s,
  WageRecord? editing,
) async {
  final employees = s.employees;
  String date = fmtDate(editing?.date ?? DateTime.now().millisecondsSinceEpoch);
  String emp =
      (editing?.employeeId ?? (employees.isNotEmpty ? employees.first.id : 0))
          .toString();
  String hours = (editing?.workHours ?? 8.0).toString();
  String overtime = (editing?.overtimeHours ?? 0.0).toString();
  String rate = (editing?.wageRate ?? 0.0).toString();
  String amount = (editing?.amount ?? 0.0).toString();
  String pieceQty = (editing?.pieceQty ?? 0).toString();
  String note = editing?.note ?? '';

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) {
        final selected = employees
            .where((e) => e.id.toString() == emp)
            .toList();
        return GlassDialogShell(
          title: editing == null ? '新增工资记录' : '编辑工资记录',
          onConfirm: () async {
            final eid = int.tryParse(emp) ?? 0;
            if (eid == 0) {
              showToast('请选择员工');
              return;
            }
            await s.saveWage(
              WageRecord(
                id: editing?.id ?? 0,
                date: parseDate(date),
                employeeId: eid,
                workHours: double.tryParse(hours) ?? 0,
                overtimeHours: double.tryParse(overtime) ?? 0,
                wageRate: double.tryParse(rate) ?? 0,
                amount: double.tryParse(amount) ?? 0,
                pieceQty: int.tryParse(pieceQty) ?? 0,
                note: note,
              ),
            );
            if (ctx.mounted) Navigator.pop(ctx);
          },
          child: Column(
            children: [
              AppTextField(
                label: '工作日期',
                initial: date,
                onChanged: (v) => setSt(() => date = v),
              ),
              AppDropdown<Employee>(
                label: '员工',
                value: selected.isEmpty ? null : selected.first,
                items: employees,
                display: (e) => e.name,
                onChanged: (e) => setSt(() => emp = e.id.toString()),
              ),
              NumberField(
                label: '工作时间',
                initial: hours,
                onChanged: (v) => setSt(() => hours = v),
              ),
              NumberField(
                label: '加班时间',
                initial: overtime,
                onChanged: (v) => setSt(() => overtime = v),
              ),
              NumberField(
                label: '工资单价',
                initial: rate,
                onChanged: (v) => setSt(() => rate = v),
              ),
              NumberField(
                label: '当日工资 *',
                initial: amount,
                onChanged: (v) => setSt(() => amount = v),
              ),
              NumberField(
                label: '计件数量',
                initial: pieceQty,
                onChanged: (v) => setSt(() => pieceQty = v),
              ),
              AppTextField(
                label: '备注',
                initial: note,
                onChanged: (v) => setSt(() => note = v),
              ),
            ],
          ),
        );
      },
    ),
  );
}
