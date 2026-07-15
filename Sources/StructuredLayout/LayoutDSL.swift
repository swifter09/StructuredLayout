import UIKit

public struct LayoutInsets: Equatable, Sendable {
    public var top: CGFloat
    public var leading: CGFloat
    public var bottom: CGFloat
    public var trailing: CGFloat

    public init(
        top: CGFloat = 0,
        leading: CGFloat = 0,
        bottom: CGFloat = 0,
        trailing: CGFloat = 0
    ) {
        self.top = top
        self.leading = leading
        self.bottom = bottom
        self.trailing = trailing
    }

    public static func all(_ value: CGFloat) -> Self {
        .init(top: value, leading: value, bottom: value, trailing: value)
    }
}

public struct LayoutEdges: OptionSet, Sendable {
    public let rawValue: Int

    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    public static let top = Self(rawValue: 1 << 0)
    public static let leading = Self(rawValue: 1 << 1)
    public static let bottom = Self(rawValue: 1 << 2)
    public static let trailing = Self(rawValue: 1 << 3)
    public static let horizontal: Self = [.leading, .trailing]
    public static let vertical: Self = [.top, .bottom]
    public static let all: Self = [.horizontal, .vertical]
}

public enum HorizontalAlignment: Sendable {
    case leading
    case center
    case trailing
    case fill
}

public enum VerticalAlignment: Sendable {
    case top
    case center
    case bottom
    case fill
}

public enum ZAlignment: Sendable {
    case fill
    case center
    case topLeading
    case topTrailing
    case bottomLeading
    case bottomTrailing
}

public enum MainAxisDistribution: Sendable {
    case natural
    case equalSize
}

public enum LayoutTarget {
    case edges
    case safeArea
    case layoutMargins
    case readableContent
    case guide(UILayoutGuide)
}

public struct LayoutItem {
    var node: LayoutNode
    var modifiers = LayoutModifiers()

    init(node: LayoutNode) {
        self.node = node
    }

    public func padding(_ value: CGFloat) -> Self {
        padding(.all, value)
    }

    public func padding(_ edges: LayoutEdges, _ value: CGFloat) -> Self {
        var copy = self
        if edges.contains(.top) { copy.modifiers.insets.top += value }
        if edges.contains(.leading) { copy.modifiers.insets.leading += value }
        if edges.contains(.bottom) { copy.modifiers.insets.bottom += value }
        if edges.contains(.trailing) { copy.modifiers.insets.trailing += value }
        return copy
    }

    public func width(_ value: CGFloat) -> Self {
        var copy = self
        copy.modifiers.width = value
        return copy
    }

    public func height(_ value: CGFloat) -> Self {
        var copy = self
        copy.modifiers.height = value
        return copy
    }

    public func size(_ value: CGFloat) -> Self {
        size(width: value, height: value)
    }

    public func size(width: CGFloat, height: CGFloat) -> Self {
        var copy = self
        copy.modifiers.width = width
        copy.modifiers.height = height
        return copy
    }

    public func minWidth(_ value: CGFloat) -> Self {
        var copy = self
        copy.modifiers.minWidth = value
        return copy
    }

    public func maxWidth(_ value: CGFloat) -> Self {
        var copy = self
        copy.modifiers.maxWidth = value
        return copy
    }

    public func minHeight(_ value: CGFloat) -> Self {
        var copy = self
        copy.modifiers.minHeight = value
        return copy
    }

    public func maxHeight(_ value: CGFloat) -> Self {
        var copy = self
        copy.modifiers.maxHeight = value
        return copy
    }

    public func aspectRatio(_ value: CGFloat) -> Self {
        var copy = self
        copy.modifiers.aspectRatio = value
        return copy
    }

    /// Marks this node as the preferred consumer of free space on its parent's main axis.
    public func expand() -> Self {
        var copy = self
        copy.modifiers.expandsOnMainAxis = true
        return copy
    }
}

public extension UIView {
    func layoutItem() -> LayoutItem {
        LayoutItem(node: .view(self))
    }

    func padding(_ value: CGFloat) -> LayoutItem {
        layoutItem().padding(value)
    }

    func padding(_ edges: LayoutEdges, _ value: CGFloat) -> LayoutItem {
        layoutItem().padding(edges, value)
    }

    func width(_ value: CGFloat) -> LayoutItem {
        layoutItem().width(value)
    }

    func height(_ value: CGFloat) -> LayoutItem {
        layoutItem().height(value)
    }

    func size(_ value: CGFloat) -> LayoutItem {
        layoutItem().size(value)
    }

    func size(width: CGFloat, height: CGFloat) -> LayoutItem {
        layoutItem().size(width: width, height: height)
    }

