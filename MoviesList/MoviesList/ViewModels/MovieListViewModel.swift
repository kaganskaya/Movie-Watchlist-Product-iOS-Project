//
//  MovieListViewModel.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//
import Foundation
import Combine

@MainActor
final class MovieListViewModel: ObservableObject {
    enum ViewState: Equatable {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    @Published private(set) var movies: [Movie] = []
    @Published private(set) var state: ViewState = .idle
    @Published private(set) var watchlistIDs: Set<Int> = []

    private let api: MovieAPIProtocol
    private let watchlistStore: WatchlistStoreProtocol
    private var cancellables = Set<AnyCancellable>()

    init(api: MovieAPIProtocol,
         watchlistStore: WatchlistStoreProtocol) {
        self.api = api
        self.watchlistStore = watchlistStore
        self.watchlistIDs = watchlistStore.watchlistIDs

        watchlistStore.watchlistPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] ids in
                self?.watchlistIDs = ids
            }
            .store(in: &cancellables)
    }

    func load() {
        state = .loading
        api.fetchPopularMovies()
            .sink { [weak self] completion in
                guard let self else { return }
                if case .failure(let error) = completion {
                    let message = (error as? LocalizedError)?.errorDescription ?? "Failed to load movies"
                    self.state = .failed(message)
                }
            } receiveValue: { [weak self] movies in
                guard let self else { return }
                self.movies = movies
                self.state = .loaded
            }
            .store(in: &cancellables)
    }

    func isInWatchlist(_ movie: Movie) -> Bool {
        watchlistIDs.contains(movie.id)
    }
}

