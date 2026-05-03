import Foundation

struct WindData {
    let speed: Double      // km/h
    let direction: Double  // degrees (meteorological: where wind comes FROM)
    let hour: Int

    var directionName: String {
        let names = ["北","北北東","北東","東北東","東","東南東","南東","南南東",
                     "南","南南西","南西","西南西","西","西北西","北西","北北西"]
        let idx = Int(((direction + 11.25) / 22.5).truncatingRemainder(dividingBy: 16))
        return "\(names[idx])(\(Int(direction))°)"
    }
}

struct DirectionScore: Identifiable {
    let id = UUID()
    let name: String       // 北、北東 …
    let label: String      // N、NE …
    let degrees: Double    // 0..315
    let score: Double
    let outboundLabel: String
    let returnLabel: String
}

// 8方向の定義
let compassDirections: [(name: String, label: String, degrees: Double)] = [
    ("北",   "N",  0),
    ("北東", "NE", 45),
    ("東",   "E",  90),
    ("南東", "SE", 135),
    ("南",   "S",  180),
    ("南西", "SW", 225),
    ("西",   "W",  270),
    ("北西", "NW", 315),
]