    func minWidth(_ value: CGFloat) -> LayoutItem {
        layoutItem().minWidth(value)
    }

    func maxWidth(_ value: CGFloat) -> LayoutItem {
        layoutItem().maxWidth(value)
    }

    func minHeight(_ value: CGFloat) -> LayoutItem {
        layoutItem().minHeight(value)
    }

    func maxHeight(_ value: CGFloat) -> LayoutItem {
        layoutItem().maxHeight(value)
    }

    func aspectRatio(_ value: CGFloat) -> LayoutItem {
        layoutItem().aspectRatio(value)
    }

    func expand() -> LayoutItem {
        layoutItem().expand()
    }
}

@resultBuilder
@MainActor
public enum LayoutBuilder {
    public static func buildBlock(_ components: [LayoutItem]...) -> [LayoutItem] {
        components.flatMap { $0 }
    }

    public static func buildExpression(_ expression: UIView) -> [LayoutItem] {
        [expression.layoutItem()]
    }

    public static func buildExpression(_ expression: LayoutItem) -> [LayoutItem] {
        [expression]
    }

    public static func buildExpression(_ expression: [LayoutItem]) -> [LayoutItem] {
        expression
    }

    public static func buildOptional(_ component: [LayoutItem]?) -> [LayoutItem] {
        component ?? []
    }

    public static func buildEither(first component: [LayoutItem]) -> [LayoutItem] {
        component
    }

    public static func buildEither(second component: [LayoutItem]) -> [LayoutItem] {
        component
    }

    public static func buildArray(_ components: [[LayoutItem]]) -> [LayoutItem] {
        components.flatMap { $0 }
    }

    public static func buildLimitedAvailability(_ component: [LayoutItem]) -> [LayoutItem] {
        component
    }
}

@MainActor
public func Row(
    spacing: CGFloat = 0,
    alignment: VerticalAlignment = .fill,
    distribution: MainAxisDistribution = .natural,
    @LayoutBuilder content: () -> [LayoutItem]
) -> LayoutItem {
    LayoutItem(
        node: .row(
            children: content(),
            spacing: spacing,
            alignment: alignment,
            distribution: distribution
        )
    )
}

@MainActor
public func Column(
    spacing: CGFloat = 0,
    alignment: HorizontalAlignment = .fill,
    distribution: MainAxisDistribution = .natural,
    @LayoutBuilder content: () -> [LayoutItem]
) -> LayoutItem {
    LayoutItem(
        node: .column(
            children: content(),
            spacing: spacing,
            alignment: alignment,
            distribution: distribution
        )
    )
}

/// SwiftUI-style alias for `Row`.
@MainActor
public func HStack(
    spacing: CGFloat = 0,
    alignment: VerticalAlignment = .fill,
    distribution: MainAxisDistribution = .natural,
    @LayoutBuilder content: () -> [LayoutItem]
) -> LayoutItem {
    Row(
        spacing: spacing,
        alignment: alignment,
        distribution: distribution
    ) {
        content()
    }
}

/// SwiftUI-style alias for `Column`.
@MainActor
public func VStack(
    spacing: CGFloat = 0,
    alignment: HorizontalAlignment = .fill,
    distribution: MainAxisDistribution = .natural,
    @LayoutBuilder content: () -> [LayoutItem]
) -> LayoutItem {
    Column(
        spacing: spacing,
        alignment: alignment,
        distribution: distribution
    ) {
        content()
    }
}

@MainActor
public func ZStack(
    alignment: ZAlignment = .fill,
    @LayoutBuilder content: () -> [LayoutItem]
) -> LayoutItem {
    LayoutItem(node: .zStack(children: content(), alignment: alignment))
}

public func Spacer(minLength: CGFloat = 0) -> LayoutItem {
    LayoutItem(node: .spacer(minLength: minLength))
}

struct LayoutModifiers {
    var insets = LayoutInsets()
    var width: CGFloat?
    var height: CGFloat?
    var minWidth: CGFloat?
    var maxWidth: CGFloat?
    var minHeight: CGFloat?
    var maxHeight: CGFloat?
    var aspectRatio: CGFloat?
    var expandsOnMainAxis = false
}

indirect enum LayoutNode {
    case view(UIView)
    case row(
        children: [LayoutItem],
        spacing: CGFloat,
        alignment: VerticalAlignment,
        distribution: MainAxisDistribution
    )
    case column(
        children: [LayoutItem],
        spacing: CGFloat,
        alignment: HorizontalAlignment,
        distribution: MainAxisDistribution
    )
    case zStack(children: [LayoutItem], alignment: ZAlignment)
    case spacer(minLength: CGFloat)
}
