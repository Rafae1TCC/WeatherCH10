//
//  AddEditLocationView.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/27/26.
//


import SwiftUI

struct AddEditLocationView: View {
    enum Mode {
        case add
        case edit(SavedLocation)
    }

    let mode: Mode
    let onSave: (
        _ name: String,
        _ latitude: Double,
        _ longitude: Double,
        _ baselineTemp: Double,
        _ note: String?
    ) -> Void

    @Environment(\.dismiss) private var dismiss
    @StateObject private var searchViewModel = AddLocationViewModel()

    @State private var baselineText: String = ""
    @State private var note: String = ""
    @State private var selectedLocation: Location?

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    var body: some View {
        NavigationStack {
            Form {
                if isEditing {
                    if case .edit(let location) = mode {
                        Section("Location") {
                            Text(location.name)
                                .foregroundStyle(.secondary)
                        }
                    }
                } else {
                    Section("Search city") {
                        HStack {
                            TextField("City name", text: $searchViewModel.query)
                                .autocorrectionDisabled()
                                .onSubmit { searchViewModel.search() }
                            Button("Search") { searchViewModel.search() }
                        }
                        searchResultsView
                    }
                }

                Section("Baseline temperature (°C)") {
                    TextField("e.g. 20", text: $baselineText)
                        .keyboardType(.decimalPad)
                }

                Section("Note (optional)") {
                    TextField("e.g. Mom's house", text: $note)
                }
            }
            .navigationTitle(isEditing ? "Edit Location" : "Add Location")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        searchViewModel.cancelSearch()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(!canSave)
                }
            }
            .onAppear(perform: preload)
        }
    }

    @ViewBuilder
    private var searchResultsView: some View {
        switch searchViewModel.searchState {
        case .idle:
            EmptyView()
        case .searching:
            ProgressView()
        case .failed(let message):
            Text(message)
                .font(.caption)
                .foregroundStyle(.red)
        case .results(let results):
            ForEach(results) { result in
                Button {
                    selectedLocation = result
                } label: {
                    HStack {
                        Text(result.displayName)
                            .foregroundStyle(.primary)
                        Spacer()
                        if selectedLocation?.id == result.id {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.blue)
                        }
                    }
                }
            }
        }
    }

    private var canSave: Bool {
        // Baseline text must parse to a number; adding also requires a picked result.
        guard Double(baselineText) != nil else { return false }
        return isEditing || selectedLocation != nil
    }

    private func preload() {
        if case .edit(let location) = mode {
            baselineText = String(location.baselineTemp)
            note = location.note ?? ""
        }
    }

    private func save() {
        // Safe unwrap — the Save button is disabled unless this parses.
        guard let baseline = Double(baselineText) else { return }

        switch mode {
        case .add:
            guard let selectedLocation else { return }
            onSave(
                selectedLocation.name,
                selectedLocation.latitude,
                selectedLocation.longitude,
                baseline,
                note.isEmpty ? nil : note
            )
        case .edit(let location):
            onSave(location.name, location.latitude, location.longitude, baseline, note.isEmpty ? nil : note)
        }
        dismiss()
    }
}
