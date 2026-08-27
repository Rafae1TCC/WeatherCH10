//
//  GeocodingResponse.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/25/26.
//


import Foundation

/// Top-level response from the Open-Meteo Geocoding API.
/// `results` is optional because the API omits the key entirely when there
/// are zero matches, rather than returning an empty array.
struct GeocodingResponse: Codable {
    let results: [Location]?
}

/// One matching place from the Geocoding API.
/// Only the fields the UI actually needs are kept; everything else in the
/// JSON (elevation, timezone, population, etc.) is simply ignored by Codable.
struct Location: Codable, Identifiable {
    let id: Int
    let name: String
    let latitude: Double
    let longitude: Double
    let country: String?
    let admin1: String? // state / region, e.g. "California"

    /// A friendly label like "Austin, Texas, United States"
    var displayName: String {
        [name, admin1, country]
            .compactMap { $0 }
            .joined(separator: ", ")
    }
}