import SwiftUI

struct CompassView: View {
    let scores: [DirectionScore]
    let minScore: Double
    let maxScore: Double

    var body: some View {
        Canvas { ctx, size in
            let cx = size.width / 2
            let cy = size.height / 2
            let r  = min(cx, cy) - 8
            let innerR = r * 0.28

            for score in scores {
                let start = Angle.degrees(score.degrees - 22.5 - 90)
                let end   = Angle.degrees(score.degrees + 22.5 - 90)

                var sector = Path()
                sector.move(to: CGPoint(x: cx, y: cy))
                sector.addArc(center: CGPoint(x: cx, y: cy),
                              radius: r, startAngle: start, endAngle: end, clockwise: false)
                sector.closeSubpath()

                ctx.fill(sector, with: .color(color(for: score.score)))
                ctx.stroke(sector, with: .color(.white), lineWidth: 2)

                // Direction label
                let labelR = r * 0.68
                let angle  = Angle.degrees(score.degrees - 90)
                let lx = cx + labelR * cos(angle.radians)
                let ly = cy + labelR * sin(angle.radians)
                ctx.draw(
                    Text(score.label).font(.system(size: 13, weight: .bold)).foregroundColor(.white),
                    at: CGPoint(x: lx, y: ly)
                )
            }

            // Center circle
            var center = Path()
            center.addEllipse(in: CGRect(x: cx - innerR, y: cy - innerR,
                                         width: innerR * 2, height: innerR * 2))
            ctx.fill(center, with: .color(Color(.systemBackground)))
        }
        .overlay(Text("🚴‍♂️").font(.title3))
        .aspectRatio(1, contentMode: .fit)
    }

    private func color(for score: Double) -> Color {
        let range = maxScore - minScore
        let t = range > 0 ? (score - minScore) / range : 0
        return Color(
            red:   0.2 + t * 0.8,
            green: 0.82 - t * 0.55,
            blue:  0.3 - t * 0.3
        )
    }
}
