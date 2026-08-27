//
//  LocationsViewModel.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/26/26.
//


import Foundation
import SwiftData
import Combine

@MainActor
final class LocationsViewModel: ObservableObject {

    /// Business rule: at most 4 tracked locations.
    static let maxLocations = 4

    @Published private(set) var weatherStates: [UUID: WeatherLoadState] = [:]

    private let weatherService: WeatherService
    /// One in-flight Task per location id, so a new fetch can cancel a stale one.
    private var inFlightTasks: [UUID: Task<Void, Never>] = [:]

    init(weatherService: WeatherService = WeatherService()) {
        self.weatherService = weatherService
    }

    func weatherState(for location: SavedLocation) -> WeatherLoadState {
        weatherStates[location.id] ?? .idle
    }

    // MARK: - Fetching

    /// Fetches current weather for one location. Cancels any request already
    /// in flight for that same location first, so rapid refresh/switch never
    /// races an old response against a new one.
    func fetchWeather(for location: SavedLocation) {
        inFlightTasks[location.id]?.cancel()
        weatherStates[location.id] = .loading

        let id = location.id
        let latitude = location.latitude
        let longitude = location.longitude

        let task = Task { [weak self] in
            guard let self else { return }
            do {
                let weather = try await self.weatherService.fetchCurrentWeather(
                    latitude: latitude,
                    longitude: longitude
                )
                guard !Task.isCancelled else { return }
                self.weatherStates[id] = .loaded(weather)
            } catch is CancellationError {
                // A newer fetch superseded this one — leave state as-is (it was
                // already set to .loading by the superseding call).
            } catch {
                guard !Task.isCancelled else { return }
                self.weatherStates[id] = .failed(error.localizedDescription)
            }
            self.inFlightTasks[id] = nil
        }
        inFlightTasks[location.id] = task
    }

    /// Fetches all saved locations. Each gets its own Task, giving cheap
    /// parallelism appropriate for 3–4 requests.
    func fetchAll(locations: [SavedLocation]) {
        for location in locations {
            fetchWeather(for: location)
        }
    }

    func cancelFetch(for location: SavedLocation) {
        inFlightTasks[location.id]?.cancel()
        inFlightTasks[location.id] = nil
    }

    func cancelAll() {
        inFlightTasks.values.forEach { $0.cancel() }
        inFlightTasks.removeAll()
    }

    // MARK: - Baseline comparison

    struct Comparison {
        let delta: Double
        /// nil when baseline is 0 — percent change is undefined in that case.
        let percent: Double?
        let isUp: Bool
    }

    func comparison(current: Double, baseline: Double) -> Comparison {
        let delta = current - baseline
        let percent: Double? = baseline == 0 ? nil : (delta / baseline) * 100
        return Comparison(delta: delta, percent: percent, isUp: delta >= 0)
    }

    /// Convenience for a location that already has loaded weather; nil otherwise.
    func comparison(for location: SavedLocation) -> Comparison? {
        guard case .loaded(let weather) = weatherState(for: location) else { return nil }
        return comparison(current: weather.temperature2m, baseline: location.baselineTemp)
    }

    // MARK: - CRUD (thin wrappers around ModelContext so Views never call it directly)

    func canAddMore(count: Int) -> Bool {
        count < Self.maxLocations
    }

    func addLocation(
        name: String,
        latitude: Double,
        longitude: Double,
        baselineTemp: Double,
        note: String?,
        context: ModelContext
    ) {
        let location = SavedLocation(
            name: name,
            latitude: latitude,
            longitude: longitude,
            baselineTemp: baselineTemp,
            note: note
        )
        context.insert(location)
        fetchWeather(for: location)
    }

    func updateLocation(_ location: SavedLocation, baselineTemp: Double, note: String?) {
        location.baselineTemp = baselineTemp
        location.note = note
    }

    func deleteLocation(_ location: SavedLocation, context: ModelContext) {
        cancelFetch(for: location)
        weatherStates[location.id] = nil
        context.delete(location)
    }
}
