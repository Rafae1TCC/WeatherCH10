//
//  WeatherService.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/25/26.
//


import Foundation

struct WeatherService {

    private let baseURL = "https://api.open-meteo.com/v1/forecast"

    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        // Step 1: safe URL construction — never string-interpolate a raw URL.
        var components = URLComponents(string: baseURL)
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: "\(latitude)"),
            URLQueryItem(name: "longitude", value: "\(longitude)"),
            URLQueryItem(name: "current", value: "temperature_2m,wind_speed_10m,weather_code"),
            URLQueryItem(name: "temperature_unit", value: "celsius"),
            URLQueryItem(name: "wind_speed_unit", value: "kmh")
        ]

        guard let url = components?.url else {
            throw NetworkError.invalidURL
        }

        // Step 2: perform the request. Task cancellation (e.g. user switched
        // locations or pulled to refresh) propagates automatically and throws
        // CancellationError, which callers can distinguish from a real failure.
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(from: url)
        } catch let error as CancellationError {
            throw error
        } catch {
            throw NetworkError.requestFailed(error)
        }

        // Step 3: only decode on a 2xx response.
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            let code = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw NetworkError.invalidResponse(statusCode: code)
        }

        // Step 4: decode into our Codable model.
        do {
            let decoded = try JSONDecoder().decode(WeatherResponse.self, from: data)
            return decoded.current
        } catch {
            throw NetworkError.decodingFailed(error)
        }
    }
}
