# StructuredLayout

[English](README.md) | 简体中文

[![CI](https://github.com/swifter09/StructuredLayout/actions/workflows/ci.yml/badge.svg)](https://github.com/swifter09/StructuredLayout/actions/workflows/ci.yml)
![Swift 5.9+](https://img.shields.io/badge/Swift-5.9%2B-F05138?logo=swift&logoColor=white)
![iOS 14+](https://img.shields.io/badge/iOS-14%2B-000000?logo=apple)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

> 不迁移 SwiftUI，让现有 UIKit / SnapKit 工程获得 SwiftUI-like 的结构化布局能力。

## 为什么选择 StructuredLayout？

- 面向已经集成 SnapKit 的存量工程，可以按页面渐进接入。
- 在仓库的复杂 Profile Card 示例中，布局代码从 **48 行降到 29 行，减少 39.6%**。
- `Row/Column/HStack/VStack` 让代码结构直接反映页面结构。
- 使用 `UILayoutGuide` 表达布局边界，不增加布局容器 UIView。
- 不替换 SnapKit，特殊关系继续使用 `snp.makeConstraints`。
- 核心 Package 零第三方依赖。
- 相比 SnapKit，实测布局安装增量约 **0.076 ms/卡片**。

> 39.6% 是仓库代表性示例的结果，不代表所有页面；Benchmark 是特定环境快照，不是跨设备承诺。

![StructuredLayout 与 SnapKit 渲染相同界面](Docs/Images/structured-vs-snapkit.gif)

面向 UIKit/SnapKit 存量工程的结构化声明式布局层。它使用 `Row`、`Column`、`ZStack` 和 `Spacer` 描述界面结构，最终生成原生 Auto Layout 约束。

核心目标：

- 减少重复的 `addSubview` 和相邻约束代码。
- 让代码结构直接对应页面结构。
- 不创建额外的容器 `UIView`。
- 不替换 SnapKit，可以在同一个页面继续使用 `view.snp.makeConstraints`。
- 不依赖 Yoga，也不引入其他第三方库。

> 当前版本是第一个 MVP，API 在 1.0 前可能调整。

## Requirements

- iOS 14+
- Swift 5.9+
- Xcode 15+

## Installation

### Swift Package Manager

在 Xcode 中选择：

```text
File → Add Package Dependencies
```

然后输入仓库地址。发布到 GitHub 后可以使用：

```swift
.package(
    url: "https://github.com/swifter09/StructuredLayout.git",
    from: "0.1.5"
)
```

本地开发阶段可以在 Xcode 中选择 `Add Local...`，指向当前 `StructuredLayout` 目录。

## Quick Start

```swift
import UIKit
import SnapKit
import StructuredLayout

final class ProfileView: UIView {
    private let avatarView = UIImageView()
    private let nameLabel = UILabel()
    private let detailLabel = UILabel()
    private let actionButton = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)

        sl.layout(pinTo: .safeArea) {
            Row(spacing: 12, alignment: .center) {
                avatarView.size(48)

                Column(spacing: 4) {
                    nameLabel
                    detailLabel
                }
                .expand()

                actionButton
            }
            .padding(16)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
```

这里不需要手动调用 `addSubview`。`Row` 和 `Column` 只是布局描述，不会出现在 `subviews` 中；嵌套布局使用轻量的 `UILayoutGuide` 表达逻辑边界。

## SwiftUI-like, UIKit-native

StructuredLayout 的表层 API 有意保持 SwiftUI 式的结构化表达：

| StructuredLayout | SwiftUI concept |
| --- | --- |
| `Row` / `HStack` | `HStack` |
| `Column` / `VStack` | `VStack` |
| `ZStack` | `ZStack` |
| `Spacer` | `Spacer` |
| `.padding()` / `.size()` / `.expand()` | View modifiers |
| Result Builder 中的 `if` / `for` | `ViewBuilder` 中的条件和集合 |

但它不是 SwiftUI 的运行时：StructuredLayout 操作已有的 `UIView`，一次性生成 Auto Layout 约束；它没有值类型 `View`、状态驱动重绘、布局树 Diff、Environment 或 View Identity。准确定位是 **SwiftUI-like structural layout DSL for UIKit**，用于渐进式改善 UIKit/SnapKit 工程，而不是在 UIKit 上重造 SwiftUI。

`HStack` 和 `VStack` 分别是 `Row` 和 `Column` 的等价别名，共享同一套布局节点、约束生成和性能特征。团队可以继续使用更通用的 `Row/Column`，也可以选择更熟悉的 SwiftUI 命名：

```swift
view.sl.layout {
    VStack(spacing: 12) {
        titleLabel

        HStack(spacing: 8, alignment: .center) {
            avatarView.size(40)
            detailLabel.expand()
            actionButton
        }
    }
    .padding(16)
}
```

## Example App

仓库包含一个可直接运行的 UIKit App：

```text
Examples/StructuredLayoutExample/StructuredLayoutExample.xcodeproj
```

它通过本地 Swift Package 引用当前源码，覆盖 Safe Area、嵌套 `Row` / `Column`、`ZStack`、`Spacer`、`equalSize`、`expand` 和布局树诊断。直接用 Xcode 打开并运行即可，不需要安装 XcodeGen；只有修改 `project.yml` 后才需要重新生成工程。

![StructuredLayout Example showing switchable StructuredLayout and SnapKit implementations](Docs/Images/example-comparison.png)

## Code Size Comparison

Example 中包含同一个复杂 Profile Card 的两份可编译实现：一份只使用 SnapKit，一份使用 StructuredLayout。两者使用完全相同的 10 个业务 UIView，也都没有为了布局增加容器 UIView：

| Implementation | Layout LOC | Manual `addSubview` | Reduction |
| --- | ---: | --- | ---: |
| [SnapKit only](Examples/StructuredLayoutExample/StructuredLayoutExample/Comparison/SnapKitProfileCardView.swift) | 48 | Required | Baseline |
| [StructuredLayout](Examples/StructuredLayoutExample/StructuredLayoutExample/Comparison/StructuredProfileCardView.swift) | 29 | Not required | **39.6% fewer lines** |

### SnapKit Only — 48 Lines

```swift
elements.allViews.forEach(addSubview)

elements.nameLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
elements.detailLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

elements.bannerView.snp.makeConstraints { make in
    make.top.leading.trailing.equalToSuperview()
    make.height.equalTo(84)
}
elements.bannerTitle.snp.makeConstraints { make in
    make.edges.equalTo(elements.bannerView)
}
elements.avatarView.snp.makeConstraints { make in
    make.top.equalTo(elements.bannerView.snp.bottom).offset(12)
    make.leading.equalToSuperview().offset(16)
    make.size.equalTo(64)
}
elements.nameLabel.snp.makeConstraints { make in
    make.top.equalTo(elements.avatarView).offset(6)
    make.leading.equalTo(elements.avatarView.snp.trailing).offset(12)
    make.trailing.equalTo(elements.followButton.snp.leading).offset(-12)
}
elements.detailLabel.snp.makeConstraints { make in
    make.top.equalTo(elements.nameLabel.snp.bottom).offset(4)
    make.leading.trailing.equalTo(elements.nameLabel)
    make.bottom.lessThanOrEqualTo(elements.avatarView)
}
elements.followButton.snp.makeConstraints { make in
    make.centerY.equalTo(elements.avatarView)
    make.trailing.equalToSuperview().offset(-16)
}
elements.divider.snp.makeConstraints { make in
    make.top.equalTo(elements.avatarView.snp.bottom).offset(12)
    make.leading.trailing.equalToSuperview().inset(16)
    make.height.equalTo(1)
}
elements.postsLabel.snp.makeConstraints { make in
    make.top.equalTo(elements.divider.snp.bottom).offset(12)
    make.leading.equalToSuperview().offset(16)
    make.bottom.equalToSuperview().offset(-16)
}
elements.followersLabel.snp.makeConstraints { make in
    make.top.bottom.width.equalTo(elements.postsLabel)
    make.leading.equalTo(elements.postsLabel.snp.trailing).offset(8)
}
elements.followingLabel.snp.makeConstraints { make in
    make.top.bottom.width.equalTo(elements.postsLabel)
    make.leading.equalTo(elements.followersLabel.snp.trailing).offset(8)
    make.trailing.equalToSuperview().offset(-16)
}
```

### StructuredLayout — 29 Lines

```swift
handle = sl.layout {
    Column(spacing: 12) {
        ZStack(alignment: .fill) {
            elements.bannerView
            elements.bannerTitle
        }
        .height(84)

        Row(spacing: 12, alignment: .center) {
            elements.avatarView.size(64)

            Column(spacing: 4) {
                elements.nameLabel
                elements.detailLabel
            }
            .expand()

            elements.followButton
        }
        .padding(.horizontal, 16)

        elements.divider.height(1).padding(.horizontal, 16)

        Row(spacing: 8, distribution: .equalSize) {
            elements.postsLabel
            elements.followersLabel
            elements.followingLabel
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
    }
}
```

行数统计范围由两份源码中的 `comparison-layout-start/end` 标记定义，只计算非空、非注释的布局代码。公共的视图创建、文本、字体和颜色配置位于 [`ProfileCardElements.swift`](Examples/StructuredLayoutExample/StructuredLayoutExample/Comparison/ProfileCardElements.swift)，不计入任何一方。Example App 顶部的 segmented control 可以在 StructuredLayout 和 SnapKit 两种实现间实时切换。

## Performance Benchmark

`StructuredLayoutBenchmarks` 是独立的 XCTest 性能测试 Target，对比：

- StructuredLayout：构建 DSL、安装约束并执行一次布局。
- SnapKit：构建 SnapKit DSL、安装等价约束并执行一次布局。
- Native Auto Layout：为相同的 8 个业务 UIView 手写等价约束并执行一次布局。

每次测量创建 100 张代表性卡片，采集耗时、CPU 和内存指标：

### Latest Result

2026-07-15，Debug / iPhone 17 Simulator / iOS 26.5 的一次实测结果：

| Implementation | 100 cards | Per card | Physical memory delta |
| --- | ---: | ---: | ---: |
| Native Auto Layout | 39.5 ms | 0.395 ms | 495 KB |
| SnapKit 6.0.0 | 48.7 ms | 0.487 ms | 485 KB |
| StructuredLayout | 56.4 ms | 0.564 ms | 482 KB |

StructuredLayout 相比 SnapKit 的布局安装增量约为 **0.076 ms / 卡片**；相比 Native Auto Layout 约为 **0.169 ms / 卡片**。内存差异处于本次测量噪声范围内。

![XCTest benchmark output showing Native Auto Layout, SnapKit and StructuredLayout measurements](Docs/Images/benchmark-results.png)

<details>
<summary>Run the benchmark locally</summary>

```bash
cd Benchmarks
xcodebuild \
  -scheme StructuredLayoutBenchmarks-Package \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  test \
  -only-testing:StructuredLayoutBenchmarks
```

请把设备名称替换成你本机已有的 Simulator。

</details>

Benchmark 使用独立的 [`Benchmarks/Package.swift`](Benchmarks/Package.swift) 引入 SnapKit；核心 StructuredLayout Package 仍然不包含任何第三方依赖。基准源码、完整结果和解释见 [`Benchmarks/README.md`](Benchmarks/README.md)。

Benchmark 的目标是持续观察抽象成本和性能回归，而不是证明 DSL 比原生 Auto Layout 更快。真实结论应以目标 App、Release 配置和真机数据为准。

## Continue Using SnapKit

结构化布局负责主要排列，特殊关系继续使用 SnapKit：

```swift
sl.layout {
    Column {
        headerView
        contentView.expand()
        footerView
    }
}

floatingButton.snp.makeConstraints {
    $0.trailing.bottom.equalTo(safeAreaLayoutGuide).inset(16)
}
```

请避免 StructuredLayout 与业务 SnapKit 同时给同一个 View 创建互相冲突的尺寸或位置约束。

## Layout Targets

```swift
view.sl.layout(pinTo: .edges) { ... }
view.sl.layout(pinTo: .safeArea) { ... }
view.sl.layout(pinTo: .layoutMargins) { ... }
view.sl.layout(pinTo: .readableContent) { ... }
view.sl.layout(pinTo: .guide(customGuide)) { ... }
```

`pinTo` 决定整棵布局树的外部边界，`.padding(...)` 决定业务内容的内部留白。

## LayoutHandle

静态布局不需要保存返回值：

```swift
view.sl.layout {
    Column { contentView }
}
```

需要控制约束生命周期时可以保存：

```swift
private var layoutHandle: LayoutHandle?

layoutHandle = view.sl.layout {
    Column { contentView }
}

layoutHandle?.deactivate()
layoutHandle?.activate()
layoutHandle?.uninstall()
```

`uninstall()` 默认保留业务 UIView，只移除该次安装创建的约束和 `UILayoutGuide`。
`uninstall()` 是终态；如果之后还需要布局，应重新调用 `sl.layout` 创建新的 Handle。

## Current API

- `Row`
- `Column`
- `HStack`（`Row` alias）
- `VStack`（`Column` alias）
- `ZStack`
- `Spacer`
- `padding`
- `width` / `height` / `size`
- `minWidth` / `maxWidth` / `minHeight` / `maxHeight`
- `aspectRatio`
- `expand`
- `natural` / `equalSize`
- 条件和 `for` Result Builder
- `LayoutHandle`

## Current Limitations

- `expand()` 当前通过降低子树叶子 View 的主轴 hugging priority 实现，不等同于 CSS `flex-grow`。
- 暂不支持自动换行、Grid、完整 Flexbox、响应式状态和布局树 Diff。
- 同一棵布局树中的 UIView 必须是安装容器的直接子 View。
- 布局应在初始化或 `setupUI` 阶段安装一次，不要在 Cell 的 `configure` 中反复安装。

## Why No Yoga?

Yoga 直接计算 Frame，而 StructuredLayout 生成 Auto Layout 约束。MVP 保持单一布局系统，以便与 SnapKit、安全区域、Intrinsic Content Size 和约束动画自然协作。

## License

MIT
