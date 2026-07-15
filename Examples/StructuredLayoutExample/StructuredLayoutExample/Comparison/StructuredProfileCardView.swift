import StructuredLayout
import UIKit

final class StructuredProfileCardView: UIView {
    private let elements = ProfileCardElements()
    private var handle: LayoutHandle?

    var layoutTree: String {
        handle?.debugDescription ?? "Layout is not installed"
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureProfileCard(self)
        installLayout()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureProfileCard(self)
        installLayout()
    }

    private func installLayout() {
        // comparison-layout-start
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

                elements.divider
                    .height(1)
                    .padding(.horizontal, 16)

                Row(spacing: 8, distribution: .equalSize) {
                    elements.postsLabel
                    elements.followersLabel
                    elements.followingLabel
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        // comparison-layout-end
    }
}
