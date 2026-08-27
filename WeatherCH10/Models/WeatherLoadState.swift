//
//  WeatherLoadState.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/26/26.
//


import Foundation

enum WeatherLoadState: Equatable {
    case idle
    case loading
    case loaded(CurrentWeather)
    case failed(String)
}

extension CurrentWeather: Equatable {
    static func == (lhs: CurrentWeather, rhs: CurrentWeather) -> Bool {
        lhs.temperature2m == rhs.temperature2m &&
        lhs.windSpeed10m == rhs.windSpeed10m &&
        lhs.weatherCode == rhs.weatherCode
    }
}
