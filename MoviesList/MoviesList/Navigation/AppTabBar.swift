//
//  AppTabBar.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//

import UIKit
import SwiftUI

final class AppTabBarController: UITabBarController {
    private let dependencies: AppDependencies
    private var coordinators: [AnyObject] = []

    init(watchlistStore: WatchlistStore, dependencies: AppDependencies = .live) {
        self.dependencies = dependencies
        super.init(nibName: nil, bundle: nil)
        configureTabs(watchlistStore: watchlistStore)
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = .systemBackground
        tabBar.standardAppearance = tabAppearance
        tabBar.scrollEdgeAppearance = tabAppearance
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureTabs(watchlistStore: WatchlistStore) {
        let moviesCoordinator = MoviesCoordinator(
            dependencies: dependencies,
            watchlistStore: watchlistStore
        )
        let watchlistCoordinator = WatchlistCoordinator(
            dependencies: dependencies,
            watchlistStore: watchlistStore
        )

        let moviesNavigationController = moviesCoordinator.start()
        moviesNavigationController.tabBarItem = UITabBarItem(title: "Movies", image: UIImage(systemName: "film"), tag: 0)

        let watchlistNavigationController = watchlistCoordinator.start()
        watchlistNavigationController.tabBarItem = UITabBarItem(title: "Watchlist", image: UIImage(systemName: "bookmark"), tag: 1)

        coordinators = [moviesCoordinator, watchlistCoordinator]
        viewControllers = [moviesNavigationController, watchlistNavigationController]
    }
}

struct AppRootView: UIViewControllerRepresentable {
    @EnvironmentObject private var watchlistStore: WatchlistStore
    let dependencies: AppDependencies

    func makeUIViewController(context: Context) -> AppTabBarController {
        AppTabBarController(watchlistStore: watchlistStore, dependencies: dependencies)
    }

    func updateUIViewController(_ uiViewController: AppTabBarController, context: Context) {}
}
