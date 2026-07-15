import XCTest
import UIKit
@testable import StructuredLayout

@MainActor
final class StructuredLayoutTests: XCTestCase {
    func testNestedLayoutAddsOnlyBusinessViews() {
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
        let avatar = UIImageView()
        let title = UILabel()
        let action = UIButton(type: .system)

        let handle = container.sl.layout(pinTo: .safeArea) {
            Row(spacing: 12, alignment: .center) {
                avatar.size(48)

                Column(spacing: 4) {
                    title
                }
                .expand()

                action
            }
            .padding(16)
        }

        XCTAssertEqual(container.subviews.count, 3)
        XCTAssertTrue(container.subviews.contains { $0 === avatar })
        XCTAssertTrue(container.subviews.contains { $0 === title })
        XCTAssertTrue(container.subviews.contains { $0 === action })
        XCTAssertFalse(container.layoutGuides.isEmpty)
        XCTAssertTrue(handle.isActive)
        XCTAssertTrue(handle.debugDescription.contains("Row"))
        XCTAssertTrue(handle.debugDescription.contains("Column"))
    }

    func testHandleCanDeactivateReactivateAndUninstall() {
        let container = UIView()
        let title = UILabel()
        let handle = container.sl.layout {
            Column {
                title
            }
        }

        let installedGuideCount = container.layoutGuides.count
        XCTAssertGreaterThan(installedGuideCount, 0)

        handle.deactivate()
        XCTAssertFalse(handle.isActive)

        handle.activate()
        XCTAssertTrue(handle.isActive)

        handle.uninstall()
        XCTAssertFalse(handle.isActive)
        XCTAssertLessThan(container.layoutGuides.count, installedGuideCount)
        XCTAssertTrue(title.superview === container)

        handle.activate()
        XCTAssertFalse(handle.isActive, "uninstall is terminal for a LayoutHandle")
    }

    func testHStackAndVStackAreRowAndColumnAliases() {
        let container = UIView()
        let leading = UILabel()
        let trailing = UIButton(type: .system)

        let handle = container.sl.layout {
            VStack(spacing: 8) {
                HStack(spacing: 12, alignment: .center) {
                    leading
                    trailing
                }
            }
        }

        XCTAssertEqual(container.subviews.count, 2)
        XCTAssertTrue(handle.debugDescription.contains("Row(spacing: 12.0)"))
        XCTAssertTrue(handle.debugDescription.contains("Column(spacing: 8.0)"))
    }

    func testUninstallCanRemoveOnlyViewsAddedByLayout() {
        let container = UIView()
        let existingView = UIView()
        let managedView = UIView()
        container.addSubview(existingView)

        let handle = container.sl.layout {
            Column {
                managedView
            }
        }

        handle.uninstall(removeAddedSubviews: true)

        XCTAssertNil(managedView.superview)
        XCTAssertTrue(existingView.superview === container)
    }

    func testConditionalAndArrayBuilderExpressionsCompile() {
        let container = UIView()
        let header = UIView()
        let rows = [UIView(), UIView(), UIView()]
        let showHeader = true

        container.sl.layout {
            Column {
                if showHeader {
                    header.height(44)
                }

                for row in rows {
                    row.height(32)
                }
            }
        }

        XCTAssertEqual(container.subviews.count, 4)
    }

    func testExpandHuggingIsRestoredOnUninstall() {
        let container = UIView()
        let label = UILabel()
        let original = label.contentHuggingPriority(for: .horizontal)

        let handle = container.sl.layout {
            Row {
                label.expand()
            }
        }

        XCTAssertEqual(label.contentHuggingPriority(for: .horizontal), UILayoutPriority(1))
        handle.uninstall()
        XCTAssertEqual(label.contentHuggingPriority(for: .horizontal), original)
    }

    func testSpacerMinimumLengthAppliesOnlyToRowMainAxis() {
        let container = UIView()
        let leading = UIView()
        let trailing = UIView()

        container.sl.layout {
            Row {
                leading.size(20)
                Spacer(minLength: 30)
                trailing.size(20)
            }
        }

        let spacerGuide = container.layoutGuides.first {
            $0.identifier == "StructuredLayout.Spacer"
        }
        XCTAssertNotNil(spacerGuide)

        let minimumConstraints = container.constraints.filter {
            ($0.firstItem as? UILayoutGuide) === spacerGuide &&
            $0.relation == .greaterThanOrEqual &&
            $0.constant == 30
        }

        XCTAssertEqual(minimumConstraints.count, 1)
        XCTAssertEqual(minimumConstraints.first?.firstAttribute, .width)
    }
}
