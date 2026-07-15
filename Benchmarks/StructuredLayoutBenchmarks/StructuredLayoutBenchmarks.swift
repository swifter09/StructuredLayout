import SnapKit
import StructuredLayout
import XCTest
import UIKit

/// Measures layout construction + constraint activation + one layout pass.
/// All paths create the same number of business UIViews and use Auto Layout.
@MainActor
final class StructuredLayoutBenchmarks: XCTestCase {
    private let cardsPerMeasurement = 100

    func testStructuredLayoutInstallation() {
        measure(metrics: [XCTClockMetric(), XCTCPUMetric(), XCTMemoryMetric()]) {
            autoreleasepool {
                let cards = (0..<cardsPerMeasurement).map { _ in
                    makeStructuredCard()
                }
                withExtendedLifetime(cards) {}
            }
        }
    }

    func testNativeAutoLayoutInstallation() {
        measure(metrics: [XCTClockMetric(), XCTCPUMetric(), XCTMemoryMetric()]) {
            autoreleasepool {
                let cards = (0..<cardsPerMeasurement).map { _ in
                    makeNativeCard()
                }
                withExtendedLifetime(cards) {}
            }
        }
    }

    func testSnapKitInstallation() {
        measure(metrics: [XCTClockMetric(), XCTCPUMetric(), XCTMemoryMetric()]) {
            autoreleasepool {
                let cards = (0..<cardsPerMeasurement).map { _ in
                    makeSnapKitCard()
                }
                withExtendedLifetime(cards) {}
            }
        }
    }

    private func makeStructuredCard() -> UIView {
        let container = benchmarkContainer()
        let views = BenchmarkViews()

        container.sl.layout {
            Column(spacing: 8) {
                Row(spacing: 12, alignment: .center) {
                    views.icon.size(40)

                    Column(spacing: 4) {
                        views.title
                        views.subtitle
                    }
                    .expand()

                    views.action.size(width: 60, height: 32)
                }

                views.divider.height(1)

                Row(spacing: 8, distribution: .equalSize) {
                    views.metricA.height(32)
                    views.metricB.height(32)
                    views.metricC.height(32)
                }
            }
            .padding(12)
        }

        container.layoutIfNeeded()
        return container
    }

    private func makeNativeCard() -> UIView {
        let container = benchmarkContainer()
        let views = BenchmarkViews()
        let allViews = views.all

        allViews.forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview($0)
        }

        views.title.setContentHuggingPriority(UILayoutPriority(1), for: .horizontal)
        views.subtitle.setContentHuggingPriority(UILayoutPriority(1), for: .horizontal)

