//
//  GeocodingService.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/25/26.
//


import Foundation

struct GeocodingService {

    private let baseURL = "https://geocoding-api.open-meteo.com/v1/search"

    func search(for query: String) async throws -> [Location] {
        // Step 1: build the URL safely (percent-encoding handled by URLComponents).
        var components = URLComponents(string: baseURL)
        components?.queryItems = [
            URLQueryItem(name: "name", value: query),
            URLQueryItem(name: "count", value: "5"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "format", value: "json")
        ]

        guard let url = components?.url else {
            throw NetworkError.invalidURL
        }

        // Step 2: fetch. URLSession's async API cancels cooperatively with the
        // enclosing Task, so no extra cancellation plumbing is needed here.
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(from: url)
        } catch let error as CancellationError {
            throw error
        } catch {
            throw NetworkError.requestFailed(error)
        }

        // Step 3: validate the HTTP status before attempting to decode.
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            let code = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw NetworkError.invalidResponse(statusCode: code)
        }

        // Step 4: decode.
        let decoded: GeocodingResponse
        do {
            decoded = try JSONDecoder().decode(GeocodingResponse.self, from: data)
        } catch {
            throw NetworkError.decodingFailed(error)
        }

        guard let results = decoded.results, !results.isEmpty else {
            throw NetworkError.noResults(query: query)
        }

        return results
    }
}
