import SwiftUI

enum RouletteColor: String, CaseIterable, Identifiable, Equatable {
    case red
    case black
    case green

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .red:
            return "Red"
        case .black:
            return "Black"
        case .green:
            return "Green"
        }
    }

    var grossPayoutMultiplier: Int {
        switch self {
        case .red, .black:
            return 2
        case .green:
            return 18
        }
    }

    var netProfitMultiplier: Double {
        Double(grossPayoutMultiplier - 1)
    }

    var payoutLabel: String {
        "\(grossPayoutMultiplier)x"
    }

    var probability: Double {
        switch self {
        case .red, .black:
            return 9.0 / Double(RouletteWheel.pocketCount)
        case .green:
            return 1.0 / Double(RouletteWheel.pocketCount)
        }
    }

    var wheelFillColor: Color {
        switch self {
        case .red:
            return AppTheme.crimson
        case .black:
            return AppTheme.wheelBlack
        case .green:
            return AppTheme.emerald
        }
    }

    var buttonFillColor: Color {
        switch self {
        case .red:
            return AppTheme.crimson
        case .black:
            return AppTheme.elevatedSurface
        case .green:
            return AppTheme.emerald
        }
    }

    var buttonForegroundColor: Color {
        switch self {
        case .red, .black:
            return AppTheme.textPrimary
        case .green:
            return AppTheme.canvas
        }
    }

    var badgeTextColor: Color {
        switch self {
        case .red:
            return AppTheme.lossText
        case .black:
            return AppTheme.textSecondary
        case .green:
            return AppTheme.emerald
        }
    }
}

struct RouletteBets: Equatable {
    var red: Int = 0
    var black: Int = 0
    var green: Int = 0

    var total: Int {
        red + black + green
    }

    func amount(for color: RouletteColor) -> Int {
        switch color {
        case .red:
            return red
        case .black:
            return black
        case .green:
            return green
        }
    }

    mutating func add(_ amount: Int, to color: RouletteColor) {
        guard amount > 0 else { return }
        switch color {
        case .red:
            red += amount
        case .black:
            black += amount
        case .green:
            green += amount
        }
    }

    func grossPayout(for landedColor: RouletteColor) -> Int {
        amount(for: landedColor) * landedColor.grossPayoutMultiplier
    }

    var expectedValue: Double {
        let totalDouble = Double(total)
        guard total > 0 else { return 0.0 }

        let redNet = (Double(red) * RouletteColor.red.netProfitMultiplier) - (totalDouble - Double(red))
        let blackNet = (Double(black) * RouletteColor.black.netProfitMultiplier) - (totalDouble - Double(black))
        let greenNet = (Double(green) * RouletteColor.green.netProfitMultiplier) - (totalDouble - Double(green))

        return (redNet * RouletteColor.red.probability)
            + (blackNet * RouletteColor.black.probability)
            + (greenNet * RouletteColor.green.probability)
    }
}

struct BetRecord: Identifiable, Equatable {
    enum Outcome: Equatable {
        case win
        case push
        case loss

        var label: String {
            switch self {
            case .win:
                return "Win"
            case .push:
                return "Break even"
            case .loss:
                return "Loss"
            }
        }
    }

    let id: UUID
    let landedPocket: Int
    let landedColor: RouletteColor
    let totalWagered: Int
    let grossPayout: Int

    init(
        id: UUID = UUID(),
        landedPocket: Int,
        landedColor: RouletteColor,
        totalWagered: Int,
        grossPayout: Int
    ) {
        self.id = id
        self.landedPocket = landedPocket
        self.landedColor = landedColor
        self.totalWagered = totalWagered
        self.grossPayout = grossPayout
    }

    var netProfit: Int {
        grossPayout - totalWagered
    }

    var outcome: Outcome {
        if netProfit > 0 {
            return .win
        } else if netProfit == 0 {
            return .push
        } else {
            return .loss
        }
    }
}

enum RouletteWheel {
    static let pocketCount = 19
    static let sliceAngleDegrees: Double = 360.0 / Double(pocketCount)

    // Pocket 0 is green, odd pockets are red, and even pockets are black.
    static func color(forPocketIndex index: Int) -> RouletteColor {
        let wrapped = ((index % pocketCount) + pocketCount) % pocketCount
        if wrapped == 0 {
            return .green
        }
        return wrapped.isMultiple(of: 2) ? .black : .red
    }

    static var pocketColors: [Color] {
        (0..<pocketCount).map { color(forPocketIndex: $0).wheelFillColor }
    }

    /// Computes a forward clockwise rotation angle that places the requested pocket under the 12 o'clock pointer.
    static func targetStopDegree(
        from currentDegree: Double,
        forPocketIndex pocketIndex: Int,
        extraFullSpins: Int = 5,
        offsetFraction: Double = 0.5
    ) -> Double {
        let clampedPocket = ((pocketIndex % pocketCount) + pocketCount) % pocketCount
        let clampedOffset = min(max(offsetFraction, 0.15), 0.85)
        let pocketAngleFromStart = (Double(clampedPocket) + clampedOffset) * sliceAngleDegrees
        let targetMod360 = (360.0 - pocketAngleFromStart).truncatingRemainder(dividingBy: 360.0)
        let normalizedTarget = targetMod360 < 0 ? targetMod360 + 360.0 : targetMod360

        let baseFullTurns = floor(currentDegree / 360.0) * 360.0
        var nextDegree = baseFullTurns + Double(max(extraFullSpins, 1)) * 360.0 + normalizedTarget
        if nextDegree <= currentDegree + 360.0 {
            nextDegree += 360.0
        }
        return nextDegree
    }

    /// Resolves which pocket index sits beneath the 12 o'clock pointer for a given clockwise rotation angle.
    static func pocketIndex(forDegree degree: Double) -> Int {
        let normalized = ((degree.truncatingRemainder(dividingBy: 360.0)) + 360.0)
            .truncatingRemainder(dividingBy: 360.0)
        let wheelPosition = (360.0 - normalized).truncatingRemainder(dividingBy: 360.0)
        let index = Int(floor(wheelPosition / sliceAngleDegrees))
        return min(max(index, 0), pocketCount - 1)
    }
}
