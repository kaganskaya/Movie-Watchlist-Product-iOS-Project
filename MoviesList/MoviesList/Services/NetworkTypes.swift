//
//  NetworkTypes.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//

import Foundation

typealias HTTPCode = Int
typealias HTTPCodes = Range<HTTPCode>

extension HTTPCodes {
    static let success = 200 ..< 300
}

enum APIError: LocalizedError {
    case invalidResponse
    case statusCode(Int)
    case decodingFailed
    case missingAPIKey

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid server response"
        case .statusCode(let code):
            return "Server returned status code \(code)"
        case .decodingFailed:
            return "Failed to parse server data"
        case .missingAPIKey:
            return "TMDB API key is missing"
        }
    }
}
