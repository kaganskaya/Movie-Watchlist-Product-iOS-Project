//
//  WatchlistStore.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//

import Foundation
import Combine

protocol WatchlistStoreProtocol {
    var movies: [Movie] { get }
    var watchlistIDs: Set<Int> { get }
    var watchlistPublisher: AnyPublisher<Set<Int>, Never> { get }
    func isInWatchlist(_ id: Int) -> Bool
    func add(_ movie: Movie)
    func remove(id: Int)
    func toggle(_ movie: Movie)
}

final class WatchlistStore: ObservableObject, WatchlistStoreProtocol {
    @Published private(set) var movies: [Movie]
    private let defaults: UserDefaults
    private let key = "watchlistMovies"
    var watchlistIDs: Set<Int> {
        Set(movies.map(\.id))
    }
    var watchlistPublisher: AnyPublisher<Set<Int>, Never> {
        $movies
            .map { Set($0.map(\.id)) }
            .eraseToAnyPublisher()
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: key),
           let stored = try? JSONDecoder().decode([Movie].self, from: data) {
            self.movies = stored
        } else {
            self.movies = []
        }
    }

    func isInWatchlist(_ id: Int) -> Bool {
        movies.contains { $0.id == id }
    }

    func add(_ movie: Movie) {
        guard !isInWatchlist(movie.id) else {
            return
        }
        movies.append(movie)
        persist()
    }

    func remove(id: Int) {
        movies.removeAll { $0.id == id }
        persist()
    }

    func toggle(_ movie: Movie) {
        if isInWatchlist(movie.id) {
            remove(id: movie.id)
        } else {
            add(movie)
        }
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(movies) else { return }
        defaults.set(data, forKey: key)
    }
}
