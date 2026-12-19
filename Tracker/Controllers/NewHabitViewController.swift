import UIKit

final class NewHabitViewController: UIViewController {
    var onCreate: ((Tracker, String) -> Void)?

    private let category = "Важное"
    private let nameField = UITextField()
    private let createButton = UIButton(type: .system)
    private let scheduleButton = UIButton(type: .system)
    private var schedule: Set<Weekday> = []

    private var name: String {
        nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(resource: .ypWhite)
        setupForm()
        updateCreateButton()
    }

    private func setupForm() {
        let titleLabel = UILabel()
        titleLabel.text = "Новая привычка"
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = UIColor(resource: .ypBlack)

        let scrollView = UIScrollView()
        scrollView.keyboardDismissMode = .onDrag
        let tap = UITapGestureRecognizer(target: self, action: #selector(hideKeyboard))
        tap.cancelsTouchesInView = false
        scrollView.addGestureRecognizer(tap)

        let background = UIColor(resource: .ypGray).withAlphaComponent(0.1)
        nameField.backgroundColor = background
        nameField.layer.cornerRadius = 16
        nameField.textColor = UIColor(resource: .ypBlack)
        nameField.attributedPlaceholder = NSAttributedString(
            string: "Введите название трекера",
            attributes: [.foregroundColor: UIColor(resource: .ypGray)]
        )
        nameField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
        nameField.leftViewMode = .always
        nameField.clearButtonMode = .whileEditing
        nameField.returnKeyType = .done
        nameField.addTarget(self, action: #selector(hideKeyboard), for: .editingDidEndOnExit)
        nameField.addTarget(self, action: #selector(updateCreateButton), for: .editingChanged)

        let categoryButton = UIButton(type: .system)
        configureRow(categoryButton, title: "Категория", subtitle: category)
        categoryButton.isUserInteractionEnabled = false
        categoryButton.accessibilityTraits.insert(.notEnabled)
        configureRow(scheduleButton, title: "Расписание", subtitle: nil)
        scheduleButton.addTarget(self, action: #selector(scheduleTapped), for: .touchUpInside)

        let rows = UIStackView(arrangedSubviews: [categoryButton, scheduleButton])
        rows.axis = .vertical
        rows.distribution = .fillEqually
        rows.backgroundColor = background
        rows.layer.cornerRadius = 16
        let separator = UIView()
        separator.backgroundColor = UIColor(resource: .ypGray).withAlphaComponent(0.5)
        separator.translatesAutoresizingMaskIntoConstraints = false
        rows.addSubview(separator)

        let cancelButton = UIButton(type: .system)
        cancelButton.setTitle("Отменить", for: .normal)
        cancelButton.setTitleColor(.systemRed, for: .normal)
        cancelButton.layer.borderWidth = 1
        cancelButton.layer.borderColor = UIColor.systemRed.cgColor
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)

        createButton.setTitle("Создать", for: .normal)
        createButton.setTitleColor(.white, for: .normal)
        createButton.setTitleColor(.white, for: .disabled)
        createButton.addTarget(self, action: #selector(createTapped), for: .touchUpInside)
        for button in [cancelButton, createButton] {
            button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
            button.layer.cornerRadius = 16
        }
        let buttons = UIStackView(arrangedSubviews: [cancelButton, createButton])
        buttons.spacing = 8
        buttons.distribution = .fillEqually

        for item in [titleLabel, scrollView, buttons] {
            item.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(item)
        }
        for item in [nameField, rows] {
            item.translatesAutoresizingMaskIntoConstraints = false
            scrollView.addSubview(item)
        }

        let safeArea = view.safeAreaLayoutGuide
        let content = scrollView.contentLayoutGuide
        let bottom = buttons.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor, constant: -16)
        bottom.priority = .defaultHigh
        let aboveKeyboard = buttons.bottomAnchor.constraint(
            lessThanOrEqualTo: view.keyboardLayoutGuide.topAnchor, constant: -12
        )
        aboveKeyboard.priority = UILayoutPriority(999)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 28),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 40),
            scrollView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 16),
            scrollView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -16),
            scrollView.bottomAnchor.constraint(equalTo: buttons.topAnchor, constant: -12),

            nameField.topAnchor.constraint(equalTo: content.topAnchor),
            nameField.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            nameField.trailingAnchor.constraint(equalTo: content.trailingAnchor),
            nameField.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            nameField.heightAnchor.constraint(equalToConstant: 75),
            rows.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: 24),
            rows.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            rows.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),
            rows.heightAnchor.constraint(equalToConstant: 150),
            rows.bottomAnchor.constraint(equalTo: content.bottomAnchor),
            separator.centerYAnchor.constraint(equalTo: rows.centerYAnchor),
            separator.leadingAnchor.constraint(equalTo: rows.leadingAnchor, constant: 16),
            separator.trailingAnchor.constraint(equalTo: rows.trailingAnchor, constant: -16),
            separator.heightAnchor.constraint(equalToConstant: 0.5),

            buttons.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 20),
            buttons.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -20),
            bottom,
            aboveKeyboard,
            scrollView.heightAnchor.constraint(greaterThanOrEqualToConstant: 75),
            buttons.heightAnchor.constraint(equalToConstant: 60)
        ])
    }

    private func configureRow(_ button: UIButton, title: String, subtitle: String?) {
        var config = UIButton.Configuration.plain()
        config.attributedTitle = AttributedString(title, attributes: AttributeContainer([
            .font: UIFont.systemFont(ofSize: 17)
        ]))
        config.subtitle = subtitle
        config.subtitleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var attributes = incoming
            attributes.font = .systemFont(ofSize: 17)
            attributes.foregroundColor = UIColor(resource: .ypGray)
            return attributes
        }
        config.baseForegroundColor = UIColor(resource: .ypBlack)
        config.titleAlignment = .leading
        config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 34)
        button.configuration = config
        button.contentHorizontalAlignment = .leading
        let arrow = UIImageView(image: UIImage(systemName: "chevron.right"))
        arrow.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold)
        arrow.tintColor = UIColor(resource: .ypGray)
        arrow.translatesAutoresizingMaskIntoConstraints = false
        button.addSubview(arrow)
        NSLayoutConstraint.activate([
            arrow.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            arrow.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -16)
        ])
    }

    @objc private func hideKeyboard() {
        nameField.resignFirstResponder()
    }

    @objc private func updateCreateButton() {
        createButton.isEnabled = !name.isEmpty && !schedule.isEmpty
        createButton.backgroundColor = createButton.isEnabled ? UIColor(resource: .ypBlack) : UIColor(resource: .ypGray)
    }

    @objc private func scheduleTapped() {
        hideKeyboard()
        let controller = ScheduleViewController()
        controller.selectedDays = schedule
        controller.onDone = { [weak self] days in
            guard let self else { return }
            self.schedule = days
            let titles = Weekday.ordered.filter { days.contains($0) }.map(\.shortTitle)
            let summary = days.count == 7 ? "Каждый день" : titles.joined(separator: ", ")
            self.scheduleButton.configuration?.subtitle = summary.isEmpty ? nil : summary
            self.updateCreateButton()
        }
        present(controller, animated: true)
    }

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }

    @objc private func createTapped() {
        guard !name.isEmpty, !schedule.isEmpty else { return }
        createButton.isEnabled = false
        let tracker = Tracker(id: UUID(), name: name, color: UIColor(resource: .ypBlue),
                              emoji: "⭐️", schedule: schedule)
        onCreate?(tracker, category)
        dismiss(animated: true)
    }
}
