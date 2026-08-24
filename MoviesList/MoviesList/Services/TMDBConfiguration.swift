//
//  TMDBConfiguration.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//

import Foundation

enum TMDBConfiguration {
    static let apiKey = Bundle.main.object(forInfoDictionaryKey: "TMDB_API_KEY") as? String ?? ""

    static let apiBaseURL = URL(string: "https://api.themoviedb.org/3")!
    static let imageBaseURL = URL(string: "https://image.tmdb.org/t/p/w500")!

    static func posterURL(for path: String?) -> URL? {
        guard let path, !path.isEmpty else {
            return nil
        }
        return imageBaseURL.appending(path: path)
    }
}
