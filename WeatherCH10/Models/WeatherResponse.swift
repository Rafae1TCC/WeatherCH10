import Foundation

/// Top-level response from the Open-Meteo Forecast API when requesting
/// the "current" block. `current` is a nested object in the real API,
/// so it needs its own Codable type below.
struct WeatherResponse: Codable {
    let current: CurrentWeather
}

/// The "current" conditions we asked the API for via the `current=` query
/// parameter. Field names match the API's variable names exactly, which
/// keeps Codable's default synthesis working with no CodingKeys needed.
struct CurrentWeather: Codable {
    let temperature2m: Double
    let relativeHumidity2m: Int
    let windSpeed10m: Double
    let weatherCode: Int

    enum CodingKeys: String, CodingKey {
        case temperature2m = "temperature_2m"
        case relativeHumidity2m = "relative_humidity_2m"
        case windSpeed10m = "wind_speed_10m"
        case weatherCode = "weather_code"
    }

    /// Human-readable condition + emoji, derived from the WMO weather code.
    /// Reference: https://open-meteo.com/en/docs (WMO Weather interpretation codes)
    var condition: (description: String, symbol: String) {
        switch weatherCode {
        case 0: return ("Clear sky", "☀️")
        case 1, 2, 3: return ("Partly cloudy", "⛅️")
        case 45, 48: return ("Fog", "🌫️")
        case 51, 53, 55: return ("Drizzle", "🌦️")
        case 56, 57: return ("Freezing drizzle", "🌧️")
        case 61, 63, 65: return ("Rain", "🌧️")
        case 66, 67: return ("Freezing rain", "🌧️")
        case 71, 73, 75: return ("Snow fall", "❄️")
        case 77: return ("Snow grains", "❄️")
        case 80, 81, 82: return ("Rain showers", "🌧️")
        case 85, 86: return ("Snow showers", "🌨️")
        case 95: return ("Thunderstorm", "⛈️")
        case 96, 99: return ("Thunderstorm with hail", "⛈️")
        default: return ("Unknown", "❓")
        }
    }
}