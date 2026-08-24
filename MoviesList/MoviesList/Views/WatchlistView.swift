//
//  WatchlistView.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//
import SwiftUI
import Combine

struct WatchlistView: View {
    @StateObject private var viewModel: WatchlistViewModel
    private let selectedMovie: PassthroughSubject<Movie, Never>

    init(viewModel: WatchlistViewModel,
        selectedMovie: PassthroughSubject<Movie, Never>) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.selectedMovie = selectedMovie
    }

    var body: some View {
        Group {
            if viewModel.movies.isEmpty {
                ContentUnavailableView(
                    "Watchlist is empty",
                    systemImage: "bookmark",
                    description: Text("Movies you save will appear here.")
                )
            } else {
                List(viewModel.movies) { movie in
                    Button {
                        selectedMovie.send(movie)
                    } label: {
                        MovieRowView(movie: movie, isInWatchlist: true)
                    }
                    .buttonStyle(.plain)
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Watchlist")
    }
}

#Preview {
    NavigationStack {
        let store = WatchlistStore()
        let selectedMovie = PassthroughSubject<Movie, Never>()
        WatchlistView(viewModel: WatchlistViewModel(watchlistStore: store),
                      selectedMovie: selectedMovie
        )
    }
}
