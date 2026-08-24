//
//  MovieRowView.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//
import SwiftUI

struct MovieRowView: View {
    let movie: Movie
    let isInWatchlist: Bool

    var body: some View {
        HStack(spacing: 12) {
            CachedAsyncImage(url: movie.posterURL) { phase in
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
            .frame(width: 44, height: 66)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(movie.title)
                    .font(.headline)
                    .lineLimit(2)
                if let year = movie.releaseYear {
                    Text(year)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            if isInWatchlist {
                Image(systemName: "bookmark.fill")
                    .foregroundStyle(.blue)
                    .accessibilityLabel("In watchlist")
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    MovieRowView(
        movie: Movie(id: 1, title: "Sample Movie", overview: "Overview", releaseDate: "2024-01-01"),
        isInWatchlist: true
    )
    .padding()
}

