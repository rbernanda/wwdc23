import SwiftUI

struct PointerTriangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

struct WheelPointer: View {
    var pointerColor: Color = AppTheme.brass
    var scale: CGFloat = 1.0

    var body: some View {
        let triangleW = 24 * scale
        let triangleH = 22 * scale
        let ballSize = 10 * scale

        VStack(spacing: 0) {
            ZStack(alignment: .top) {
                PointerTriangle()
                    .fill(
                        LinearGradient(
                            colors: [AppTheme.brassHighlight, pointerColor, AppTheme.brassDeep],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        PointerTriangle()
                            .stroke(AppTheme.canvas, lineWidth: 1.5)
                    )
                    .frame(width: triangleW, height: triangleH)

                // Ivory ball marker resting beneath the brass needle
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.white, AppTheme.ivoryBall, Color(hex: 0xC8C0B2)],
                            center: .topLeading,
                            startRadius: 1,
                            endRadius: ballSize * 0.65
                        )
                    )
                    .overlay(Circle().stroke(AppTheme.canvas.opacity(0.7), lineWidth: 1))
                    .frame(width: ballSize, height: ballSize)
                    .offset(y: triangleH - (ballSize * 0.45))
            }
        }
        .shadow(color: Color.black.opacity(0.5), radius: 4, x: 0, y: 2)
        .accessibilityHidden(true)
    }
}
