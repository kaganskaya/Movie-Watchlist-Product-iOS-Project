//
//  WatchListViewModel.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//
import Foundation
import Combine

@MainActor
final class WatchlistViewModel: ObservableObject {
    @Published private(set) var movies: [Movie] = []

    private let watchlistStore: WatchlistStoreProtocol
    private var cancellables = Set<AnyCancellable>()

    init(watchlistStore: WatchlistStoreProtocol) {
        self.watchlistStore = watchlistStore
        self.movies = sorted(watchlistStore.movies)

        watchlistStore.watchlistPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                self.movies = self.sorted(self.watchlistStore.movies)
            }
            .store(in: &cancellables)
    }

    private func sorted(_ movies: [Movie]) -> [Movie] {
        movies.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }
}

