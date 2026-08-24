//
//  MoviesListTests.swift
//  MoviesListTests
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//

import XCTest
import Combine
@testable import MoviesList
final class MoviesListTests: XCTestCase {
    @MainActor
    func testLoadMoviesSuccess() {
        let movies = [Movie(id: 1, title: "Arrival", overview: "First contact")]
        let mockAPI = MockMovieAPI(popularResult: .success(movies))
        let store = MockWatchlistStore()
        let viewModel = MovieListViewModel(
            api: mockAPI,
            watchlistStore: store
        )

        viewModel.load()
        mockAPI.completePopularRequest()

        XCTAssertEqual(viewModel.movies, movies)
        XCTAssertEqual(viewModel.state, .loaded)
    }

    @MainActor
    func testWatchlistAddAndRemove() {
        let movie = Movie(id: 42, title: "Inception", overview: "Dreams")
        let suiteName = "MoviesListTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = WatchlistStore(defaults: defaults)

        store.add(movie)
        XCTAssertTrue(store.isInWatchlist(42))
        XCTAssertEqual(store.movies.count, 1)

        store.remove(id: 42)
        XCTAssertFalse(store.isInWatchlist(42))
        XCTAssertTrue(store.movies.isEmpty)
    }

    @MainActor
    func testMovieDetailToggleWatchlist() {
        let movie = Movie(id: 7, title: "Dune", overview: "Sand")
        let mockAPI = MockMovieAPI(
            popularResult: .success([]),
            detailResult: .success(
                MovieDetail(
                    id: 7,
                    title: "Dune",
                    overview: "Sand",
                    posterPath: nil,
                    releaseDate: "2021-01-01",
                    voteAverage: 8.0,
                    runtime: 155,
                    genres: [MovieDetail.Genre(id: 1, name: "Sci-Fi")]
                )
            )
        )
        let watchlistStore = MockWatchlistStore()
        let viewModel = MovieDetailViewModel(movie: movie, api: mockAPI, watchlistStore: watchlistStore)

        viewModel.toggleWatchlist()
        XCTAssertTrue(watchlistStore.isInWatchlist(7))

        viewModel.toggleWatchlist()
        XCTAssertFalse(watchlistStore.isInWatchlist(7))
    }
}

private final class MockMovieAPI: MovieAPIProtocol {
    enum MockError: Error { case network }

    let popularResult: Result<[Movie], Error>
    var detailResult: Result<MovieDetail, Error>?
    private let popularSubject = PassthroughSubject<[Movie], Error>()
    private let detailSubject = PassthroughSubject<MovieDetail, Error>()

    init(
        popularResult: Result<[Movie], Error>,
        detailResult: Result<MovieDetail, Error>? = nil
    ) {
        self.popularResult = popularResult
        self.detailResult = detailResult
    }

    func fetchPopularMovies() -> AnyPublisher<[Movie], Error> {
        popularSubject.eraseToAnyPublisher()
    }

    func fetchMovieDetails(id: Int) -> AnyPublisher<MovieDetail, Error> {
        detailSubject.eraseToAnyPublisher()
    }

    func completePopularRequest() {
        switch popularResult {
        case .success(let movies):
            popularSubject.send(movies)
            popularSubject.send(completion: .finished)
        case .failure(let error):
            popularSubject.send(completion: .failure(error))
        }
    }
}

private final class MockWatchlistStore: WatchlistStoreProtocol {
    private var storedMovies: [Movie]
    private let subject: PassthroughSubject<Set<Int>, Never>

    var movies: [Movie] { storedMovies }
    var watchlistIDs: Set<Int> { Set(storedMovies.map(\.id)) }
    var watchlistPublisher: AnyPublisher<Set<Int>, Never> { subject.eraseToAnyPublisher() }

    init(initialMovies: [Movie] = []) {
        self.storedMovies = initialMovies
        self.subject = PassthroughSubject()
    }

    func isInWatchlist(_ id: Int) -> Bool {
        storedMovies.contains { $0.id == id }
    }

    func add(_ movie: Movie) {
        guard !isInWatchlist(movie.id) else { return }
        storedMovies.append(movie)
        subject.send(watchlistIDs)
    }

    func remove(id: Int) {
        storedMovies.removeAll { $0.id == id }
        subject.send(watchlistIDs)
    }

    func toggle(_ movie: Movie) {
        if isInWatchlist(movie.id) {
            remove(id: movie.id)
        } else {
            add(movie)
        }
    }
}
