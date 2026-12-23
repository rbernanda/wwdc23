import SwiftUI

struct WheelView: View {
    let colors: [Color]

    // Pocket 0 begins at 12 o'clock (-pi/2) and sweeps clockwise.
    private let sliceOffset: Double = -.pi / 2

    var body: some View {
        ZStack {
            ForEach(colors.indices, id: \.self) { index in
                let start = startAngle(for: index)
                let end = endAngle(for: index)
                WheelCell(startAngle: start, endAngle: end)
                    .fill(colors[index])
                WheelCell(startAngle: start, endAngle: end)
                    .stroke(AppTheme.canvas, lineWidth: 1.5)
            }

            Circle()
                .stroke(AppTheme.border, lineWidth: 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private func startAngle(for index: Int) -> Double {
        let count = Double(max(colors.count, 1))
        return sliceOffset + (2 * .pi * Double(index) / count)
    }

    private func endAngle(for index: Int) -> Double {
        let count = Double(max(colors.count, 1))
        return sliceOffset + (2 * .pi * Double(index + 1) / count)
    }
}
