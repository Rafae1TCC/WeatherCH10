//
//  NetworkError.swift
//  WeatherCH10
//
//  Created by Rafael Cabrera on 8/25/26.
//


import Foundation

/// All the ways a request to Open-Meteo can fail, in terms the UI can show.
enum NetworkError: LocalizedError {
    case invalidURL
    case requestFailed(Error)
    case invalidResponse(statusCode: Int)
    case decodingFailed(Error)
    case noResults(query: String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Couldn't build a valid URL for that request."
        case .requestFailed(let error):
            return "Network request failed: \(error.localizedDescription)"
        case .invalidResponse(let statusCode):
            return "The server returned an unexpected response (status code \(statusCode))."
        case .decodingFailed:
            return "Couldn't understand the data returned by the server."
        case .noResults(let query):
            return "No locations found for \"\(query)\". Try a different spelling."
        }
    }
}