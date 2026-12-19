import UIKit

final class TrackerCell: UICollectionViewCell {
    static let reuseIdentifier = "TrackerCell"

    private let card = UIView()
    private let emojiLabel = UILabel()
    private let nameLabel = UILabel()
    private let countLabel = UILabel()
    private let button = UIButton(type: .system)
    var onToggle: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)

        card.layer.cornerRadius = 16
        emojiLabel.font = .systemFont(ofSize: 16)
        emojiLabel.textAlignment = .center
        emojiLabel.backgroundColor = .white.withAlphaComponent(0.3)
        emojiLabel.layer.cornerRadius = 12
        emojiLabel.clipsToBounds = true

        nameLabel.font = .systemFont(ofSize: 12, weight: .medium)
        nameLabel.textColor = .white
        nameLabel.numberOfLines = 2
        countLabel.font = nameLabel.font
        countLabel.textColor = UIColor(resource: .ypBlack)

        button.tintColor = .white
        button.layer.cornerRadius = 17
        button.setPreferredSymbolConfiguration(
            UIImage.SymbolConfiguration(pointSize: 13, weight: .bold), forImageIn: .normal
        )
        button.addTarget(self, action: #selector(buttonTapped), for: .touchUpInside)

        for item in [card, countLabel, button] {
            item.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview(item)
        }
        for label in [emojiLabel, nameLabel] {
            label.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview(label)
        }

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            card.heightAnchor.constraint(equalToConstant: 90),

            emojiLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            emojiLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            emojiLabel.widthAnchor.constraint(equalToConstant: 24),
            emojiLabel.heightAnchor.constraint(equalToConstant: 24),

            nameLabel.leadingAnchor.constraint(equalTo: emojiLabel.leadingAnchor),
            nameLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
            nameLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12),

            button.topAnchor.constraint(equalTo: card.bottomAnchor, constant: 8),
            button.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),
            button.widthAnchor.constraint(equalToConstant: 34),
            button.heightAnchor.constraint(equalToConstant: 34),

            countLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            countLabel.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            countLabel.trailingAnchor.constraint(lessThanOrEqualTo: button.leadingAnchor, constant: -4)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(tracker: Tracker, count: Int, isCompleted: Bool, isFuture: Bool) {
        card.backgroundColor = tracker.color
        emojiLabel.text = tracker.emoji
        nameLabel.text = tracker.name
        countLabel.text = daysText(count)
        button.backgroundColor = tracker.color.withAlphaComponent(isCompleted ? 0.3 : 1)
        button.setImage(UIImage(systemName: isCompleted ? "checkmark" : "plus"), for: .normal)
        button.isEnabled = !isFuture
        button.alpha = isFuture ? 0.45 : 1
        button.accessibilityLabel = isCompleted ? "Снять отметку, " + tracker.name : "Выполнить, " + tracker.name
    }

    private func daysText(_ count: Int) -> String {
        if (11...14).contains(count % 100) {
            return "\(count) дней"
        }
        switch count % 10 {
        case 1: return "\(count) день"
        case 2...4: return "\(count) дня"
        default: return "\(count) дней"
        }
    }

    @objc private func buttonTapped() {
        onToggle?()
    }
}
