# 哈夫币折算器 (HavRate Apple)

**平台版本**：iOS / iPadOS / macOS（当前仓库） ｜ [Android (havrate-android)](https://github.com/HavRate-App/havrate-android)

以下内容由Gemini编写😼

一款基于 **Swift + SwiftUI** 开发的 **iOS / iPadOS / macOS** 原生离线工具应用，用于快速完成哈夫币与人民币金额折算,以及一键生成结构化交易备注。

> 所有折算均在本机离线完成，**不联网、不追踪、不收集任何个人数据**（已内置 `PrivacyInfo.xcprivacy` 隐私清单）；历史记录与偏好设置仅保存在本机 `UserDefaults`。

---

## 功能特性

### 1. 纯币折算
- 极简居中布局，键盘弹起自动收紧视野，按自定义比例（如 `1:53`）实时折算人民币金额。
- 支持 **无 / `K`（千）/ `M`（百万）/ `B`（十亿）** 单位切换与高精度（`Decimal` / `NSDecimalNumber`）计算。
- 一键复制金额或分享完整折算备注。

### 2. 进阶折算与常驻结果栏
- **底部毛玻璃常驻结果栏**：实时展示总价与分项明细，点击即可展开预览完整结构化备注。
- **红皮 & 刀皮**：支持可搜索的模态弹窗多选，快速勾选账号皮肤。
- **保险与特勤处**：支持保险格数、9 格体验卡数量、体力/负重等级及可选潜水中心/洗消舱等级单行快捷菜单选择。
- **特殊物品计价**：支持 **A大子弹（发）**、**六套（套）**、**红弹（组）** 数量与单价录入，自动累加至总价并实时展示小计明细。

### 3. 折算历史
- 复制结果时可自动保存至本地历史（可在设置中关闭），支持搜索与上下文菜单快捷操作。
- 支持自定义历史保留上限，随时回看与再次复制。

### 4. 原生多端体验与个性化设置
- **iOS / iPadOS**：采用原生 4 标签底部导航、等宽数字排版、流畅折叠动画与触觉反馈。
- **macOS**：采用原生 `NavigationSplitView` 侧边栏布局与独立设置窗口，支持快捷键操作（`⌘⇧C` 复制当前结果、`⌘⌥C` 复制完整备注、`⌘⇧R` 重置当前页等）。
- **外观与偏好**：支持 **浅色 / 深色 / 跟随系统** 主题，可自定义默认启动页、默认比例、默认单位、金额精度与取整方式、备注分隔符以及进阶折算默认展开层级。

---

## 环境要求与技术栈

| 项目 | 版本 / 说明 |
| --- | --- |
| 语言与框架 | Swift + SwiftUI（`@Observable` 状态管理） |
| 支持平台 | iOS 17.6+ / iPadOS 17.6+ / macOS |
| 精度计算 | Foundation `Decimal` / `NSDecimalNumber` |
| 本地持久化 | `UserDefaults`（离线存储，启用 App Sandbox） |
| 应用标识 | `com.havoccalc.app` |

---

## 快速开始

### 1. 克隆项目
```bash
git clone https://github.com/HavRate-App/havrate-apple.git
cd havrate-apple
```

### 2. 使用 Xcode 运行
1. 用新版 Xcode 打开 `哈夫币折算器.xcodeproj`。
2. 在 **Signing & Capabilities** 中将 Team 修改为你自己的 Apple Developer 账号（如需真机调试，可按需调整 Bundle Identifier）。
3. 选择 iOS 模拟器、真机或 **My Mac**，按 `⌘R` 编译运行。

### 3. 下载安装包
预编译的 macOS `.dmg` 安装包请前往本仓库的 **Releases** 页面下载（安装包二进制文件不纳入 Git 源码追踪）。

---

## 项目结构

```text
.
├── 哈夫币折算器.xcodeproj               # Xcode 多平台工程配置
├── 哈夫币折算器/
│   ├── MyApp.swift                      # 应用入口、macOS 菜单命令与设置窗口
│   ├── ContentView.swift                # iOS 标签栏 / macOS 侧边栏主布局
│   ├── PrivacyInfo.xcprivacy            # Apple 隐私清单（无追踪、无数据收集）
│   ├── Engine/                          # 高精度折算与备注格式化引擎
│   ├── Models/                          # 枚举、皮肤目录与数据模型
│   ├── Store/                           # 状态管理与本地持久化
│   ├── Views/                           # 各业务页面视图
│   ├── Components/                      # 通用 UI 组件与剪贴板封装
│   ├── Assets.xcassets/                 # 多端图标与主题色资源
│   └── AppIcon.icon/                    # 图标矢量素材
└── README.md
```

---

## 隐私与声明

- 本应用为纯本地离线工具，不收集、不上传任何用户数据。
- 内置皮肤列表与计价选项仅作辅助记录参考，可根据实际行情自定义单价与比例。

---

## 开源协议

本项目基于 [MIT License](LICENSE) 开源。
