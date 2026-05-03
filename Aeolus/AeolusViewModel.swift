import Foundation
import Observation

@MainActor
@Observable
class AeolusViewModel {
    var departureDate: Date = Calendar.current.date(bySettingHour: 9,  minute: 0, second: 0, of: Date()) ?? Date()
    var arrivalDate:   Date = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date()) ?? Date()
    var speed: Double = 20.0

    var scores:       [DirectionScore] = []
    var windDep:      WindData?
    var windArr:      WindData?
    var isLoading:    Bool = false
    var errorMessage: String?
    var usedFallback: Bool = false

    private let locationManager = LocationManager()
    private let windService = WindService()

    var minScore: Double { scores.first?.score  ?? 0 }
    var maxScore: Double { scores.last?.score   ?? 0 }

    var totalHours: Double {
        let cal = Calendar.current
        let depH = Double(cal.component(.hour, from: departureDate)) + Double(cal.component(.minute, from: departureDate)) / 60
        let arrH = Double(cal.component(.hour, from: arrivalDate))   + Double(cal.component(.minute, from: arrivalDate))   / 60
        return max(arrH - depH, 0.5)
    }

    func analyze() async {
        isLoading = true
        errorMessage = nil
        usedFallback = false
        scores = []

        // Location
        var lat = 35.6895
        var lon = 139.6917
        do {
            let loc = try await locationManager.requestLocation()
            lat = loc.coordinate.latitude
            lon = loc.coordinate.longitude
        } catch {
            usedFallback = true
        }

        // Wind fetch
        let cal = Calendar.current
        let depHour = cal.component(.hour, from: departureDate)
        let arrHour = cal.component(.hour, from: arrivalDate)

        do {
            async let dep = windService.fetch(lat: lat, lon: lon, hour: depHour)
            async let arr = windService.fetch(lat: lat, lon: lon, hour: arrHour)
            let (d, a) = try await (dep, arr)
            windDep = d
            windArr = a
            scores = ScoreCalculator.calculate(windDep: d, windArr: a, totalHours: totalHours)
        } catch {
            errorMessage = "風データの取得に失敗しました: \(error.localizedDescription)"
        }

        isLoading = false
    }
}
