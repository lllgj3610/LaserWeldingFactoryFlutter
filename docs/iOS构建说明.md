# 激光焊接工厂经营助手 —— iOS 构建与安装说明（含全能签证书方案）

> **先明确一点**：iOS 的 App 二进制（Runner.app / IPA 本体）必须由 macOS + Xcode 编译，
> 当前 Linux 环境没有 Apple 工具链，**无法在这里直接产出 IPA**；
> 全能签、Sideloadly 这类工具只负责「签名 / 重签」，不能替代编译器。
> 因此流程分成两步：**① 云端 macOS 编译出未签名 IPA → ② 用全能签 + 你的证书签名安装**。

## 方案一：GitHub Actions 云端编译未签名 IPA + 全能签签名（无 Mac 推荐）

仓库里已内置工作流 `.github/workflows/ios-unsigned.yml`，运行后会产出**未签名 IPA**，
正好可以直接丢进全能签用你自己的证书重签。

### 第一步：云端生成未签名 IPA（约 10 分钟）

1. 在 GitHub 新建一个仓库（公开/私有都可以），把 `LaserWeldingFactoryFlutter` 整个目录推送上去。
   - 注意要包含隐藏目录 `.github/`（工作流在里面）和 `ios/`、`pubspec.yaml`。
   - 用 GitHub Desktop 或命令行 `git push` 均可；如果用网页上传，请确认 `.github/workflows/ios-unsigned.yml` 已上传。
2. 推送后构建会自动触发；以后也可以在仓库 **Actions → 构建 iOS 未签名 IPA → Run workflow** 手动触发。
3. 等构建变绿后，在该次运行页面底部 **Artifacts** 下载 `ios-unsigned-ipa`（zip，解压得到
   `LaserWeldingFactoryAssistant-v3.0.2-unsigned.ipa`）。

> 免费额度：公开仓库不扣分钟数；私有仓库每月 2000 分钟，macOS 按 10 倍计费，一次构建约消耗 100~150 分钟额度。
> 如果 GitHub 不方便，也可用 **Codemagic**（免费额度，macOS 云端构建，直接下载 IPA）或找一台 Mac 按下文「方案三」构建。

### 第二步：全能签签名安装（你的证书派上用场）

1. **把 IPA 传到 iPhone**：电脑下载后 AirDrop / 微信「文件传输助手」/ QQ 发给手机，
   在手机「文件」App 里能看到的那个 `.ipa` 即可；也可以在 iPhone Safari 登录 GitHub 下载。
2. **导入证书**：打开全能签 → 证书/签名管理 → 导入你的证书。
   - 个人/企业开发者证书：需要 `.p12`（含密码）+ `.mobileprovision` 描述文件；
   - 企业签名证书（已打包好的证书文件）：直接导入对应证书文件即可；
   - 确认证书**未过期**；Ad Hoc / 个人开发者证书的描述文件需已登记你 iPhone 的 UDID。
3. **签名**：选择「签名」→ 选中 `LaserWeldingFactoryAssistant-v3.0.2-unsigned.ipa` → 选择刚导入的证书。
4. **Bundle ID（关键）**：
   - 本工程 Bundle ID 为 `com.laserwelding.factory`；
   - 若你的描述文件是通配符（如 `com.xxx.*`）或正好允许 `com.laserwelding.factory`，**不要改 Bundle ID**，直接签；
   - 若描述文件只允许别的固定 Bundle ID，在全能签里把 Bundle ID 改成描述文件允许的那个再签。
   - ⚠️ 一旦改了 Bundle ID，iOS 会当成另一个 App，旧数据不继承；请先在旧版「我的 → 手动备份」导出 JSON，装好新版后用「数据恢复」导入。
5. **安装**：签名完成后在全能签里点安装；如提示「未受信任的开发者」，到
   `设置 → 通用 → VPN 与设备管理` 信任对应证书。
6. **续期**：个人证书通常 1 年有效，企业证书可能掉签。证书过期后重新导入新证书、对同一 IPA 重签安装即可；
   只要 Bundle ID 不变，覆盖安装**不会丢数据**（数据仍建议定期用「手动备份」导出 JSON 留底）。

> 全程无需电脑数据线、无需 Sideloadly、无需 Apple ID 自签；你现有的全能签证书即可完成签名。

## 方案二：用 Apple ID 自签（没有全能签证书时的备选）

- **Windows 电脑**：安装 [Sideloadly](https://sideloadly.io/) → 连接 iPhone → 拖入未签名 IPA → 填 Apple ID → Start。
- 免费 Apple ID 签名 **7 天过期**，过期需重装（数据不丢）；长期使用需 Apple Developer Program（$99/年）。

## 方案三：有 Mac 时本地构建

```bash
cd LaserWeldingFactoryFlutter
flutter pub get
flutter build ios --release --no-codesign        # 产物：build/ios/iphoneos/Runner.app
```

- 想直接得到未签名 IPA：把 `build/ios/iphoneos/Runner.app` 放进 `Payload/` 文件夹，
  `zip -qry LaserWeldingFactoryAssistant-unsigned.ipa Payload` 即可（macOS 终端自带 zip）。
- 想用 Xcode 直接装真机：`open ios/Runner.xcworkspace` → Runner → Signing & Capabilities →
  选择你的 Team → 连接 iPhone 运行。
- 要上 TestFlight / App Store：`flutter build ipa --release`。

## 工程信息

| 项 | 值 |
|---|---|
| Bundle ID（iOS / Android 统一） | `com.laserwelding.factory` |
| 显示名称 | 激光焊接工厂经营助手 |
| 版本 | 3.0.2（iOS build 5） |
| 最低 iOS 版本 | iOS 15.0 |
| 依赖管理 | Flutter 3.50 默认 Swift Package Manager（纯 SPM，**不要添加 Podfile**，否则会报 Podfile.lock 不同步） |
| App 图标 | 已替换为「Laser」文字图标（`ios/Runner/Assets.xcassets/AppIcon.appiconset`） |

## 数据互通

iOS 版与 Android 版使用同一套 SQLite 字段与 JSON 备份格式：
Android 版「我的 → 手动备份」生成的 JSON 可发到 iPhone，在 iOS 版「我的 → 数据恢复」导入
客户、订单、应收、来料送货台账、工资表等全部历史数据；反之亦然。

## 常见问题

- **云端构建失败怎么办？** 打开失败的步骤看日志，常见为插件最低系统版本或 Pod 安装问题，
  把报错日志发我即可调整工程配置。
- **为什么不能直接在这里给我 IPA？** 本环境是 Linux，没有 Xcode / iOS SDK / actool 等 Apple 工具链，
  也无法运行签名；工程代码已完整写好并通过对等逻辑的单元测试，只差 macOS 编译这一步。