        NSLayoutConstraint.activate([
            views.icon.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            views.icon.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            views.icon.widthAnchor.constraint(equalToConstant: 40),
            views.icon.heightAnchor.constraint(equalToConstant: 40),

            views.title.topAnchor.constraint(equalTo: views.icon.topAnchor),
            views.title.leadingAnchor.constraint(equalTo: views.icon.trailingAnchor, constant: 12),
            views.title.trailingAnchor.constraint(equalTo: views.action.leadingAnchor, constant: -12),

            views.subtitle.topAnchor.constraint(equalTo: views.title.bottomAnchor, constant: 4),
            views.subtitle.leadingAnchor.constraint(equalTo: views.title.leadingAnchor),
            views.subtitle.trailingAnchor.constraint(equalTo: views.title.trailingAnchor),
            views.subtitle.bottomAnchor.constraint(lessThanOrEqualTo: views.icon.bottomAnchor),

            views.action.centerYAnchor.constraint(equalTo: views.icon.centerYAnchor),
            views.action.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            views.action.widthAnchor.constraint(equalToConstant: 60),
            views.action.heightAnchor.constraint(equalToConstant: 32),

            views.divider.topAnchor.constraint(equalTo: views.icon.bottomAnchor, constant: 8),
            views.divider.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            views.divider.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            views.divider.heightAnchor.constraint(equalToConstant: 1),

            views.metricA.topAnchor.constraint(equalTo: views.divider.bottomAnchor, constant: 8),
            views.metricA.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            views.metricA.heightAnchor.constraint(equalToConstant: 32),

            views.metricB.topAnchor.constraint(equalTo: views.metricA.topAnchor),
            views.metricB.leadingAnchor.constraint(equalTo: views.metricA.trailingAnchor, constant: 8),
            views.metricB.widthAnchor.constraint(equalTo: views.metricA.widthAnchor),
            views.metricB.heightAnchor.constraint(equalTo: views.metricA.heightAnchor),

            views.metricC.topAnchor.constraint(equalTo: views.metricA.topAnchor),
            views.metricC.leadingAnchor.constraint(equalTo: views.metricB.trailingAnchor, constant: 8),
            views.metricC.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            views.metricC.widthAnchor.constraint(equalTo: views.metricA.widthAnchor),
            views.metricC.heightAnchor.constraint(equalTo: views.metricA.heightAnchor),
            views.metricC.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12)
        ])

        container.layoutIfNeeded()
        return container
    }

    private func makeSnapKitCard() -> UIView {
        let container = benchmarkContainer()
        let views = BenchmarkViews()

        views.all.forEach(container.addSubview)

        views.title.setContentHuggingPriority(UILayoutPriority(1), for: .horizontal)
        views.subtitle.setContentHuggingPriority(UILayoutPriority(1), for: .horizontal)

        views.icon.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().offset(12)
            make.size.equalTo(40)
        }

        views.title.snp.makeConstraints { make in
            make.top.equalTo(views.icon)
            make.leading.equalTo(views.icon.snp.trailing).offset(12)
            make.trailing.equalTo(views.action.snp.leading).offset(-12)
        }

        views.subtitle.snp.makeConstraints { make in
            make.top.equalTo(views.title.snp.bottom).offset(4)
            make.leading.trailing.equalTo(views.title)
            make.bottom.lessThanOrEqualTo(views.icon)
        }

        views.action.snp.makeConstraints { make in
            make.centerY.equalTo(views.icon)
            make.trailing.equalToSuperview().offset(-12)
            make.size.equalTo(CGSize(width: 60, height: 32))
        }

        views.divider.snp.makeConstraints { make in
            make.top.equalTo(views.icon.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(12)
            make.height.equalTo(1)
        }

        views.metricA.snp.makeConstraints { make in
            make.top.equalTo(views.divider.snp.bottom).offset(8)
            make.leading.equalToSuperview().offset(12)
            make.height.equalTo(32)
        }

        views.metricB.snp.makeConstraints { make in
            make.top.width.height.equalTo(views.metricA)
            make.leading.equalTo(views.metricA.snp.trailing).offset(8)
        }

        views.metricC.snp.makeConstraints { make in
            make.top.width.height.equalTo(views.metricA)
            make.leading.equalTo(views.metricB.snp.trailing).offset(8)
            make.trailing.bottom.equalToSuperview().offset(-12)
        }

        container.layoutIfNeeded()
        return container
    }

    private func benchmarkContainer() -> UIView {
        UIView(frame: CGRect(x: 0, y: 0, width: 390, height: 113))
    }
}

@MainActor
private struct BenchmarkViews {
    let icon = UIView()
    let title = UILabel()
    let subtitle = UILabel()
    let action = UIButton(type: .system)
    let divider = UIView()
    let metricA = UILabel()
    let metricB = UILabel()
    let metricC = UILabel()

    init() {
        title.text = "Structured layout title"
        subtitle.text = "A representative subtitle"
        metricA.text = "128"
        metricB.text = "12.4K"
        metricC.text = "346"
    }

    var all: [UIView] {
        [icon, title, subtitle, action, divider, metricA, metricB, metricC]
    }
}
