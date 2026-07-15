import UIKit

@MainActor
public struct StructuredLayoutProxy {
    fileprivate unowned let base: UIView

    @discardableResult
    public func layout(
        pinTo target: LayoutTarget = .edges,
        @LayoutBuilder content: () -> [LayoutItem]
    ) -> LayoutHandle {
        let items = content()
        let root: LayoutItem

        if items.count == 1, let item = items.first {
            root = item
        } else {
            root = Column { items }
        }

        return LayoutInstaller.install(root: root, on: base, target: target)
    }
}

public extension UIView {
    var sl: StructuredLayoutProxy {
        StructuredLayoutProxy(base: self)
    }
}

@MainActor
public final class LayoutHandle {
    private weak var container: UIView?
    private var constraints: [NSLayoutConstraint]
    private var guides: [UILayoutGuide]
    private var addedViews: [UIView]
    private var priorityMutations: [PriorityMutation]
    private let treeDescription: String

    public private(set) var isActive: Bool

    init(
        container: UIView,
        constraints: [NSLayoutConstraint],
        guides: [UILayoutGuide],
        addedViews: [UIView],
        priorityMutations: [PriorityMutation],
        treeDescription: String
    ) {
        self.container = container
        self.constraints = constraints
        self.guides = guides
        self.addedViews = addedViews
        self.priorityMutations = priorityMutations
        self.treeDescription = treeDescription
        self.isActive = true
    }

    public func activate() {
        guard !isActive, !constraints.isEmpty else { return }
        NSLayoutConstraint.activate(constraints)
        isActive = true
    }

    public func deactivate() {
        guard isActive else { return }
        NSLayoutConstraint.deactivate(constraints)
        isActive = false
    }

    /// Removes constraints and virtual layout guides created by this installation.
    /// Business views stay in the hierarchy unless `removeAddedSubviews` is true.
    public func uninstall(removeAddedSubviews: Bool = false) {
        deactivate()

        if let container {
            guides.forEach { container.removeLayoutGuide($0) }
        }
        guides.removeAll()

        priorityMutations.forEach { $0.restore() }
        priorityMutations.removeAll()

        if removeAddedSubviews {
            addedViews.forEach { $0.removeFromSuperview() }
        }
        addedViews.removeAll()
        constraints.removeAll()
    }

    public var debugDescription: String {
        treeDescription
    }
}

@MainActor
private enum LayoutInstaller {
    static func install(
        root: LayoutItem,
        on container: UIView,
        target: LayoutTarget
    ) -> LayoutHandle {
        var seen = Set<ObjectIdentifier>()
        var allViews: [UIView] = []
        collectViews(from: root, seen: &seen, result: &allViews)

        var addedViews: [UIView] = []
        for view in allViews {
            if view.superview == nil {
                container.addSubview(view)
                addedViews.append(view)
            } else {
                precondition(
                    view.superview === container,
                    "StructuredLayout requires every managed UIView to be a direct child of the installation container."
                )
            }
            view.translatesAutoresizingMaskIntoConstraints = false
        }

        var compiler = ConstraintCompiler(container: container)
        let compiledRoot = compiler.compile(root)
        compiler.pin(compiledRoot.box, to: target)
        NSLayoutConstraint.activate(compiler.constraints)

        return LayoutHandle(
            container: container,
            constraints: compiler.constraints,
            guides: compiler.guides,
            addedViews: addedViews,
            priorityMutations: compiler.priorityMutations,
            treeDescription: LayoutTreePrinter.describe(root)
        )
    }

    private static func collectViews(
        from item: LayoutItem,
        seen: inout Set<ObjectIdentifier>,
        result: inout [UIView]
    ) {
        switch item.node {
        case let .view(view):
            let identifier = ObjectIdentifier(view)
            precondition(
                seen.insert(identifier).inserted,
                "The same UIView cannot appear more than once in one StructuredLayout tree."
            )
            result.append(view)

        case let .row(children, _, _, _),
             let .column(children, _, _, _),
             let .zStack(children, _):
            children.forEach {
                collectViews(from: $0, seen: &seen, result: &result)
            }

        case .spacer:
            break
        }
    }
}

