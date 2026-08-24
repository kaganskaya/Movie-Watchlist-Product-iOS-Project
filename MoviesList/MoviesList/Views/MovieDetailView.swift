//
//  MovieDetailView.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//
import SwiftUI

struct MovieDetailView: View {
    @StateObject private var viewModel: MovieDetailViewModel

    init(viewModel: MovieDetailViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                ProgressView("Loading details...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .loaded(let detail):
                detailContent(detail)
            case .failed(let message):
                ContentUnavailableView(
                    "Unable to load details",
                    systemImage: "exclamationmark.triangle",
                    description: Text(message)
                )
            }
        }
        .navigationTitle(viewModel.movie.title)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            viewModel.load()
        }
    }

    @ViewBuilder
    private func detailContent(_ detail: MovieDetail) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 16) {
                    CachedAsyncImage(url: detail.posterURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .failure:
                            Image(systemName: "film")
                                .resizable()
                                .scaledToFit()
                                .foregroundStyle(.secondary)
                        case .empty:
                            ProgressView()
                        }
                    }
                    .frame(width: 120, height: 180)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                    VStack(alignment: .leading, spacing: 8) {
                        if let year = detail.releaseYear {
                            DetailRowView(title: "Release", value: year)
                        }
                        if let runtime = detail.formattedRuntime {
                            DetailRowView(title: "Runtime", value: runtime)
                        }
                        if let rating = detail.voteAverage {
                            DetailRowView(title: "Rating", value: String(format: "%.1f / 10", rating))
                        }
                        if !detail.genreNames.isEmpty {
                            DetailRowView(title: "Genres", value: detail.genreNames)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Overview")
                        .font(.headline)
                    Text(detail.overview.isEmpty ? "No overview available." : detail.overview)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                Button {
                    viewModel.toggleWatchlist()
                } label: {
                    Label(
                        viewModel.isInWatchlist ? "Remove from Watchlist" : "Add to Watchlist",
                        systemImage: viewModel.isInWatchlist ? "bookmark.fill" : "bookmark"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding(.top, 8)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
}

private struct DetailRowView: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline)
        }
    }
}

#Preview {
    NavigationStack {
        MovieDetailView(
            viewModel: MovieDetailViewModel(movie: Movie(id: 1, title: "Sample Movie",
                                                         overview: "Overview"),
                                            api: MovieAPI(), watchlistStore: WatchlistStore()
            )
        )
    }
}

