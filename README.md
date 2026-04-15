# KittenX

Swift 编写的 iOS 应用工程，采用 CocoaPods 管理依赖。

## Vibe Coding × Cursor

本项目推荐在 **[Cursor](https://cursor.com)** 中以 **Vibe Coding** 的方式迭代：把需求说清楚，让 AI 参与写代码、改结构、补测试与排错，人负责产品方向、架构取舍和 Code Review，而不是从零手写每一行样板。

建议实践：

- **用自然语言描述意图**：功能、边界、期望交互；复杂流程可拆成小步让 AI 逐步实现。
- **让 Cursor 读全仓上下文**：打开工程根目录，必要时用 `@` 引用文件或文档，减少「猜」接口的成本。
- **约定即生产力**：在仓库或全局里维护项目规则（架构偏好、命名、依赖约束），AI 输出会更一致、少返工。
- **小步提交**：每完成一块可运行、可理解的改动就提交，方便回滚与让 AI 基于最新 diff 继续改。

> Vibe Coding 不是「完全交给 AI」，而是 **人机协作、快速试想法、把重复劳动交给工具**；关键决策与质量闸门仍由开发者把控。

## 环境要求

- Xcode（建议当前稳定版）
- CocoaPods
- iOS **12.0+**

## 本地运行

```bash
git clone <仓库地址>
cd <仓库目录>
pod install
```

使用 **`KittenX.xcworkspace`** 打开工程（若已执行 `pod install` 生成 workspace），选择对应 Scheme 运行即可。

## 工程结构（概要）

| 路径 | 说明 |
|------|------|
| `KittenX/` | 应用主 Target源码与资源 |
| `KittenX.xcodeproj` | Xcode 工程 |
| `KittenXTests/` / `KittenXUITests/` | 单元测试 / UI 测试 |
| `Podfile` | CocoaPods 依赖声明 |

## 协议与说明

如需对外分发或协作，请在本仓库中补充许可证（License）及隐私、合规相关说明。