@MainActor
private struct LayoutBox {
    let top: NSLayoutYAxisAnchor
    let leading: NSLayoutXAxisAnchor
    let bottom: NSLayoutYAxisAnchor
    let trailing: NSLayoutXAxisAnchor
    let centerX: NSLayoutXAxisAnchor
    let centerY: NSLayoutYAxisAnchor
    let width: NSLayoutDimension
    let height: NSLayoutDimension

    init(view: UIView) {
        top = view.topAnchor
        leading = view.leadingAnchor
        bottom = view.bottomAnchor
        trailing = view.trailingAnchor
        centerX = view.centerXAnchor
        centerY = view.centerYAnchor
        width = view.widthAnchor
        height = view.heightAnchor
    }

    init(guide: UILayoutGuide) {
        top = guide.topAnchor
        leading = guide.leadingAnchor
        bottom = guide.bottomAnchor
        trailing = guide.trailingAnchor
        centerX = guide.centerXAnchor
        centerY = guide.centerYAnchor
        width = guide.widthAnchor
        height = guide.heightAnchor
    }
}

private struct CompiledNode {
    let box: LayoutBox
    let leafViews: [UIView]
    let spacerMinLength: CGFloat?
}

@MainActor
struct PriorityMutation {
    weak var view: UIView?
    let axis: NSLayoutConstraint.Axis
    let previous: UILayoutPriority

    func restore() {
        view?.setContentHuggingPriority(previous, for: axis)
    }
}

@MainActor
private struct ConstraintCompiler {
    let container: UIView
    var constraints: [NSLayoutConstraint] = []
    var guides: [UILayoutGuide] = []
    var priorityMutations: [PriorityMutation] = []

    mutating func compile(_ item: LayoutItem) -> CompiledNode {
        let core = compileCore(item)
        let boxed = applyPadding(item.modifiers.insets, to: core)
        applyDimensions(item.modifiers, to: boxed.box)
        return CompiledNode(
            box: boxed.box,
            leafViews: boxed.leafViews,
            spacerMinLength: boxed.spacerMinLength
        )
    }

    mutating func pin(_ box: LayoutBox, to target: LayoutTarget) {
        let targetBox: LayoutBox
        switch target {
        case .edges:
            targetBox = LayoutBox(view: container)
        case .safeArea:
            targetBox = LayoutBox(guide: container.safeAreaLayoutGuide)
        case .layoutMargins:
            targetBox = LayoutBox(guide: container.layoutMarginsGuide)
        case .readableContent:
            targetBox = LayoutBox(guide: container.readableContentGuide)
        case let .guide(guide):
            precondition(
                guide.owningView === container,
                "The custom UILayoutGuide must belong to the installation container."
            )
            targetBox = LayoutBox(guide: guide)
        }

        constraints += [
            box.top.constraint(equalTo: targetBox.top),
            box.leading.constraint(equalTo: targetBox.leading),
            box.bottom.constraint(equalTo: targetBox.bottom),
            box.trailing.constraint(equalTo: targetBox.trailing)
        ]
    }

    private mutating func compileCore(_ item: LayoutItem) -> CompiledNode {
        switch item.node {
        case let .view(view):
            return CompiledNode(
                box: LayoutBox(view: view),
                leafViews: [view],
                spacerMinLength: nil
            )

        case let .row(children, spacing, alignment, distribution):
            let guide = makeGuide(name: "StructuredLayout.Row")
            let compiledChildren = children.map { compile($0) }
            compileRow(
                guide: guide,
                items: children,
                children: compiledChildren,
                spacing: spacing,
                alignment: alignment,
                distribution: distribution
            )
            return CompiledNode(
                box: LayoutBox(guide: guide),
                leafViews: compiledChildren.flatMap(\.leafViews),
                spacerMinLength: nil
            )

        case let .column(children, spacing, alignment, distribution):
            let guide = makeGuide(name: "StructuredLayout.Column")
            let compiledChildren = children.map { compile($0) }
            compileColumn(
                guide: guide,
                items: children,
                children: compiledChildren,
                spacing: spacing,
                alignment: alignment,
                distribution: distribution
            )
            return CompiledNode(
                box: LayoutBox(guide: guide),
                leafViews: compiledChildren.flatMap(\.leafViews),
                spacerMinLength: nil
            )

        case let .zStack(children, alignment):
            let guide = makeGuide(name: "StructuredLayout.ZStack")
            let compiledChildren = children.map { compile($0) }
            compileZStack(
                guide: guide,
                children: compiledChildren,
                alignment: alignment
            )
            return CompiledNode(
                box: LayoutBox(guide: guide),
                leafViews: compiledChildren.flatMap(\.leafViews),
                spacerMinLength: nil
            )

        case let .spacer(minLength):
            let guide = makeGuide(name: "StructuredLayout.Spacer")
            let box = LayoutBox(guide: guide)
            return CompiledNode(
                box: box,
                leafViews: [],
                spacerMinLength: minLength
            )
        }
    }

