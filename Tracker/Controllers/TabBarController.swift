//
//  TabBarController.swift
//  Tracker
//
//  Created by Semen Davydov on 19.12.2026.
//

import UIKit

final class TabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()

        setupTabBar()
        setupAppearance()
    }

    private func setupTabBar() {
        let trackersViewController = TrackersViewController()
        let statisticsViewController = StatisticsViewController()

        let trackersNavigationController = UINavigationController(
            rootViewController: trackersViewController
        )

        let statisticsNavigationController = UINavigationController(
            rootViewController: statisticsViewController
        )

        trackersNavigationController.tabBarItem = UITabBarItem(
            title: "Трекеры",
            image: UIImage(systemName: "record.circle.fill"),
            tag: 0
        )

        statisticsNavigationController.tabBarItem = UITabBarItem(
            title: "Статистика",
            image: UIImage(systemName: "hare.fill"),
            tag: 1
        )

        viewControllers = [
            trackersNavigationController,
            statisticsNavigationController
        ]
    }
    private func setupAppearance() {
        tabBar.tintColor = UIColor(resource: .ypBlue)
        tabBar.unselectedItemTintColor = UIColor(resource: .ypGray)
        tabBar.backgroundColor = UIColor(resource: .ypWhite)
    }
}
