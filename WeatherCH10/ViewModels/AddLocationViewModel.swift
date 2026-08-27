//
//  AddLocationViewModel.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/26/26.
//


import Foundation
import Combine

@MainActor
final class AddLocationViewModel: ObservableObject {

    enum SearchState: Equatable {
        case idle
        case searching
        case results([Location])
        case failed(String)

        static func == (lhs: SearchState, rhs: SearchState) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle), (.searching, .searching):
                return true
            case (.results(let a), .results(let b)):
                return a.map(\.id) == b.map(\.id)
            case (.failed(let a), .failed(let b)):
                return a == b
            default:
                return false
            }
        }
    }

    @Published var query: String = ""
    @Published private(set) var searchState: SearchState = .idle

    private let geocodingService: GeocodingService
    private var searchTask: Task<Void, Never>?

    init(geocodingService: GeocodingService = GeocodingService()) {
        self.geocodingService = geocodingService
    }

    func search() {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            searchState = .failed("Type a city name to search.")
            return
        }

        // Cancel any previous search before starting a new one.
        searchTask?.cancel()
        searchState = .searching

        searchTask = Task { [weak self] in
            guard let self else { return }
            do {
                let results = try await self.geocodingService.search(for: trimmed)
                guard !Task.isCancelled else { return }
                self.searchState = .results(results)
            } catch is CancellationError {
                // superseded by a newer search — ignore
            } catch {
                guard !Task.isCancelled else { return }
                self.searchState = .failed(error.localizedDescription)
            }
        }
    }

    func cancelSearch() {
        searchTask?.cancel()
    }
}
