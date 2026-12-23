import SwiftUI

enum RouletteColor: String, CaseIterable, Identifiable, Equatable, Sendable {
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

    func grossPayoutMultiplier(for variant: RouletteVariant = .mini19) -> Int {
        switch self {
        case .red, .black:
            return 2
        case .green:
            return variant.greenGrossPayoutMultiplier
        }
    }

    func netProfitMultiplier(for variant: RouletteVariant = .mini19) -> Double {
        Double(grossPayoutMultiplier(for: variant) - 1)
    }

    func payoutLabel(for variant: RouletteVariant = .mini19) -> String {
        "\(grossPayoutMultiplier(for: variant))x"
    }

    func probability(for variant: RouletteVariant = .mini19) -> Double {
        Double(variant.pocketCount(for: self)) / Double(variant.pocketCount)
    }

    var grossPayoutMultiplier: Int {
        grossPayoutMultiplier(for: .mini19)
    }

    var netProfitMultiplier: Double {
        netProfitMultiplier(for: .mini19)
    }

    var payoutLabel: String {
        payoutLabel(for: .mini19)
    }

    var probability: Double {
        probability(for: .mini19)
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

    var wheelTextColor: Color {
        switch self {
        case .red, .black:
            return AppTheme.textPrimary
        case .green:
            return AppTheme.canvas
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
}

struct RoulettePocket: Identifiable, Equatable, Sendable {
    let index: Int
    let label: String
    let color: RouletteColor

    var id: Int { index }
}

enum RouletteVariant: String, CaseIterable, Identifiable, Equatable, Sendable {
    case mini19
    case european37
    case american38

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .mini19:
            return "Mini 19"
        case .european37:
            return "European 37"
        case .american38:
            return "American 38"
        }
    }

    var shortName: String {
        switch self {
        case .mini19:
            return "Mini 19"
        case .european37:
            return "Euro 37"
        case .american38:
            return "US 38"
        }
    }

    var pocketCount: Int {
        pockets.count
    }

    var sliceAngleDegrees: Double {
        360.0 / Double(pocketCount)
    }

    var greenPocketCount: Int {
        switch self {
        case .mini19, .european37:
            return 1
        case .american38:
            return 2
        }
    }

    var redBlackPocketCountEach: Int {
        (pocketCount - greenPocketCount) / 2
    }

    var greenGrossPayoutMultiplier: Int {
        switch self {
        case .mini19, .american38:
            return 18
        case .european37:
            return 36
        }
    }

    // House edge magnitude expressed as a positive percentage (e.g., 5.26 for -5.26%).
    var houseEdgePercent: Double {
        (Double(greenPocketCount) / Double(pocketCount)) * 100.0
    }

    var summaryLine: String {
        let rb = redBlackPocketCountEach
        let greenLabel = greenPocketCount == 1 ? "1 Green" : "\(greenPocketCount) Green"
        return "\(pocketCount) pockets: \(rb) Red (2x), \(rb) Black (2x), \(greenLabel) (\(greenGrossPayoutMultiplier)x)"
    }

    func pocketCount(for color: RouletteColor) -> Int {
        switch color {
        case .red, .black:
            return redBlackPocketCountEach
        case .green:
            return greenPocketCount
        }
    }

    var pockets: [RoulettePocket] {
        switch self {
        case .mini19:
            return Self.mini19Pockets
        case .european37:
            return Self.european37Pockets
        case .american38:
            return Self.american38Pockets
        }
    }

    func pocket(at index: Int) -> RoulettePocket {
        let count = pocketCount
        let wrapped = ((index % count) + count) % count
        return pockets[wrapped]
    }

    private static let redNumbers: Set<Int> = [
        1, 3, 5, 7, 9, 12, 14, 16, 18,
        19, 21, 23, 25, 27, 30, 32, 34, 36
    ]

    private static let mini19Pockets: [RoulettePocket] = (0..<19).map { index in
        let color: RouletteColor
        if index == 0 {
            color = .green
        } else {
            color = index.isMultiple(of: 2) ? .black : .red
        }
        return RoulettePocket(index: index, label: "\(index)", color: color)
    }

    // Official single-zero European wheel clockwise sequence.
    private static let european37Pockets: [RoulettePocket] = {
        let sequence = [
            0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10,
            5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26
        ]
        return sequence.enumerated().map { index, number in
            let color: RouletteColor = number == 0 ? .green : (redNumbers.contains(number) ? .red : .black)
            return RoulettePocket(index: index, label: "\(number)", color: color)
        }
    }()

    // Official double-zero American wheel clockwise sequence.
    private static let american38Pockets: [RoulettePocket] = {
        let sequence = [
            "0", "28", "9", "26", "30", "11", "7", "20", "32", "17", "5", "22", "34", "15", "3", "24", "36", "13", "1",
            "00", "27", "10", "25", "29", "12", "8", "19", "31", "18", "6", "21", "33", "16", "4", "23", "35", "14", "2"
        ]
        return sequence.enumerated().map { index, label in
            let color: RouletteColor
            if label == "0" || label == "00" {
                color = .green
            } else if let number = Int(label), redNumbers.contains(number) {
                color = .red
            } else {
                color = .black
            }
            return RoulettePocket(index: index, label: label, color: color)
        }
    }()
}

struct RouletteBets: Equatable, Sendable {
    var red: Int = 0
    var black: Int = 0
    var green: Int = 0

    var total: Int {
        red + black + green
    }