    private mutating func compileRow(
        guide: UILayoutGuide,
        items: [LayoutItem],
        children: [CompiledNode],
        spacing: CGFloat,
        alignment: VerticalAlignment,
        distribution: MainAxisDistribution
    ) {
        let box = LayoutBox(guide: guide)
        guard let first = children.first, let last = children.last else {
            constraints += nonnegativeSizeConstraints(for: box)
            return
        }

        constraints.append(first.box.leading.constraint(equalTo: box.leading))
        for pair in zip(children, children.dropFirst()) {
            constraints.append(
                pair.1.box.leading.constraint(
                    equalTo: pair.0.box.trailing,
                    constant: spacing
                )
            )
        }
        constraints.append(last.box.trailing.constraint(equalTo: box.trailing))

        for (item, child) in zip(items, children) {
            applyVerticalAlignment(alignment, child: child.box, parent: box)
            if item.modifiers.expandsOnMainAxis {
                lowerHugging(of: child.leafViews, axis: .horizontal)
            }
        }

        if distribution == .equalSize, let firstChild = children.first {
            children.dropFirst().forEach {
                constraints.append($0.box.width.constraint(equalTo: firstChild.box.width))
            }
        }

        let spacers = children.filter { $0.spacerMinLength != nil }
        for spacer in spacers {
            constraints.append(
                spacer.box.width.constraint(
                    greaterThanOrEqualToConstant: spacer.spacerMinLength ?? 0
                )
            )
        }
        if let firstSpacer = spacers.first {
            spacers.dropFirst().forEach {
                constraints.append($0.box.width.constraint(equalTo: firstSpacer.box.width))
            }
        }
    }

    private mutating func compileColumn(
        guide: UILayoutGuide,
        items: [LayoutItem],
        children: [CompiledNode],
        spacing: CGFloat,
        alignment: HorizontalAlignment,
        distribution: MainAxisDistribution
    ) {
        let box = LayoutBox(guide: guide)
        guard let first = children.first, let last = children.last else {
            constraints += nonnegativeSizeConstraints(for: box)
            return
        }

        constraints.append(first.box.top.constraint(equalTo: box.top))
        for pair in zip(children, children.dropFirst()) {
            constraints.append(
                pair.1.box.top.constraint(
                    equalTo: pair.0.box.bottom,
                    constant: spacing
                )
            )
        }
        constraints.append(last.box.bottom.constraint(equalTo: box.bottom))

        for (item, child) in zip(items, children) {
            applyHorizontalAlignment(alignment, child: child.box, parent: box)
            if item.modifiers.expandsOnMainAxis {
                lowerHugging(of: child.leafViews, axis: .vertical)
            }
        }

        if distribution == .equalSize, let firstChild = children.first {
            children.dropFirst().forEach {
                constraints.append($0.box.height.constraint(equalTo: firstChild.box.height))
            }
        }

        let spacers = children.filter { $0.spacerMinLength != nil }
        for spacer in spacers {
            constraints.append(
                spacer.box.height.constraint(
                    greaterThanOrEqualToConstant: spacer.spacerMinLength ?? 0
                )
            )
        }
        if let firstSpacer = spacers.first {
            spacers.dropFirst().forEach {
                constraints.append($0.box.height.constraint(equalTo: firstSpacer.box.height))
            }
        }
    }

