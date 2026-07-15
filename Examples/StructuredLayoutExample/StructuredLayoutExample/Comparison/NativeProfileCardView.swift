import UIKit

final class NativeProfileCardView: UIView {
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
        elements.allViews.forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }

        elements.nameLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
        elements.detailLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

        NSLayoutConstraint.activate([
            elements.bannerView.topAnchor.constraint(equalTo: topAnchor),
            elements.bannerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            elements.bannerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            elements.bannerView.heightAnchor.constraint(equalToConstant: 84),

            elements.bannerTitle.topAnchor.constraint(equalTo: elements.bannerView.topAnchor),
            elements.bannerTitle.leadingAnchor.constraint(equalTo: elements.bannerView.leadingAnchor),
            elements.bannerTitle.trailingAnchor.constraint(equalTo: elements.bannerView.trailingAnchor),
            elements.bannerTitle.bottomAnchor.constraint(equalTo: elements.bannerView.bottomAnchor),

            elements.avatarView.topAnchor.constraint(equalTo: elements.bannerView.bottomAnchor, constant: 12),
            elements.avatarView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            elements.avatarView.widthAnchor.constraint(equalToConstant: 64),
            elements.avatarView.heightAnchor.constraint(equalToConstant: 64),

            elements.nameLabel.topAnchor.constraint(equalTo: elements.avatarView.topAnchor, constant: 6),
            elements.nameLabel.leadingAnchor.constraint(equalTo: elements.avatarView.trailingAnchor, constant: 12),
            elements.nameLabel.trailingAnchor.constraint(equalTo: elements.followButton.leadingAnchor, constant: -12),

            elements.detailLabel.topAnchor.constraint(equalTo: elements.nameLabel.bottomAnchor, constant: 4),
            elements.detailLabel.leadingAnchor.constraint(equalTo: elements.nameLabel.leadingAnchor),
            elements.detailLabel.trailingAnchor.constraint(equalTo: elements.nameLabel.trailingAnchor),
            elements.detailLabel.bottomAnchor.constraint(lessThanOrEqualTo: elements.avatarView.bottomAnchor),

            elements.followButton.centerYAnchor.constraint(equalTo: elements.avatarView.centerYAnchor),
            elements.followButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),

            elements.divider.topAnchor.constraint(equalTo: elements.avatarView.bottomAnchor, constant: 12),
            elements.divider.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            elements.divider.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            elements.divider.heightAnchor.constraint(equalToConstant: 1),

            elements.postsLabel.topAnchor.constraint(equalTo: elements.divider.bottomAnchor, constant: 12),
            elements.postsLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            elements.postsLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16),

            elements.followersLabel.topAnchor.constraint(equalTo: elements.postsLabel.topAnchor),
            elements.followersLabel.leadingAnchor.constraint(equalTo: elements.postsLabel.trailingAnchor, constant: 8),
            elements.followersLabel.widthAnchor.constraint(equalTo: elements.postsLabel.widthAnchor),
            elements.followersLabel.bottomAnchor.constraint(equalTo: elements.postsLabel.bottomAnchor),

            elements.followingLabel.topAnchor.constraint(equalTo: elements.postsLabel.topAnchor),
            elements.followingLabel.leadingAnchor.constraint(equalTo: elements.followersLabel.trailingAnchor, constant: 8),
            elements.followingLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            elements.followingLabel.widthAnchor.constraint(equalTo: elements.postsLabel.widthAnchor),
            elements.followingLabel.bottomAnchor.constraint(equalTo: elements.postsLabel.bottomAnchor)
        ])
        // comparison-layout-end
    }
}
