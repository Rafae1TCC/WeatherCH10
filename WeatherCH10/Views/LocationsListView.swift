//
//  LocationsListView.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/26/26.
//


//
//  LocationsListView.swift
//  WeatherCH10
//
//  Root screen. Reads saved locations via @Query (SwiftData's declarative
//  fetch — the SwiftUI-native way to observe persisted data), and delegates
//  all networking + comparison math to LocationsViewModel. This view never
//  calls URLSession or builds a request itself.
//

import SwiftUI
import SwiftData

struct LocationsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SavedLocation.createdAt) private var locations: [SavedLocation]
    @StateObject private var viewModel = LocationsViewModel()

    @State private var showingAddSheet = false
    @State private var editingLocation: SavedLocation?

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Weather")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            showingAddSheet = true
                        } label: {
                            Image(systemName: "plus")
                        }
                        .disabled(!viewModel.canAddMore(count: locations.count))
                        .accessibilityLabel(
                            viewModel.canAddMore(count: locations.count)
                                ? "Add location"
                                : "Maximum of 4 locations reached"
                        )
                    }
                }
                .sheet(isPresented: $showingAddSheet) {
                    AddEditLocationView(mode: .add) { name, lat, lon, baseline, note in
                        viewModel.addLocation(
                            name: name,
                            latitude: lat,
                            longitude: lon,
                            baselineTemp: baseline,
                            note: note,
                            context: modelContext
                        )
                    }
                }
                .sheet(item: $editingLocation) { location in
                    AddEditLocationView(mode: .edit(location)) { _, _, _, baseline, note in
                        viewModel.updateLocation(location, baselineTemp: baseline, note: note)
                    }
                }
                .task {
                    // Kick off an initial fetch for everything already saved.
                    viewModel.fetchAll(locations: locations)
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        if locations.isEmpty {
            // Empty state #1: no saved locations at all.
            EmptyStateView(
                title: "No saved locations",
                message: "Add up to 4 locations to track their weather.",
                systemImage: "cloud.sun"
            )
        } else {
            List {
                ForEach(locations) { location in
                    LocationRowView(
                        location: location,
                        state: viewModel.weatherState(for: location),
                        comparison: viewModel.comparison(for: location),
                        onRetry: { viewModel.fetchWeather(for: location) }
                    )
                    .contentShape(Rectangle())
                    .onTapGesture { editingLocation = location }
                }
                .onDelete(perform: deleteLocations)
            }
            .refreshable {
                // Pull-to-refresh cancels and restarts every in-flight fetch.
                viewModel.fetchAll(locations: locations)
            }
        }
    }

    private func deleteLocations(at offsets: IndexSet) {
        for index in offsets {
            viewModel.deleteLocation(locations[index], context: modelContext)
        }
    }
}

#Preview {
    LocationsListView()
        .modelContainer(for: SavedLocation.self, inMemory: true)
}