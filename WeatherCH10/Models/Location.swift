//
//  Location.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/25/26.
//


import Foundation

struct GeocodingResponse: Codable {
    let results: [Location]?
}

struct Location: Codable, Identifiable {
    let id: Int
    let name: String
    let latitude: Double
    let longitude: Double
    let country: String?
    let admin1: String? // state / region, e.g. "California"

    var displayName: String {
        [name, admin1, country]
            .compactMap { $0 }
            .joined(separator: ", ")
    }
}
