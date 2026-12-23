import SwiftUI

struct WheelCell: Shape {
    let startAngle: Double
    let endAngle: Double

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let radius = min(rect.width, rect.height) / 2
        let center = CGPoint(x: rect.midX, y: rect.midY)

        path.move(to: center)
        path.addLine(
            to: CGPoint(
                x: center.x + cos(CGFloat(startAngle)) * radius,
                y: center.y + sin(CGFloat(startAngle)) * radius
            )
        )
        path.addArc(
            center: center,
            radius: radius,
            startAngle: Angle(radians: startAngle),
            endAngle: Angle(radians: endAngle),
            clockwise: false
        )
        path.closeSubpath()
        return path
    }
}
