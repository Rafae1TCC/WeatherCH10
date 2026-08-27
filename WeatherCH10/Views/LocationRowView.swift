//
//  LocationRowView.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/26/26.
//


//
//  LocationRowView.swift
//  WeatherCH10
//
//  Pure UI. Renders whatever state/comparison it's handed — no
//  networking, no persistence calls.
//

import SwiftUI

struct LocationRowView: View {
    let location: SavedLocation
    let state: WeatherLoadState
    let comparison: LocationsViewModel.Comparison?
    let onRetry: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(location.name)
                    .font(.headline)
                if let note = location.note, !note.isEmpty {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            statusView
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var statusView: some View {
        switch state {
        case .idle:
            Text("—")
                .foregroundStyle(.secondary)

        case .loading:
            ProgressView()

        case .failed(let message):
            VStack(alignment: .trailing, spacing: 4) {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.trailing)
                    .lineLimit(2)
                Button("Retry", action: onRetry)
                    .font(.caption)
                    .buttonStyle(.bordered)
            }

        case .loaded(let weather):
            weatherDetail(weather)
        }
    }

    @ViewBuilder
    private func weatherDetail(_ weather: CurrentWeather) -> some View {
        VStack(alignment: .trailing, spacing: 4) {
            HStack(spacing: 4) {
                Text(weather.condition.symbol)
                Text("\(weather.temperature2m, specifier: "%.1f")°")
                    .font(.title3.bold())
            }

            if let comparison {
                HStack(spacing: 4) {
                    Image(systemName: comparison.isUp ? "arrow.up" : "arrow.down")
                    Text("\(abs(comparison.delta), specifier: "%.1f")°")
                    if let percent = comparison.percent {
                        Text("(\(abs(percent), specifier: "%.0f")%)")
                    } else {
                        Text("(n/a)")
                    }
                }
                .font(.caption)
                .foregroundStyle(comparison.isUp ? .red : .blue)
            }

            Text("Baseline \(location.baselineTemp, specifier: "%.1f")° · Wind \(weather.windSpeed10m, specifier: "%.0f") km/h")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}