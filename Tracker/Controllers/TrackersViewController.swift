import UIKit

final class TrackersViewController: UIViewController {

    private var categories: [TrackerCategory] = []
    private var completedTrackers: [TrackerRecord] = []

    private var currentDate: Date = Date()
    private var completedTrackerIDs: Set<UUID> = []
    private var completionCounts: [UUID: Int] = [:]
    private var visibleCategories: [TrackerCategory] = []
    private let datePicker = UIDatePicker()
    private let searchBar = UISearchBar()
    private let emptyState = UIView()
    private let collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: UICollectionViewFlowLayout()
    )

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = UIColor(resource: .ypWhite)

        setupNavigationBar()
        setupCollectionView()
        setupEmptyState()
        updateTrackers()
    }

    private func addTracker(_ tracker: Tracker, to categoryTitle: String) {
        if let index = categories.firstIndex(where: { $0.title == categoryTitle }) {
            let category = categories[index]
            let updatedCategory = TrackerCategory(
                title: category.title,
                trackers: category.trackers + [tracker]
            )
            var updatedCategories = categories
            updatedCategories[index] = updatedCategory
            categories = updatedCategories
        } else {
            let category = TrackerCategory(title: categoryTitle, trackers: [tracker])
            categories = categories + [category]
        }
        updateTrackers()
    }

    private func toggleTrackerCompletion(_ tracker: Tracker) {
        let calendar = Calendar.current
        guard calendar.compare(currentDate, to: Date(), toGranularity: .day) != .orderedDescending else { return }

        if completedTrackerIDs.contains(tracker.id) {
            completedTrackers.removeAll {
                $0.trackerID == tracker.id && calendar.isDate($0.date, inSameDayAs: currentDate)
            }
            completedTrackerIDs.remove(tracker.id)
            completionCounts[tracker.id, default: 0] -= 1
        } else {
            let record = TrackerRecord(trackerID: tracker.id, date: currentDate)
            completedTrackers.append(record)
            completedTrackerIDs.insert(tracker.id)
            completionCounts[tracker.id, default: 0] += 1
        }
    }

    private func setupNavigationBar() {
        navigationItem.title = "Трекеры"

        navigationController?.navigationBar.prefersLargeTitles = true

        navigationItem.largeTitleDisplayMode = .always

        navigationController?.navigationBar.largeTitleTextAttributes = [
            .foregroundColor: UIColor(resource: .ypBlack),
            .font: UIFont.systemFont(ofSize: 34, weight: .bold)
        ]

        let addButton = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(addTrackerButtonTapped)
        )

        addButton.tintColor = UIColor(resource: .ypBlack)

        navigationItem.leftBarButtonItem = addButton

        datePicker.date = currentDate
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .compact
        datePicker.locale = Locale(identifier: "ru_RU")
        datePicker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: datePicker)
    }

    private func setupCollectionView() {
        searchBar.placeholder = "Поиск"
        searchBar.searchBarStyle = .minimal
        searchBar.delegate = self
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(searchBar)

        collectionView.backgroundColor = UIColor(resource: .ypWhite)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.keyboardDismissMode = .onDrag
        collectionView.alwaysBounceVertical = true
        collectionView.register(TrackerCell.self, forCellWithReuseIdentifier: TrackerCell.reuseIdentifier)
        collectionView.register(
            TrackerCategoryHeader.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: TrackerCategoryHeader.reuseIdentifier
        )
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            collectionView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    @objc private func dateChanged() {
        currentDate = datePicker.date
        completedTrackerIDs = Set(completedTrackers.compactMap { record in
            Calendar.current.isDate(record.date, inSameDayAs: currentDate) ? record.trackerID : nil
        })
        updateTrackers()
    }

    private func updateTrackers() {
        let day = Calendar.current.component(.weekday, from: currentDate)
        guard let weekday = Weekday(rawValue: day) else { return }
        let query = searchBar.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        visibleCategories = categories.compactMap { category in
            let trackers = category.trackers.filter { tracker in
                let matchesDay = tracker.schedule.isEmpty || tracker.schedule.contains(weekday)
                let matchesSearch = query.isEmpty || tracker.name.localizedCaseInsensitiveContains(query)
                return matchesDay && matchesSearch
            }
            guard !trackers.isEmpty else { return nil }
            return TrackerCategory(title: category.title, trackers: trackers)
        }
        emptyState.isHidden = !visibleCategories.isEmpty
        collectionView.reloadData()
    }

    private func setupEmptyState() {
        let imageView = UIImageView(image: UIImage(resource: .emptyTrackers))
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = "Что будем отслеживать?"
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor(resource: .ypBlack)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false

        emptyState.isUserInteractionEnabled = false
        emptyState.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyState)
        emptyState.addSubview(imageView)
        emptyState.addSubview(label)

        NSLayoutConstraint.activate([
            emptyState.leadingAnchor.constraint(equalTo: collectionView.leadingAnchor),
            emptyState.trailingAnchor.constraint(equalTo: collectionView.trailingAnchor),
            emptyState.topAnchor.constraint(equalTo: collectionView.topAnchor),
            emptyState.bottomAnchor.constraint(equalTo: collectionView.bottomAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 80),
            imageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: emptyState.centerYAnchor, constant: -13),

            label.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 8),
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            label.heightAnchor.constraint(equalToConstant: 18)
        ])
    }

    @objc private func addTrackerButtonTapped() {
        view.endEditing(true)
        let controller = NewHabitViewController()
        controller.onCreate = { [weak self] tracker, category in
            self?.addTracker(tracker, to: category)
        }
        present(controller, animated: true)
    }
}

extension TrackersViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        updateTrackers()
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

extension TrackersViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        visibleCategories.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        visibleCategories[section].trackers.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: TrackerCell.reuseIdentifier, for: indexPath
        ) as? TrackerCell else { return UICollectionViewCell() }

        let tracker = visibleCategories[indexPath.section].trackers[indexPath.item]
        let count = completionCounts[tracker.id, default: 0]
        let isCompleted = completedTrackerIDs.contains(tracker.id)
        let isFuture = Calendar.current.compare(currentDate, to: Date(), toGranularity: .day) == .orderedDescending

        cell.configure(tracker: tracker, count: count, isCompleted: isCompleted, isFuture: isFuture)
        cell.onToggle = { [weak self, weak cell] in
            guard let self, let cell, let path = self.collectionView.indexPath(for: cell) else { return }
            self.toggleTrackerCompletion(tracker)
            self.collectionView.reloadItems(at: [path])
        }
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind, withReuseIdentifier: TrackerCategoryHeader.reuseIdentifier, for: indexPath
        )
        if let header = header as? TrackerCategoryHeader {
            header.titleLabel.text = visibleCategories[indexPath.section].title
        }
        return header
    }
}

extension TrackersViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let width = (collectionView.bounds.width - 32 - 9) / 2
        return CGSize(width: width, height: 140)
    }

    func collectionView(
        _ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        UIEdgeInsets(top: 0, left: 16, bottom: 8, right: 16)
    }

    func collectionView(
        _ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        9
    }

    func collectionView(
        _ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat {
        8
    }

    func collectionView(
        _ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
        referenceSizeForHeaderInSection section: Int
    ) -> CGSize {
        CGSize(width: collectionView.bounds.width, height: 38)
    }
}
