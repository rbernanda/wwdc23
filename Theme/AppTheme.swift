import SwiftUI

enum AppTheme {
    // Editorial Casino Desk palette verified against WCAG AA contrast ratios.
    static let canvas = Color(hex: 0x0A0F14)
    static let surface = Color(hex: 0x121A22)
    static let elevatedSurface = Color(hex: 0x1A2530)
    static let feltSurface = Color(hex: 0x0F211E)
    static let wheelBlack = Color(hex: 0x14191F)

    static let textPrimary = Color(hex: 0xF4EFE6)
    static let textSecondary = Color(hex: 0xB6C0CB)
    static let hairline = Color(hex: 0x2B3947)
    static let border = Color(hex: 0x7B8A99)

    // Core semantic signals + one deliberate brushed-brass accent.
    static let crimson = Color(hex: 0xB82032)
    static let lossText = Color(hex: 0xFF7D8C)
    static let emerald = Color(hex: 0x2EC49A)
    static let amber = Color(hex: 0xE4B65B)
    static let brass = amber
    static let brassDeep = Color(hex: 0x9C7228)
    static let brassHighlight = Color(hex: 0xF5D996)

    // Roulette wheel wood and ivory material tones.
    static let mahoganyRim = Color(hex: 0x3D1E16)
    static let mahoganyDeep = Color(hex: 0x210F0A)
    static let ivoryBall = Color(hex: 0xF8F4EC)

    enum CornerRadius {
        static let control: CGFloat = 8
        static let card: CGFloat = 14
        static let modal: CGFloat = 18
    }

    enum Layout {
        static let mediumBreakpoint: CGFloat = 600
        static let wideBreakpoint: CGFloat = 860
        static let readableMaxWidth: CGFloat = 720
        static let maxWorkbenchWidth: CGFloat = 1140
        static let minimumTapTarget: CGFloat = 44
    }

    enum Typography {
        static func display(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
            .system(size: size, weight: weight, design: .serif)
        }

        static func editorialTitle(_ style: Font.TextStyle = .largeTitle) -> Font {
            .system(style, design: .serif).weight(.bold)
        }

        static func editorialHeadline(_ style: Font.TextStyle = .title2) -> Font {
            .system(style, design: .serif).weight(.bold)
        }
    }

    private static let wholeNumberFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        formatter.usesGroupingSeparator = true
        return formatter
    }()

    private static let currencyMagnitudeFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.usesGroupingSeparator = true
        return formatter
    }()

    static func formatWholeNumber(_ value: Int) -> String {
        wholeNumberFormatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    static func formatCurrency(_ amount: Double, signed: Bool = false) -> String {
        let normalized = abs(amount) < 0.005 ? 0.0 : amount
        let magnitude = currencyMagnitudeFormatter.string(from: NSNumber(value: abs(normalized)))
            ?? String(format: "%.2f", abs(normalized))
        if normalized < 0 {
            return "-$\(magnitude)"
        }
        if signed && normalized > 0 {
            return "+$\(magnitude)"
        }
        return "$\(magnitude)"
    }

    static func formatWholeCurrency(_ amount: Int, signed: Bool = false) -> String {
        let formattedMagnitude = formatWholeNumber(abs(amount))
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
