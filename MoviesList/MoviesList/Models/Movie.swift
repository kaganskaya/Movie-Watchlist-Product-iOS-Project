//
//  Moview.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//

import Foundation

struct Movie: Codable, Identifiable, Equatable, Hashable {
    let id: Int
    let title: String
    let overview: String
    let posterPath: String?
    let releaseDate: String?
    let voteAverage: Double?

    enum CodingKeys: String, CodingKey {
        case id, title, overview
        case posterPath = "poster_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
    }

    var posterURL: URL? {
        TMDBConfiguration.posterURL(for: posterPath)
    }

    var releaseYear: String? {
        guard let releaseDate, releaseDate.count >= 4 else { return nil }
        return String(releaseDate.prefix(4))
    }

    init(id: Int,
        title: String,
        overview: String,
        posterPath: String? = nil,
        releaseDate: String? = nil,
        voteAverage: Double? = nil) {
        self.id = id
        self.title = title
        self.overview = overview
        self.posterPath = posterPath
        self.releaseDate = releaseDate
        self.voteAverage = voteAverage
    }
}

struct MovieListResponse: Decodable {
    let results: [Movie]
}

struct MovieDetail: Decodable, Equatable {
    let id: Int
    let title: String
    let overview: String
    let posterPath: String?
    let releaseDate: String?
    let voteAverage: Double?
    let runtime: Int?
    let genres: [Genre]

    struct Genre: Decodable, Equatable {
        let id: Int
        let name: String
    }

    enum CodingKeys: String, CodingKey {
        case id, title, overview, runtime, genres
        case posterPath = "poster_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
    }

    var posterURL: URL? {
        TMDBConfiguration.posterURL(for: posterPath)
    }

    var releaseYear: String? {
        guard let releaseDate, releaseDate.count >= 4 else { return nil }
        return String(releaseDate.prefix(4))
    }

    var genreNames: String {
        genres.map(\.name).joined(separator: ", ")
    }

    var formattedRuntime: String? {
        guard let runtime, runtime > 0 else { return nil }
        let hours = runtime / 60
        let minutes = runtime % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }

    init(id: Int,
        title: String,
        overview: String,
        posterPath: String? = nil,
        releaseDate: String? = nil,
        voteAverage: Double? = nil,
        runtime: Int? = nil,
        genres: [Genre] = []) {
        self.id = id
        self.title = title
        self.overview = overview
        self.posterPath = posterPath
        self.releaseDate = releaseDate
        self.voteAverage = voteAverage
        self.runtime = runtime
        self.genres = genres
    }
}
