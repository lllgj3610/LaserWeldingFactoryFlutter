# 激光焊接工厂经营助手（Flutter 跨平台版）

面向小型激光焊接来料加工厂的经营管理 App，**一套 Dart 代码同时支持 Android 与 iOS**。
界面遵循 **iOS 原生设计语言（Human Interface Guidelines）**：浅色 `#F2F2F7` / 深色纯黑的分组背景、纯白 `#FFFFFF` / 深灰 `#1C1C1E` 卡片、系统蓝 `#007AFF`、系统灰与发丝分隔线，颜色简洁克制；交互带完整动效（页面切换淡入上滑、二级页推入、底栏图标弹跳、按钮与卡片按压缩放、指标数值切换、弹窗缩放弹出、主题平滑过渡），并配有 iOS 分段控件与滚轮日期选择器。业务逻辑与原 Android 原生版逐条对齐，数据格式（SQLite 字段、JSON 备份）完全兼容。

## 功能一览

| 模块 | 内容 |
|---|---|
| 首页 | 今天/昨天/本月/上月/近7天/近30天/近90天/近12月/自定义日期区间；核心指标（含税/未税收入、人工、生产成本、毛利润、毛利率、经营利润、净利润、净利润率、应收账款、逾期提醒）；客户/员工/设备/报表快捷入口 |
| 利润 | ① 快速利润计算：收入、人工、直接生产成本、商务折让、经营费用、所得税全链路实时计算，附**可追溯计算明细**与「未设置项」提示；② 保本与报价测算：每日/每小时保本产量、目标毛利率所需产量、最低合理加工单价、正向/反向测算，可保存报价方案 |
| 订单 | 订单列表（客户筛选、订单利润实时预估、亏损预警）、新增/编辑订单（含成本参数与实时利润预览）、导出订单 Excel；**来料送货台账**：同月同料号来料累加、送货递减、结存=来料−送货、按月筛选、导出台账 Excel |
| 财务 | 收入 / 支出 / 应收 / 工资表 四个标签：收入新增（含税自动折算未税）、支出分类、应收账款（客户未结余额、含税合计、账期、到期日自动推算、逾期状态）、月度工资表（自定义标题如"12月工资表"、按月份查询历史、添加员工姓名与工资、导出） |
| 我的 | 主题模式（跟随系统/浅色/深色）、客户管理入口、6 类 Excel 数据导出、JSON 手动备份与数据恢复（完整性校验 + 二次确认）、关于 v3.0 |
| 二级页面 | 客户档案（快速添加仅需公司名 / 完整档案 / 累计统计）、员工管理（员工档案 + 每日工资记录）、设备管理、经营报表（客户/订单/员工排名与经营问题自动提示） |
| 技术底座 | Flutter 3.50 + sqflite 本地 SQLite（离线可用）、自研 Dec 定点十进制财务引擎（等价 BigDecimal）、自研 OOXML XLSX 导出、跨平台 JSON 备份、浅色/深色模式（跟随系统/手动切换）、iOS 原生简洁主题与动效、中文 iOS 本地化 |

## 目录结构

```
lib/
├── main.dart                    # 入口：主题切换、底部 5 标签导航、二级页面路由
├── finance/
│   ├── dec.dart                 # 定点十进制数（BigInt，1e8 缩放，四舍五入 HALF_UP）
│   └── finance_engine.dart      # 统一财务计算引擎（唯一公式来源）
├── data/
│   ├── models.dart              # 14 张表对应的实体模型
│   └── repository.dart          # sqflite 数据访问 + 客户统计 / 台账聚合 / 应收汇总
├── state/app_state.dart         # ChangeNotifier 全局状态 + 导出/备份
├── export/
│   ├── xlsx.dart                # 真 XLSX（OOXML）生成与系统分享
│   └── backup.dart              # JSON 备份导出、校验、恢复
└── ui/
    ├── theme.dart               # iOS 主题配色（浅色/深色语义色）与系统背景
    ├── widgets.dart             # GlassCard / GlassButton / 输入框 / 弹窗 / 日期工具
    └── screens/                 # home / profit / order / finance / mine / customer / employee / device / report
test/
├── finance_engine_test.dart     # 15 项财务公式测试
└── ledger_test.dart             # 3 项台账逻辑测试
```

## 运行与构建

### Android

```bash
flutter pub get
flutter test                 # 18/18 通过
flutter build apk --debug    # 产物：build/app/outputs/flutter-apk/app-debug.apk
```

### iOS

见 [docs/iOS构建说明.md](docs/iOS构建说明.md)（含**无 Mac 时的 GitHub Actions 云端 macOS 构建未签名 IPA + 全能签/ Sideloadly 签名安装**完整步骤）。

## 版本

- App 版本：**3.0.0**（Android versionCode 3 / iOS build 3）
- 包名 / Bundle ID：`com.laserwelding.factory`
- 应用名：激光焊接工厂经营助手
- App 图标：深蓝渐变 + 居中 "Laser" 艺术字 + 青色激光束（已生成 Android 五档 mipmap 与 iOS 全套 AppIcon）

## 与原 Android 原生版的兼容性

- 数据库字段名、类型逐一对应（`customers / orders / devices / employees / wage_records / income_records / expense_records / receivables / incoming_materials / delivery_records / payroll_sheets / payroll_items / quote_plans / settings`）。
- JSON 备份格式一致：Android 版「我的 → 手动备份」导出的文件可在本 App「我的 → 数据恢复」直接导入，反之亦然。
- 财务口径一致：未税收入为核算基准，增值税销项仅披露不重复扣除；未填写成本项按 0 参与但保留「未设置」标记。
