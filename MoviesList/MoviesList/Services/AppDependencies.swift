//
//  AppDependencies.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//
import Foundation

struct AppDependencies {
    let api: MovieAPIProtocol
    static let live = AppDependencies(api: MovieAPI())
}

