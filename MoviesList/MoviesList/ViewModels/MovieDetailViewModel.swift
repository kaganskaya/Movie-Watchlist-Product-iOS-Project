//
//  MovieDetailViewModel.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//
import Foundation
import Combine

@MainActor
final class MovieDetailViewModel: ObservableObject {
    enum ViewState: Equatable {
        case loading
        case loaded(MovieDetail)
        case failed(String)
    }
    let movie: Movie
    @Published private(set) var state: ViewState = .loading
    @Published private(set) var isInWatchlist = false
    
    private let api: MovieAPIProtocol
    private let watchlistStore: WatchlistStoreProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(movie: Movie,
        api: MovieAPIProtocol,
        watchlistStore: WatchlistStoreProtocol) {
        self.movie = movie
        self.api = api
        self.watchlistStore = watchlistStore
        self.isInWatchlist = watchlistStore.isInWatchlist(movie.id)

        watchlistStore.watchlistPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] ids in
                guard let self else { return }
                self.isInWatchlist = ids.contains(self.movie.id)
            }
            .store(in: &cancellables)
    }

    func load() {
        state = .loading
        api.fetchMovieDetails(id: movie.id)
            .sink { [weak self] completion in
                guard let self else { return }
                if case .failure(let error) = completion {
                    let message = (error as? LocalizedError)?.errorDescription ?? "Failed to load movie details"
                    self.state = .failed(message)
                }
            } receiveValue: { [weak self] detail in
                self?.state = .loaded(detail)
            }
            .store(in: &cancellables)
    }

    func toggleWatchlist() {
        watchlistStore.toggle(movie)
    }
}
