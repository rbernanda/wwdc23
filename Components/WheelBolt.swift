import SwiftUI

struct WheelBolt: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(AppTheme.canvas)
                .frame(width: 34, height: 34)
            Circle()
                .fill(AppTheme.amber)
                .frame(width: 24, height: 24)
            Circle()
                .fill(AppTheme.canvas)
                .frame(width: 8, height: 8)
        }
        .accessibilityHidden(true)
    }
}
