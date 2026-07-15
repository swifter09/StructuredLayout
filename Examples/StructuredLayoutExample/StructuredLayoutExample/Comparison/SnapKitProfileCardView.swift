import SnapKit
import UIKit

final class SnapKitProfileCardView: UIView {
    private let elements = ProfileCardElements()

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
        elements.allViews.forEach(addSubview)

        elements.nameLabel.setContentHuggingPriority(.required, for: .vertical)
        elements.detailLabel.setContentHuggingPriority(.required, for: .vertical)

        elements.bannerView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(84)
        }

        elements.bannerTitle.snp.makeConstraints { make in
            make.edges.equalTo(elements.bannerView)
        }

        elements.avatarView.snp.makeConstraints { make in
            make.centerY.equalTo(elements.detailLabel).offset(-13)
            make.leading.equalToSuperview().offset(16)
            make.size.equalTo(64)
        }

        elements.nameLabel.snp.makeConstraints { make in
            make.top.equalTo(elements.bannerView.snp.bottom).offset(12)
            make.leading.equalTo(elements.avatarView.snp.trailing).offset(12)
            make.trailing.equalTo(elements.followButton.snp.leading).offset(-12)
        }

        elements.detailLabel.snp.makeConstraints { make in
            make.top.equalTo(elements.nameLabel.snp.bottom).offset(4)
            make.leading.trailing.equalTo(elements.nameLabel)
            make.bottom.greaterThanOrEqualTo(elements.avatarView)
        }

        elements.followButton.snp.makeConstraints { make in
            make.centerY.equalTo(elements.avatarView)
            make.trailing.equalToSuperview().offset(-16)
        }

        elements.divider.snp.makeConstraints { make in
            make.top.equalTo(elements.detailLabel.snp.bottom).offset(12)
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
        // comparison-layout-end
    }
}
