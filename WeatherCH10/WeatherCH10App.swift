//
//  WeatherCH10App.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/25/26.
//


import SwiftUI
import SwiftData

@main
struct WeatherCH10App: App {
    var body: some Scene {
        WindowGroup {
            LocationsListView()
        }
        .modelContainer(for: SavedLocation.self)
    }
}