    var doubled: RouletteBets {
        RouletteBets(red: red * 2, black: black * 2, green: green * 2)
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

    func grossPayout(for landedColor: RouletteColor, variant: RouletteVariant = .mini19) -> Int {
        amount(for: landedColor) * landedColor.grossPayoutMultiplier(for: variant)
    }

    func expectedValue(for variant: RouletteVariant = .mini19) -> Double {
        let totalDouble = Double(total)
        guard total > 0 else { return 0.0 }

        let redNet = (Double(red) * RouletteColor.red.netProfitMultiplier(for: variant)) - (totalDouble - Double(red))
        let blackNet = (Double(black) * RouletteColor.black.netProfitMultiplier(for: variant)) - (totalDouble - Double(black))
        let greenNet = (Double(green) * RouletteColor.green.netProfitMultiplier(for: variant)) - (totalDouble - Double(green))

        return (redNet * RouletteColor.red.probability(for: variant))
            + (blackNet * RouletteColor.black.probability(for: variant))
            + (greenNet * RouletteColor.green.probability(for: variant))
    }

    var expectedValue: Double {
        expectedValue(for: .mini19)
    }
}

struct BetRecord: Identifiable, Equatable, Sendable {
    enum Outcome: Equatable, Sendable {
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
    let landedPocketLabel: String
    let landedColor: RouletteColor
    let variant: RouletteVariant
    let totalWagered: Int
    let grossPayout: Int
    let expectedValue: Double

    init(
        id: UUID = UUID(),
        landedPocket: Int,
        landedPocketLabel: String? = nil,
        landedColor: RouletteColor,
        variant: RouletteVariant = .mini19,
        totalWagered: Int,
        grossPayout: Int,
        expectedValue: Double? = nil
    ) {
        self.id = id
        self.landedPocket = landedPocket
        self.landedPocketLabel = landedPocketLabel ?? "\(landedPocket)"
        self.landedColor = landedColor
        self.variant = variant
        self.totalWagered = totalWagered
        self.grossPayout = grossPayout
        self.expectedValue = expectedValue ?? (-Double(totalWagered) * (variant.houseEdgePercent / 100.0))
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

struct ColorStreak: Equatable, Sendable {
    let color: RouletteColor
    let length: Int
}

struct RouletteSessionStats: Equatable, Sendable {
    let totalSpins: Int
    let totalWagered: Int
    let totalGrossPayout: Int
    let actualNetProfit: Int
    let expectedNetProfit: Double
    let winCount: Int
    let pushCount: Int
    let lossCount: Int
    let longestColorStreak: ColorStreak?
    let currentColorStreak: ColorStreak?

    var varianceFromExpected: Double {
        Double(actualNetProfit) - expectedNetProfit
    }

    static func compute(from records: [BetRecord]) -> RouletteSessionStats {
        var wagered = 0
        var payout = 0
        var expected = 0.0
        var wins = 0
        var pushes = 0
        var losses = 0

        var bestStreak: ColorStreak?
        var activeColor: RouletteColor?
        var activeLength = 0

        for record in records {
            wagered += record.totalWagered
            payout += record.grossPayout
            expected += record.expectedValue

            switch record.outcome {
            case .win:
                wins += 1
            case .push:
                pushes += 1
            case .loss:
                losses += 1
            }

            if activeColor == record.landedColor {
                activeLength += 1
            } else {
                activeColor = record.landedColor
                activeLength = 1
            }

            if activeLength > (bestStreak?.length ?? 0) {
                bestStreak = ColorStreak(color: record.landedColor, length: activeLength)
            }
        }

        let currentStreak: ColorStreak? = activeColor.map { ColorStreak(color: $0, length: activeLength) }

        return RouletteSessionStats(
            totalSpins: records.count,
            totalWagered: wagered,
            totalGrossPayout: payout,
            actualNetProfit: payout - wagered,
            expectedNetProfit: expected,
            winCount: wins,
            pushCount: pushes,
            lossCount: losses,
            longestColorStreak: bestStreak,
            currentColorStreak: currentStreak
        )
    }
}

enum RouletteWheel {
    static let pocketCount = RouletteVariant.mini19.pocketCount
    static let sliceAngleDegrees: Double = RouletteVariant.mini19.sliceAngleDegrees

    static func color(forPocketIndex index: Int, variant: RouletteVariant = .mini19) -> RouletteColor {
        variant.pocket(at: index).color
    }

    static func pocket(forIndex index: Int, variant: RouletteVariant = .mini19) -> RoulettePocket {
        variant.pocket(at: index)
    }

    static var pocketColors: [Color] {
        RouletteVariant.mini19.pockets.map { $0.color.wheelFillColor }
    }

    /// Computes a forward clockwise rotation angle that places the requested pocket under the 12 o'clock pointer.
    static func targetStopDegree(
        from currentDegree: Double,
        forPocketIndex pocketIndex: Int,
        variant: RouletteVariant = .mini19,
        extraFullSpins: Int = 5,
        offsetFraction: Double = 0.5
    ) -> Double {
        let count = variant.pocketCount
        let sliceAngle = variant.sliceAngleDegrees
        let clampedPocket = ((pocketIndex % count) + count) % count
        let clampedOffset = min(max(offsetFraction, 0.15), 0.85)
        let pocketAngleFromStart = (Double(clampedPocket) + clampedOffset) * sliceAngle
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
    static func pocketIndex(forDegree degree: Double, variant: RouletteVariant = .mini19) -> Int {
        let count = variant.pocketCount
        let sliceAngle = variant.sliceAngleDegrees
        let normalized = ((degree.truncatingRemainder(dividingBy: 360.0)) + 360.0)
            .truncatingRemainder(dividingBy: 360.0)
        let wheelPosition = (360.0 - normalized).truncatingRemainder(dividingBy: 360.0)
        let index = Int(floor(wheelPosition / sliceAngle))
        return min(max(index, 0), count - 1)
    }
}
