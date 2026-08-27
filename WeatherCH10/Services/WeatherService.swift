import Foundation

/// Talks to the Open-Meteo Forecast API to fetch current weather
/// conditions for a given coordinate.
struct WeatherService {

    private let baseURL = "https://api.open-meteo.com/v1/forecast"

    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        var components = URLComponents(string: baseURL)
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: "\(latitude)"),
            URLQueryItem(name: "longitude", value: "\(longitude)"),
            URLQueryItem(name: "current", value: "temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code"),
            URLQueryItem(name: "temperature_unit", value: "celsius"),
            URLQueryItem(name: "wind_speed_unit", value: "kmh")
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
            print("Weather request failed. URL: \(url.absoluteString), status: \(code)")
            throw NetworkError.invalidResponse(statusCode: code)
        }

        do {
            let decoded = try JSONDecoder().decode(WeatherResponse.self, from: data)
            return decoded.current
        } catch {
            if let snippet = String(data: data.prefix(300), encoding: .utf8) {
                print("Weather decode failed. JSON snippet: \(snippet)")
            }
            throw NetworkError.decodingFailed(error)
        }
    }
}