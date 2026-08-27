import Foundation

/// Talks to the Open-Meteo Geocoding API to turn a place name into
/// a list of candidate locations (with lat/lon).
struct GeocodingService {

    private let baseURL = "https://geocoding-api.open-meteo.com/v1/search"

    func search(for query: String) async throws -> [Location] {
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

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(from: url)
        } catch {
            throw NetworkError.requestFailed(error)
        }

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            let code = (response as? HTTPURLResponse)?.statusCode ?? -1
            print("Geocoding request failed. URL: \(url.absoluteString), status: \(code)")
            throw NetworkError.invalidResponse(statusCode: code)
        }

        let decoded: GeocodingResponse
        do {
            decoded = try JSONDecoder().decode(GeocodingResponse.self, from: data)
        } catch {
            if let snippet = String(data: data.prefix(300), encoding: .utf8) {
                print("Geocoding decode failed. JSON snippet: \(snippet)")
            }
            throw NetworkError.decodingFailed(error)
        }

        guard let results = decoded.results, !results.isEmpty else {
            throw NetworkError.noResults(query: query)
        }

        return results
    }
}