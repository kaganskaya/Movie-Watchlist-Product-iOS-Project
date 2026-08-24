//
//  MovieListView.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//
import SwiftUI
import Combine

struct MovieListView: View {
    @StateObject private var viewModel: MovieListViewModel
    private let selectedMovie: PassthroughSubject<Movie, Never>

    init(viewModel: MovieListViewModel,
         selectedMovie: PassthroughSubject<Movie, Never>) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.selectedMovie = selectedMovie
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .idle, .loading:
                ProgressView("Loading movies...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .loaded:
                List(viewModel.movies) { movie in
                    Button {
                        selectedMovie.send(movie)
                    } label: {
                        MovieRowView(
                            movie: movie,
                            isInWatchlist: viewModel.isInWatchlist(movie)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .listStyle(.plain)
                .refreshable {
                    viewModel.load()
                }
            case .failed(let message):
                ContentUnavailableView(
                    "Unable to load",
                    systemImage: "exclamationmark.triangle",
                    description: Text(message)
                )
            }
        }
        .navigationTitle("Movies")
        .task {
            if case .idle = viewModel.state {
                viewModel.load()
            }
        }
    }
}

#Preview {
    NavigationStack {
        let store = WatchlistStore()
        let selectedMovie = PassthroughSubject<Movie, Never>()
        MovieListView(viewModel: MovieListViewModel(api: MovieAPI(),
                                                    watchlistStore: store),
                      selectedMovie: selectedMovie
        )
    }
}
