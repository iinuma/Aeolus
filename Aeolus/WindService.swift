import Foundation

private struct OpenMeteoResponse: Codable {
    let hourly: Hourly
    struct Hourly: Codable {
        let time: [String]
        let windSpeed10m: [Double]
        let windDirection10m: [Double]
        enum CodingKeys: String, CodingKey {
            case time
            case windSpeed10m = "wind_speed_10m"
            case windDirection10m = "wind_direction_10m"
        }
    }
}

struct WindService {
    func fetch(lat: Double, lon: Double, hour: Int) async throws -> WindData {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        components.queryItems = [
            .init(name: "latitude",  value: "\(lat)"),
            .init(name: "longitude", value: "\(lon)"),
            .init(name: "hourly",    value: "wind_speed_10m,wind_direction_10m"),
            .init(name: "wind_speed_unit", value: "kmh"),
            .init(name: "timezone",  value: "auto"),
            .init(name: "forecast_days", value: "1"),
        ]
        let (data, _) = try await URLSession.shared.data(from: components.url!)
        let response = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)

        // hourly time format: "2024-01-01T09:00"
        var bestIdx = 0
        var bestDiff = Int.max
        for (i, t) in response.hourly.time.enumerated() {
            if let h = t.split(separator: "T").last.flatMap({ Int($0.prefix(2)) }) {
                let diff = abs(h - hour)
                if diff < bestDiff { bestDiff = diff; bestIdx = i }
            }
        }
        return WindData(
            speed:     response.hourly.windSpeed10m[bestIdx],
            direction: response.hourly.windDirection10m[bestIdx],
            hour:      hour
        )
    }
}
