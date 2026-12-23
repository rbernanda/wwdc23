import SwiftUI

struct WheelView: View {
    let pockets: [RoulettePocket]

    // Pocket 0 begins at 12 o'clock (-pi/2) and sweeps clockwise.
    private let sliceOffset: Double = -.pi / 2

    init(pockets: [RoulettePocket]) {
        self.pockets = pockets
    }

    var body: some View {
        GeometryReader { geometry in
            let diameter = min(geometry.size.width, geometry.size.height)
            let radius = diameter / 2
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let dividerWidth: CGFloat = pockets.count > 25 ? 0.9 : 1.5
            let labelRadius = radius * (pockets.count > 25 ? 0.85 : 0.82)
            let rawFontSize = pockets.count > 25 ? diameter * 0.032 : diameter * 0.048
            let fontSize = max(8, min(rawFontSize, 16))

            ZStack {
                ForEach(pockets) { pocket in
                    let start = startAngle(for: pocket.index)
                    let end = endAngle(for: pocket.index)
                    WheelCell(startAngle: start, endAngle: end)
                        .fill(pocket.color.wheelFillColor)
                    WheelCell(startAngle: start, endAngle: end)
                        .stroke(AppTheme.canvas, lineWidth: dividerWidth)
                }

                // Inner ring separates the numbered rim track from the center hub spokes.
                Circle()
                    .stroke(AppTheme.canvas.opacity(0.65), lineWidth: 1.5)
                    .frame(width: diameter * 0.68, height: diameter * 0.68)

                ForEach(pockets) { pocket in
                    let midAngle = midAngle(for: pocket.index)
                    let xPos = center.x + cos(midAngle) * labelRadius
                    let yPos = center.y + sin(midAngle) * labelRadius

                    Text(pocket.label)
                        .font(.system(size: fontSize, weight: .bold, design: .default).monospacedDigit())
                        .foregroundColor(pocket.color.wheelTextColor)
                        .rotationEffect(Angle(radians: midAngle + .pi / 2))
                        .position(x: xPos, y: yPos)
                }

                Circle()
                    .stroke(AppTheme.border, lineWidth: 2)
                    .frame(width: diameter, height: diameter)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private func startAngle(for index: Int) -> Double {
        let count = Double(max(pockets.count, 1))
        return sliceOffset + (2 * .pi * Double(index) / count)
    }

    private func endAngle(for index: Int) -> Double {
        let count = Double(max(pockets.count, 1))
        return sliceOffset + (2 * .pi * Double(index + 1) / count)
    }

    private func midAngle(for index: Int) -> Double {
        let count = Double(max(pockets.count, 1))
        return sliceOffset + (2 * .pi * (Double(index) + 0.5) / count)
    }
}