    private mutating func compileZStack(
        guide: UILayoutGuide,
        children: [CompiledNode],
        alignment: ZAlignment
    ) {
        let parent = LayoutBox(guide: guide)
        if children.isEmpty {
            constraints += nonnegativeSizeConstraints(for: parent)
            return
        }

        children.forEach { child in
            switch alignment {
            case .fill:
                constraints += edgeConstraints(child: child.box, parent: parent)
            case .center:
                constraints += centeredConstraints(child: child.box, parent: parent)
            case .topLeading:
                constraints += cornerConstraints(child: child.box, parent: parent, top: true, leading: true)
            case .topTrailing:
                constraints += cornerConstraints(child: child.box, parent: parent, top: true, leading: false)
            case .bottomLeading:
                constraints += cornerConstraints(child: child.box, parent: parent, top: false, leading: true)
            case .bottomTrailing:
                constraints += cornerConstraints(child: child.box, parent: parent, top: false, leading: false)
            }
        }
    }

    private mutating func applyPadding(
        _ insets: LayoutInsets,
        to child: CompiledNode
    ) -> CompiledNode {
        guard insets != LayoutInsets() else { return child }

        let guide = makeGuide(name: "StructuredLayout.Padding")
        let box = LayoutBox(guide: guide)
        constraints += [
            child.box.top.constraint(equalTo: box.top, constant: insets.top),
            child.box.leading.constraint(equalTo: box.leading, constant: insets.leading),
            child.box.bottom.constraint(equalTo: box.bottom, constant: -insets.bottom),
            child.box.trailing.constraint(equalTo: box.trailing, constant: -insets.trailing)
        ]
        return CompiledNode(
            box: box,
            leafViews: child.leafViews,
            spacerMinLength: child.spacerMinLength
        )
    }

    private mutating func applyDimensions(_ modifiers: LayoutModifiers, to box: LayoutBox) {
        if let width = modifiers.width {
            constraints.append(box.width.constraint(equalToConstant: width))
        }
        if let height = modifiers.height {
            constraints.append(box.height.constraint(equalToConstant: height))
        }
        if let minWidth = modifiers.minWidth {
            constraints.append(box.width.constraint(greaterThanOrEqualToConstant: minWidth))
        }
        if let maxWidth = modifiers.maxWidth {
            constraints.append(box.width.constraint(lessThanOrEqualToConstant: maxWidth))
        }
        if let minHeight = modifiers.minHeight {
            constraints.append(box.height.constraint(greaterThanOrEqualToConstant: minHeight))
        }
        if let maxHeight = modifiers.maxHeight {
            constraints.append(box.height.constraint(lessThanOrEqualToConstant: maxHeight))
        }
        if let aspectRatio = modifiers.aspectRatio {
            precondition(aspectRatio > 0, "Aspect ratio must be greater than zero.")
            constraints.append(box.width.constraint(equalTo: box.height, multiplier: aspectRatio))
        }
    }

    private mutating func applyVerticalAlignment(
        _ alignment: VerticalAlignment,
        child: LayoutBox,
        parent: LayoutBox
    ) {
        switch alignment {
        case .fill:
            constraints += [
                child.top.constraint(equalTo: parent.top),
                child.bottom.constraint(equalTo: parent.bottom)
            ]
        case .top:
            constraints += [
                child.top.constraint(equalTo: parent.top),
                child.bottom.constraint(lessThanOrEqualTo: parent.bottom)
            ]
        case .center:
            constraints += [
                child.centerY.constraint(equalTo: parent.centerY),
                child.top.constraint(greaterThanOrEqualTo: parent.top),
                child.bottom.constraint(lessThanOrEqualTo: parent.bottom)
            ]
        case .bottom:
            constraints += [
                child.bottom.constraint(equalTo: parent.bottom),
                child.top.constraint(greaterThanOrEqualTo: parent.top)
            ]
        }
    }

    private mutating func applyHorizontalAlignment(
        _ alignment: HorizontalAlignment,
        child: LayoutBox,
        parent: LayoutBox
    ) {
        switch alignment {
        case .fill:
            constraints += [
                child.leading.constraint(equalTo: parent.leading),
                child.trailing.constraint(equalTo: parent.trailing)
            ]
        case .leading:
            constraints += [
                child.leading.constraint(equalTo: parent.leading),
                child.trailing.constraint(lessThanOrEqualTo: parent.trailing)
            ]
        case .center:
            constraints += [
                child.centerX.constraint(equalTo: parent.centerX),
                child.leading.constraint(greaterThanOrEqualTo: parent.leading),
                child.trailing.constraint(lessThanOrEqualTo: parent.trailing)
            ]
        case .trailing:
            constraints += [
                child.trailing.constraint(equalTo: parent.trailing),
                child.leading.constraint(greaterThanOrEqualTo: parent.leading)
            ]
        }
    }

