import Foundation

struct ScoreCalculator {
    static func calculate(windDep: WindData, windArr: WindData, totalHours: Double) -> [DirectionScore] {
        let half = totalHours / 2.0
        return compassDirections.map { dir in
            let outHead = headwind(travel: dir.degrees,       windFrom: windDep.direction, speed: windDep.speed)
            let retHead = headwind(travel: dir.degrees + 180, windFrom: windArr.direction, speed: windArr.speed)

            var score = outHead * half + retHead * half
            // Prefer headwind-out / tailwind-back (harder first principle)
            if outHead > 0 && retHead < 0 { score -= 1.5 }

            return DirectionScore(
                name:          dir.name,
                label:         dir.label,
                degrees:       dir.degrees,
                score:         score,
                outboundLabel: windLabel(outHead),
                returnLabel:   windLabel(retHead)
            )
        }.sorted { $0.score < $1.score }
    }

    // Positive = headwind, Negative = tailwind
    private static func headwind(travel: Double, windFrom: Double, speed: Double) -> Double {
        let rad = (travel - windFrom) * .pi / 180
        return speed * cos(rad)
    }

    private static func windLabel(_ v: Double) -> String {
        if v > 1  { return "向かい風 \(String(format: "%.1f", abs(v))) km/h相当" }
        if v < -1 { return "追い風 \(String(format: "%.1f", abs(v))) km/h相当" }
        return "ほぼ横風"
    }
}
