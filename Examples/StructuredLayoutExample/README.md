# StructuredLayout Example

这是一个可以直接运行的 UIKit Example App，使用本地 Swift Package，不需要下载额外依赖。

## Open

直接打开：

```text
StructuredLayoutExample.xcodeproj
```

如果修改了 `project.yml`，使用 XcodeGen 重新生成工程：

```bash
xcodegen generate
```

示例覆盖：

- Safe Area 根布局
- 嵌套 `Row` / `Column`
- `ZStack`
- `Spacer`
- `equalSize`
- `padding` / `size` / `expand`
- `LayoutHandle.debugDescription`
- Row/Column 不增加额外 UIView
- 同一个复杂 Profile Card 的 StructuredLayout / Native Auto Layout 实现切换
- 公平的布局代码行数对比：29 行 vs 45 行，减少 35.6%

完整对比源码位于 `StructuredLayoutExample/Comparison`。公共的视图和样式配置只维护一份，两种实现的差异仅限布局代码。
