//
//  SavedLocation.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/26/26.
//

import Foundation
import SwiftData

@Model
final class SavedLocation: Identifiable {
    @Attribute(.unique) var id: UUID
    var name: String
    var latitude: Double
    var longitude: Double
    /// User-set reference temperature (°C) that current readings are compared against.
    var baselineTemp: Double
    var note: String?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        latitude: Double,
        longitude: Double,
        baselineTemp: Double,
        note: String? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.baselineTemp = baselineTemp
        self.note = note
        self.createdAt = createdAt
    }
}
