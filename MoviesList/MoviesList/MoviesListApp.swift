//
//  MoviesListApp.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//

import SwiftUI

@main
struct MoviesListApp: App {
    @StateObject private var watchlistStore = WatchlistStore()
    private let dependencies = AppDependencies.live

    private var isRunningUnitTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    var body: some Scene {
        WindowGroup {
            if isRunningUnitTests {
                Color.clear
            } else {
                AppRootView(dependencies: dependencies)
                    .environmentObject(watchlistStore)
            }
        }
    }
}
