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
            let dividerWidth: CGFloat = pockets.count > 25 ? 0.9 : 1.4
            let labelRadius = radius * (pockets.count > 25 ? 0.855 : 0.825)
            let rawFontSize = pockets.count > 25 ? diameter * 0.032 : diameter * 0.048
            let fontSize = max(8, min(rawFontSize, 15))
            let innerConeDiameter = diameter * 0.62

            ZStack {
                // Colored pocket wedges with warm brass fretwork dividers
                ForEach(pockets) { pocket in
                    let start = startAngle(for: pocket.index)
                    let end = endAngle(for: pocket.index)
                    WheelCell(startAngle: start, endAngle: end)
                        .fill(pocket.color.wheelFillColor)
                    WheelCell(startAngle: start, endAngle: end)
                        .stroke(AppTheme.brass.opacity(0.65), lineWidth: dividerWidth)
                }

                // Pocket number ring separator
                Circle()
                    .stroke(AppTheme.brass.opacity(0.75), lineWidth: 1.5)
                    .frame(width: diameter * 0.72, height: diameter * 0.72)

                // Recessed inner mahogany cone separating pocket track from center turret
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                AppTheme.mahoganyRim,
                                AppTheme.mahoganyDeep,
                                AppTheme.canvas
                            ],
                            center: .center,
                            startRadius: 2,
                            endRadius: innerConeDiameter * 0.52
                        )
                    )
                    .frame(width: innerConeDiameter, height: innerConeDiameter)
                    .overlay(
                        Circle()
                            .stroke(AppTheme.brass, lineWidth: 2)
                    )
                    .overlay(
                        Circle()
                            .stroke(AppTheme.brassDeep.opacity(0.6), lineWidth: 1)
                            .padding(8)
                    )

                // Rotated pocket numbers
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

                // Outer brass collar framing the rotor
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [AppTheme.brassHighlight, AppTheme.brass, AppTheme.brassDeep],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2.5
                    )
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

/// Static mahogany outer bowl and brass deflector track framing the rotating WheelView.
struct RouletteBowlFrame<Rotor: View>: View {
    let diameter: CGFloat
    @ViewBuilder let rotor: () -> Rotor

    var body: some View {
        let bowlThickness = max(diameter * 0.085, 16)
        let rotorDiameter = max(diameter - (bowlThickness * 2), 140)
        let deflectorRadius = (diameter / 2) - (bowlThickness * 0.48)

        ZStack {
            // Outer sculpted mahogany bowl with grounded elevation shadow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [AppTheme.mahoganyRim, AppTheme.mahoganyDeep],
                        center: .topLeading,
                        startRadius: diameter * 0.15,
                        endRadius: diameter * 0.65
                    )
                )
                .frame(width: diameter, height: diameter)
                .overlay(
                    Circle()
                        .stroke(AppTheme.brass.opacity(0.55), lineWidth: 1.5)
                )
                .shadow(color: Color.black.opacity(0.45), radius: 14, x: 0, y: 8)

            // Subtle inner ball track groove
            Circle()
                .stroke(AppTheme.canvas.opacity(0.65), lineWidth: 2)
                .frame(width: diameter - bowlThickness, height: diameter - bowlThickness)

            // 8 brass canoe deflectors around the outer ball track
            ForEach(0..<8, id: \.self) { index in
                let angle = Double(index) * (.pi / 4.0)
                let isHorizontal = index.isMultiple(of: 2)
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(AppTheme.brassHighlight.opacity(0.85))
                    .frame(width: isHorizontal ? 8 : 5, height: isHorizontal ? 4 : 8)
                    .rotationEffect(.radians(angle))
                    .offset(
                        x: cos(angle) * deflectorRadius,
                        y: sin(angle) * deflectorRadius
                    )
            }

            rotor()
                .frame(width: rotorDiameter, height: rotorDiameter)
        }
        .frame(width: diameter, height: diameter)
        .accessibilityHidden(true)
    }
}
