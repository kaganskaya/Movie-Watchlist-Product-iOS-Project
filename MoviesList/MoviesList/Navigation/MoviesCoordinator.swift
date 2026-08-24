//
//  MoviesCoordinator.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//

import SwiftUI
import UIKit
import Combine

@MainActor
final class MoviesCoordinator {
    private let dependencies: AppDependencies
    private let watchlistStore: WatchlistStore
    private let navigationController = UINavigationController()
    private let selectedMovie = PassthroughSubject<Movie, Never>()
    private var cancellables = Set<AnyCancellable>()

    init(dependencies: AppDependencies, watchlistStore: WatchlistStore) {
        self.dependencies = dependencies
        self.watchlistStore = watchlistStore
    }

    func start() -> UINavigationController {
        selectedMovie
            .receive(on: DispatchQueue.main)
            .sink { [weak self] movie in
                self?.showDetails(for: movie)
            }
            .store(in: &cancellables)

        let viewModel = MovieListViewModel(
            api: dependencies.api,
            watchlistStore: watchlistStore
        )
        let rootView = MovieListView(viewModel: viewModel, selectedMovie: selectedMovie)
        navigationController.setViewControllers(
            [UIHostingController(rootView: rootView)],
            animated: false
        )
        return navigationController
    }

    private func showDetails(for movie: Movie) {
        let viewModel = MovieDetailViewModel(
            movie: movie,
            api: dependencies.api,
            watchlistStore: watchlistStore
        )
        navigationController.pushViewController(
            UIHostingController(rootView: MovieDetailView(viewModel: viewModel)),
            animated: true
        )
    }
}
