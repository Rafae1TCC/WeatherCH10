//
//  ContentView.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/25/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = WeatherViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                searchBar

                Spacer(minLength: 0)

                switch viewModel.state {
                case .idle:
                    ContentUnavailableCompat(
                        title: "Search for a city",
                        message: "Try \"Austin\", \"Tokyo\", or \"Paris\"."
                    )

                case .loading:
                    ProgressView("Loading weather…")

                case .loaded(let location, let weather):
                    WeatherResultView(location: location, weather: weather)

                case .failed(let message):
                    ContentUnavailableCompat(
                        title: "Something went wrong",
                        message: message,
                        systemImage: "exclamationmark.triangle"
                    )
                }

                Spacer(minLength: 0)
            }
            .padding()
            .navigationTitle("Weather")
        }
    }

    private var searchBar: some View {
        HStack {
            TextField("Search city", text: $viewModel.searchText)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .onSubmit { viewModel.search() }

            Button("Search") {
                viewModel.search()
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

/// Small helper so this targets older iOS versions too, without relying
/// on the iOS 17-only `ContentUnavailableView`.
private struct ContentUnavailableCompat: View {
    let title: String
    let message: String
    var systemImage: String = "magnifyingglass"

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
