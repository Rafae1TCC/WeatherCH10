//
//  WeatherViewModel.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/25/26.
//


import Foundation

/// The single source of truth for the screen. The View only ever reads
/// `state` and calls `search(for:)` — it knows nothing about URLSession,
/// Codable, or which API is called first.
@MainActor
final class WeatherViewModel: ObservableObject {

    enum State {
        case idle
        case loading
        case loaded(location: Location, weather: CurrentWeather)
        case failed(String)
    }

    @Published private(set) var state: State = .idle
    @Published var searchText: String = ""

    private let geocodingService: GeocodingService
    private let weatherService: WeatherService

    init(geocodingService: GeocodingService = GeocodingService(),
         weatherService: WeatherService = WeatherService()) {
        self.geocodingService = geocodingService
        self.weatherService = weatherService
    }

    func search() {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            state = .failed("Type a city name to search.")
            return
        }

        state = .loading

        Task {
            do {
                // Step 1: resolve the place name to coordinates.
                let locations = try await geocodingService.search(for: query)
                guard let bestMatch = locations.first else {
                    state = .failed(NetworkError.noResults(query: query).localizedDescription)
                    return
                }

                // Step 2: use those coordinates to fetch current weather.
                let weather = try await weatherService.fetchCurrentWeather(
                    latitude: bestMatch.latitude,
                    longitude: bestMatch.longitude
                )

                state = .loaded(location: bestMatch, weather: weather)
            } catch {
                state = .failed(error.localizedDescription)
            }
        }
    }
}