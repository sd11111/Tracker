import UIKit

final class ScheduleViewController: UIViewController {
    var selectedDays: Set<Weekday> = []
    var onDone: ((Set<Weekday>) -> Void)?

    private let tableView = UITableView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(resource: .ypWhite)

        let titleLabel = UILabel()
        titleLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        titleLabel.text = "Расписание"
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = UIColor(resource: .ypBlack)

        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "DayCell")
        tableView.rowHeight = 75
        tableView.layer.cornerRadius = 16
        tableView.backgroundColor = .clear
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.allowsSelection = false
        tableView.alwaysBounceVertical = false

        let doneButton = UIButton(type: .system)
        doneButton.setTitle("Готово", for: .normal)
        doneButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        doneButton.setTitleColor(.white, for: .normal)
        doneButton.backgroundColor = UIColor(resource: .ypBlack)
        doneButton.layer.cornerRadius = 16
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)

        for item in [titleLabel, tableView, doneButton] {
            item.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(item)
        }

        let safeArea = view.safeAreaLayoutGuide
        let fullHeight = tableView.heightAnchor.constraint(equalToConstant: 75 * CGFloat(Weekday.ordered.count))
        fullHeight.priority = .defaultHigh
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 28),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 32),
            tableView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -16),
            tableView.bottomAnchor.constraint(lessThanOrEqualTo: doneButton.topAnchor, constant: -16),
            fullHeight,
            doneButton.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 20),
            doneButton.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -20),
            doneButton.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor, constant: -16),
            doneButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }

    @objc private func dayChanged(_ sender: UISwitch) {
        guard let day = Weekday(rawValue: sender.tag) else { return }
        if sender.isOn {
            selectedDays.insert(day)
        } else {
            selectedDays.remove(day)
        }
    }

    @objc private func doneTapped() {
        onDone?(selectedDays)
        dismiss(animated: true)
    }
}

extension ScheduleViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        Weekday.ordered.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DayCell", for: indexPath)
        let day = Weekday.ordered[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = day.title
        content.textProperties.color = UIColor(resource: .ypBlack)
        cell.contentConfiguration = content
        cell.backgroundColor = UIColor(resource: .ypGray).withAlphaComponent(0.1)

        let toggle = UISwitch()
        toggle.onTintColor = UIColor(resource: .ypBlue)
        toggle.tag = day.rawValue
        toggle.isOn = selectedDays.contains(day)
        toggle.accessibilityLabel = day.title
        toggle.addTarget(self, action: #selector(dayChanged), for: .valueChanged)
        cell.accessoryView = toggle
        return cell
    }
}
