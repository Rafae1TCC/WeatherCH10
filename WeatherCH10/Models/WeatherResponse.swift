//
//  WeatherResponse.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/25/26.
//


import Foundation

struct WeatherResponse: Codable {
    let current: CurrentWeather
}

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
