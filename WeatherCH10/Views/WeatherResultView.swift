import SwiftUI

/// Pure display component: takes already-fetched data and lays it out.
/// No networking, no state — easy to reuse and to preview.
struct WeatherResultView: View {
    let location: Location
    let weather: CurrentWeather

    var body: some View {
        VStack(spacing: 16) {
            Text(location.displayName)
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)

            Text(weather.condition.symbol)
                .font(.system(size: 64))

            Text(weather.condition.description)
                .font(.headline)
                .foregroundStyle(.secondary)

            Text("\(weather.temperature2m.formatted(.number.precision(.fractionLength(0))))°C")
                .font(.system(size: 48, weight: .bold))

            HStack(spacing: 32) {
                metric(symbol: "humidity.fill", value: "\(weather.relativeHumidity2m)%", label: "Humidity")
                metric(symbol: "wind", value: "\(weather.windSpeed10m.formatted(.number.precision(.fractionLength(0)))) km/h", label: "Wind")
            }
            .padding(.top, 8)
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    private func metric(symbol: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: symbol)
                .font(.title3)
            Text(value)
                .font(.headline)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    WeatherResultView(
        location: Location(id: 1, name: "Austin", latitude: 30.27, longitude: -97.74, country: "United States", admin1: "Texas"),
        weather: CurrentWeather(temperature2m: 29.4, relativeHumidity2m: 55, windSpeed10m: 12.3, weatherCode: 1)
    )
}