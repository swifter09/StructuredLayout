import StructuredLayout
import UIKit

final class ExampleViewController: UIViewController {
    private let introLabel = UILabel()
    private let layoutSelector = UISegmentedControl(items: ["Structured", "SnapKit"])
    private let structuredCard = StructuredProfileCardView()
    private let snapKitCard = SnapKitProfileCardView()
    private let implementationLabel = UILabel()
    private let treeButton = UIButton(type: .system)
    private var demoTimer: Timer?

    override func viewDidLoad() {
        super.viewDidLoad()
        configureAppearance()
        installLayout()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        guard ProcessInfo.processInfo.arguments.contains("--demo"), demoTimer == nil else {
            return
        }

        demoTimer = Timer.scheduledTimer(
            timeInterval: 2.5,
            target: self,
            selector: #selector(toggleDemoImplementation),
            userInfo: nil,
            repeats: true
        )
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        demoTimer?.invalidate()
        demoTimer = nil
    }

    private func configureAppearance() {
        title = "StructuredLayout"
        view.backgroundColor = UIColor.systemGroupedBackground

        introLabel.text = "Declarative structure for existing UIKit projects"
        introLabel.font = .preferredFont(forTextStyle: .title2)
        introLabel.numberOfLines = 0

        layoutSelector.selectedSegmentIndex = 0
        layoutSelector.addTarget(self, action: #selector(changeImplementation), for: .valueChanged)
        snapKitCard.isHidden = true

        implementationLabel.text = "Row and Column compile to Auto Layout constraints. They create UILayoutGuide boundaries, never container UIViews."
        implementationLabel.font = .preferredFont(forTextStyle: .footnote)
        implementationLabel.textColor = .secondaryLabel
        implementationLabel.numberOfLines = 0

        treeButton.setTitle("Print Layout Tree", for: .normal)
        treeButton.setTitleColor(.white, for: .normal)
        treeButton.backgroundColor = .systemBlue
        treeButton.layer.cornerRadius = 10
        treeButton.addTarget(self, action: #selector(printLayoutTree), for: .touchUpInside)
    }

    private func installLayout() {
        view.sl.layout(pinTo: .safeArea) {
            Column(spacing: 20) {
                introLabel
                layoutSelector.height(32)

                ZStack(alignment: .fill) {
                    structuredCard
                    snapKitCard
                }
                .height(256)

                implementationLabel
                Spacer()
                treeButton.height(48)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }

    @objc private func printLayoutTree() {
        let alert = UIAlertController(
            title: "Profile Card Layout Tree",
            message: structuredCard.layoutTree,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
        print(structuredCard.layoutTree)
    }

    @objc private func changeImplementation() {
        let showSnapKit = layoutSelector.selectedSegmentIndex == 1
        structuredCard.isHidden = showSnapKit
        snapKitCard.isHidden = !showSnapKit
    }

    @objc private func toggleDemoImplementation() {
        layoutSelector.selectedSegmentIndex = layoutSelector.selectedSegmentIndex == 0 ? 1 : 0
        changeImplementation()
    }
}
