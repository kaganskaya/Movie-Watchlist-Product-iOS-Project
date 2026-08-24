//
//  CachedAsyncImage.swift
//  MoviesList
//
//  Created by Lisaveta Kaganskaya on 05.08.26.
//
import SwiftUI

struct CachedAsyncImage: View {
    private let url: URL?
    private let content: (Phase) -> AnyView

    @State private var phase: Phase = .empty

    init(url: URL?, @ViewBuilder content: @escaping (Phase) -> some View) {
        self.url = url
        self.content = { phase in AnyView(content(phase)) }
    }

    var body: some View {
        content(phase)
            .task(id: url) {
                await load()
            }
    }

    private func load() async {
        guard let url else {
            phase = .empty
            return
        }

        if let cached = ImageCache.shared.image(for: url) {
            phase = .success(Image(uiImage: cached))
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                phase = .failure(URLError(.badServerResponse))
                return
            }
            guard let image = UIImage(data: data) else {
                phase = .failure(URLError(.cannotDecodeContentData))
                return
            }
            ImageCache.shared.insert(image, for: url)
            phase = .success(Image(uiImage: image))
        } catch {
            phase = .failure(error)
        }
    }
    enum Phase {
        case empty
        case success(Image)
        case failure(Error)
    }
}
