import UIKit

@MainActor
final class ProfileCardElements {
    let bannerView = UIView()
    let bannerTitle = UILabel()
    let avatarView = UIView()
    let nameLabel = UILabel()
    let detailLabel = UILabel()
    let followButton = UIButton(type: .system)
    let divider = UIView()
    let postsLabel = UILabel()
    let followersLabel = UILabel()
    let followingLabel = UILabel()

    init() {
        bannerView.backgroundColor = .systemIndigo
        bannerTitle.text = "UIKit • Auto Layout • SnapKit friendly"
        bannerTitle.textColor = .white
        bannerTitle.font = .preferredFont(forTextStyle: .headline)
        bannerTitle.textAlignment = .center

        avatarView.backgroundColor = .systemPurple
        avatarView.layer.cornerRadius = 32

        nameLabel.text = "Ada Lovelace"
        nameLabel.font = .preferredFont(forTextStyle: .headline)

        detailLabel.text = "Building clear and composable interfaces"
        detailLabel.font = .preferredFont(forTextStyle: .subheadline)
        detailLabel.textColor = .secondaryLabel
        detailLabel.numberOfLines = 0

        followButton.setTitle("Follow", for: .normal)
        divider.backgroundColor = .separator

        configureMetric(postsLabel, value: "128", title: "Posts")
        configureMetric(followersLabel, value: "12.4K", title: "Followers")
        configureMetric(followingLabel, value: "346", title: "Following")
    }

    var allViews: [UIView] {
        [
            bannerView, bannerTitle, avatarView, nameLabel, detailLabel,
            followButton, divider, postsLabel, followersLabel, followingLabel
        ]
    }

    private func configureMetric(_ label: UILabel, value: String, title: String) {
        let text = NSMutableAttributedString(
            string: value,
            attributes: [.font: UIFont.preferredFont(forTextStyle: .headline)]
        )
        text.append(NSAttributedString(
            string: "\n\(title)",
            attributes: [
                .font: UIFont.preferredFont(forTextStyle: .caption1),
                .foregroundColor: UIColor.secondaryLabel
            ]
        ))
        label.attributedText = text
        label.numberOfLines = 2
        label.textAlignment = .center
    }
}

@MainActor
func configureProfileCard(_ view: UIView) {
    view.backgroundColor = .secondarySystemGroupedBackground
    view.layer.cornerRadius = 20
    view.layer.cornerCurve = .continuous
    view.clipsToBounds = true
}
