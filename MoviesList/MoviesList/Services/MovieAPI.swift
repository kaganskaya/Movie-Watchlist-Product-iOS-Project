//
//  MovieAPI.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//

import Foundation
import Combine

protocol MovieAPIProtocol {
    func fetchPopularMovies() -> AnyPublisher<[Movie], Error>
    func fetchMovieDetails(id: Int) -> AnyPublisher<MovieDetail, Error>
}

struct MovieAPI: MovieAPIProtocol {
    let session: URLSession
    let apiKey: String
    let baseURL: URL
    let bgQueue: DispatchQueue
    let httpCodes: HTTPCodes

    init(session: URLSession = .shared,
        apiKey: String = TMDBConfiguration.apiKey,
        baseURL: URL = TMDBConfiguration.apiBaseURL,
        bgQueue: DispatchQueue = DispatchQueue(label: "MoviesList.API", qos: .userInitiated),
        httpCodes: HTTPCodes = .success) {
        self.session = session
        self.apiKey = apiKey
        self.baseURL = baseURL
        self.bgQueue = bgQueue
        self.httpCodes = httpCodes
    }

    func fetchPopularMovies() -> AnyPublisher<[Movie], Error> {
        guard !apiKey.isEmpty else {
            return Fail(error: APIError.missingAPIKey).eraseToAnyPublisher()
        }

        var components = URLComponents(url: baseURL.appending(path: "movie/popular"), resolvingAgainstBaseURL: false)!
        components.queryItems = [URLQueryItem(name: "api_key", value: apiKey)]

        return request(url: components.url!)
            .decode(type: MovieListResponse.self, decoder: JSONDecoder())
            .map(\.results)
            .eraseToAnyPublisher()
    }

    func fetchMovieDetails(id: Int) -> AnyPublisher<MovieDetail, Error> {
        guard !apiKey.isEmpty else {
            return Fail(error: APIError.missingAPIKey).eraseToAnyPublisher()
        }

        var components = URLComponents(url: baseURL.appending(path: "movie/\(id)"), resolvingAgainstBaseURL: false)!
        components.queryItems = [URLQueryItem(name: "api_key", value: apiKey)]

        return request(url: components.url!)
            .decode(type: MovieDetail.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }

    private func request(url: URL) -> AnyPublisher<Data, Error> {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        return session.dataTaskPublisher(for: request)
            .subscribe(on: bgQueue)
            .tryMap { output in
                guard let httpResponse = output.response as? HTTPURLResponse else {
                    throw APIError.invalidResponse
                }
                guard httpCodes.contains(httpResponse.statusCode) else {
                    throw APIError.statusCode(httpResponse.statusCode)
                }
                return output.data
            }
            .mapError { error in
                if error is DecodingError {
                    return APIError.decodingFailed
                }
                return error
            }
            .retry(2)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
