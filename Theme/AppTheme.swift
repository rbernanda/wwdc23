import SwiftUI

enum AppTheme {
    // Core casino-night palette verified against WCAG AA contrast ratios.
    static let canvas = Color(hex: 0x060D2C)
    static let surface = Color(hex: 0x121937)
    static let elevatedSurface = Color(hex: 0x1E2749)
    static let wheelBlack = Color(hex: 0x0B122E)

    static let textPrimary = Color.white
    static let textSecondary = Color(hex: 0xB8C0D9)
    static let border = Color(hex: 0x6E7899)

    static let crimson = Color(hex: 0xCF0031)
    static let lossText = Color(hex: 0xFF6B81)
    static let emerald = Color(hex: 0x22C39E)
    static let amber = Color(hex: 0xF9A307)

    enum CornerRadius {
        static let control: CGFloat = 8
        static let card: CGFloat = 12
        static let modal: CGFloat = 16
    }

    enum Layout {
        static let wideBreakpoint: CGFloat = 700
        static let readableMaxWidth: CGFloat = 680
        static let minimumTapTarget: CGFloat = 44
    }

    static func formatCurrency(_ amount: Double, signed: Bool = false) -> String {
        let normalized = abs(amount) < 0.005 ? 0.0 : amount
        let magnitude = String(format: "%.2f", abs(normalized))
        if normalized < 0 {
            return "-$\(magnitude)"
        }
        if signed && normalized > 0 {
            return "+$\(magnitude)"
        }
        return "$\(magnitude)"
    }

    static func formatWholeCurrency(_ amount: Int, signed: Bool = false) -> String {
        let formattedMagnitude = abs(amount).formatted()
        if amount < 0 {
            return "-$\(formattedMagnitude)"
        }
        if signed && amount > 0 {
            return "+$\(formattedMagnitude)"
        }
        return "$\(formattedMagnitude)"
    }

    static func formatPercent(_ value: Double, decimals: Int = 1, signed: Bool = false) -> String {
        let threshold = pow(10.0, -Double(decimals)) * 0.5
        let normalized = abs(value) < threshold ? 0.0 : value
        let magnitude = String(format: "%.\(decimals)f", abs(normalized))
        if normalized < 0 {
            return "-\(magnitude)%"
        }
        if signed && normalized > 0 {
            return "+\(magnitude)%"
        }
        return "\(magnitude)%"
    }
}

extension Color {
    init(hex: Int, alpha: Double = 1.0) {
        let red = Double((hex & 0xFF0000) >> 16) / 255.0
        let green = Double((hex & 0x00FF00) >> 8) / 255.0
        let blue = Double(hex & 0x0000FF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}
