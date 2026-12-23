import SwiftUI

struct WheelBolt: View {
    var scale: CGFloat = 1.0

    var body: some View {
        let spokeLength = 54 * scale
        let spokeThickness = max(4 * scale, 3)

        ZStack {
            // 4-arm brass turret cross-spokes
            ForEach(0..<2, id: \.self) { index in
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [AppTheme.brassDeep, AppTheme.brassHighlight, AppTheme.brassDeep],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: spokeLength, height: spokeThickness)
                    .rotationEffect(.degrees(Double(index) * 90))
            }

            // 4 brass knob finials at spoke tips
            ForEach(0..<4, id: \.self) { index in
                let angle = Double(index) * (.pi / 2.0)
                Circle()
                    .fill(AppTheme.brassHighlight)
                    .overlay(Circle().stroke(AppTheme.brassDeep, lineWidth: 1))
                    .frame(width: 9 * scale, height: 9 * scale)
                    .offset(
                        x: cos(angle) * (spokeLength * 0.48),
                        y: sin(angle) * (spokeLength * 0.48)
                    )
            }

            // Central turned-brass finial cap
            Circle()
                .fill(AppTheme.canvas)
                .frame(width: 28 * scale, height: 28 * scale)
            Circle()
                .fill(
                    RadialGradient(
                        colors: [AppTheme.brassHighlight, AppTheme.brass, AppTheme.brassDeep],
                        center: .topLeading,
                        startRadius: 2,
                        endRadius: 16 * scale
                    )
                )
                .frame(width: 22 * scale, height: 22 * scale)
            Circle()
                .fill(AppTheme.mahoganyDeep)
                .frame(width: 7 * scale, height: 7 * scale)
        }
        .shadow(color: Color.black.opacity(0.45), radius: 4, x: 0, y: 2)
        .accessibilityHidden(true)
    }
}