    private mutating func lowerHugging(
        of views: [UIView],
        axis: NSLayoutConstraint.Axis
    ) {
        for view in views {
            let previous = view.contentHuggingPriority(for: axis)
            priorityMutations.append(
                PriorityMutation(view: view, axis: axis, previous: previous)
            )
            view.setContentHuggingPriority(UILayoutPriority(1), for: axis)
        }
    }

    private mutating func makeGuide(name: String) -> UILayoutGuide {
        let guide = UILayoutGuide()
        guide.identifier = name
        container.addLayoutGuide(guide)
        guides.append(guide)
        return guide
    }

    private func edgeConstraints(child: LayoutBox, parent: LayoutBox) -> [NSLayoutConstraint] {
        [
            child.top.constraint(equalTo: parent.top),
            child.leading.constraint(equalTo: parent.leading),
            child.bottom.constraint(equalTo: parent.bottom),
            child.trailing.constraint(equalTo: parent.trailing)
        ]
    }

    private func centeredConstraints(child: LayoutBox, parent: LayoutBox) -> [NSLayoutConstraint] {
        [
            child.centerX.constraint(equalTo: parent.centerX),
            child.centerY.constraint(equalTo: parent.centerY),
            child.top.constraint(greaterThanOrEqualTo: parent.top),
            child.leading.constraint(greaterThanOrEqualTo: parent.leading),
            child.bottom.constraint(lessThanOrEqualTo: parent.bottom),
            child.trailing.constraint(lessThanOrEqualTo: parent.trailing)
        ]
    }

    private func cornerConstraints(
        child: LayoutBox,
        parent: LayoutBox,
        top: Bool,
        leading: Bool
    ) -> [NSLayoutConstraint] {
        var result: [NSLayoutConstraint] = [
            child.top.constraint(greaterThanOrEqualTo: parent.top),
            child.leading.constraint(greaterThanOrEqualTo: parent.leading),
            child.bottom.constraint(lessThanOrEqualTo: parent.bottom),
            child.trailing.constraint(lessThanOrEqualTo: parent.trailing)
        ]
        result.append(top
            ? child.top.constraint(equalTo: parent.top)
            : child.bottom.constraint(equalTo: parent.bottom))
        result.append(leading
            ? child.leading.constraint(equalTo: parent.leading)
            : child.trailing.constraint(equalTo: parent.trailing))
        return result
    }

    private func nonnegativeSizeConstraints(for box: LayoutBox) -> [NSLayoutConstraint] {
        [
            box.width.constraint(greaterThanOrEqualToConstant: 0),
            box.height.constraint(greaterThanOrEqualToConstant: 0)
        ]
    }
}

@MainActor
private enum LayoutTreePrinter {
    static func describe(_ root: LayoutItem) -> String {
        (["StructuredLayout"] + lines(for: root, prefix: "", isLast: true)).joined(separator: "\n")
    }

    private static func lines(
        for item: LayoutItem,
        prefix: String,
        isLast: Bool
    ) -> [String] {
        let connector = isLast ? "└── " : "├── "
        var result = [prefix + connector + title(for: item)]
        let children = children(of: item)
        let childPrefix = prefix + (isLast ? "    " : "│   ")

        for (index, child) in children.enumerated() {
            result += lines(
                for: child,
                prefix: childPrefix,
                isLast: index == children.count - 1
            )
        }
        return result
    }

    private static func children(of item: LayoutItem) -> [LayoutItem] {
        switch item.node {
        case let .row(children, _, _, _),
             let .column(children, _, _, _),
             let .zStack(children, _):
            return children
        case .view, .spacer:
            return []
        }
    }

    private static func title(for item: LayoutItem) -> String {
        let base: String
        switch item.node {
        case let .view(view):
            base = String(describing: type(of: view))
        case let .row(_, spacing, _, _):
            base = "Row(spacing: \(spacing))"
        case let .column(_, spacing, _, _):
            base = "Column(spacing: \(spacing))"
        case .zStack:
            base = "ZStack"
        case let .spacer(minLength):
            base = "Spacer(minLength: \(minLength))"
        }

        return item.modifiers.expandsOnMainAxis ? base + " [expand]" : base
    }
}
