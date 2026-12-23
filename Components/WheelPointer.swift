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
    var pointerColor: Color = AppTheme.amber

    var body: some View {
        PointerTriangle()
            .fill(pointerColor)
            .overlay(
                PointerTriangle()
                    .stroke(AppTheme.canvas, lineWidth: 2)
            )
            .frame(width: 32, height: 28)
            .shadow(color: Color.black.opacity(0.45), radius: 4, x: 0, y: 2)
            .accessibilityHidden(true)
    }
}
