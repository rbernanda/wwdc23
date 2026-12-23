import Foundation

enum VigMarketType: String, CaseIterable, Identifiable, Equatable, Sendable {
    case twoWay
    case threeWay

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .twoWay:
            return "2-Way Market"
        case .threeWay:
            return "3-Way Market"
        }
    }

    var outcomeLabels: [String] {
        switch self {
        case .twoWay:
            return ["Side A", "Side B"]
        case .threeWay:
            return ["Home", "Draw", "Away"]
        }
    }
}

struct VigPreset: Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    let marketType: VigMarketType
    let decimalOdds: [Double]

    static let defaults: [VigPreset] = [
        VigPreset(
            id: "even-190",
            title: "Even 1.90 / 1.90",
            marketType: .twoWay,
            decimalOdds: [1.90, 1.90]
        ),
        VigPreset(
            id: "standard-110",
            title: "Standard -110",
            marketType: .twoWay,
            decimalOdds: [1.91, 1.91]
        ),
        VigPreset(
            id: "fav-dog",
            title: "Favorite vs. Dog",
            marketType: .twoWay,
            decimalOdds: [1.50, 2.70]
        ),
        VigPreset(
            id: "soccer-3way",
            title: "Soccer 1X2",
            marketType: .threeWay,
            decimalOdds: [2.10, 3.40, 3.60]
        )
    ]
}

struct VigOutcomeResult: Identifiable, Equatable, Sendable {
    let index: Int
    let label: String
    let offeredDecimalOdds: Double
    let impliedProbabilityPercent: Double
    let fairProbabilityPercent: Double
    let fairDecimalOdds: Double

    var id: Int { index }

    var vigPaddingPercent: Double {
        impliedProbabilityPercent - fairProbabilityPercent
    }
}

struct VigResult: Equatable, Sendable {
    let outcomes: [VigOutcomeResult]
    let totalImpliedPercent: Double
    let overroundPercent: Double
    let bookmakerHoldPercent: Double

    var isArbitrage: Bool {
        overroundPercent < -0.005
    }

    var isFairMarket: Bool {
        abs(overroundPercent) <= 0.005
    }
}

enum VigEvaluation: Equatable, Sendable {
    case incomplete
    case invalid(String)
    case calculated(VigResult)
}

enum VigCalculator {
    /// Removes proportional bookmaker margin (overround) from a 2-way or 3-way market.
    static func evaluate(
        marketType: VigMarketType,
        oddsInputs: [String],
        oddsFormat: OddsFormat = .decimal
    ) -> VigEvaluation {
        let labels = marketType.outcomeLabels
        let relevantInputs = Array(oddsInputs.prefix(labels.count))
        guard relevantInputs.count == labels.count else {
            return .incomplete
        }

        var parsedOdds: [Double] = []
        var hasEmpty = false

        for input in relevantInputs {
            let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                hasEmpty = true
                continue
            }
            guard let decimal = oddsFormat.parseToDecimalOdds(trimmed) else {
                return .invalid(oddsFormat.validationMessage)
            }
            parsedOdds.append(decimal)
        }

        if hasEmpty {
            return .incomplete
        }

        let impliedProbabilities = parsedOdds.map { 1.0 / $0 }
        let marketSum = impliedProbabilities.reduce(0.0, +)
        guard marketSum > 0 else {
            return .invalid(oddsFormat.validationMessage)
        }

        let overroundPercent = (marketSum - 1.0) * 100.0
        let bookmakerHoldPercent = (1.0 - (1.0 / marketSum)) * 100.0

        let outcomes: [VigOutcomeResult] = zip(labels.indices, labels).map { index, label in
            let offered = parsedOdds[index]
            let implied = impliedProbabilities[index]
            let fairProb = implied / marketSum
            let fairDecimal = 1.0 / fairProb
            return VigOutcomeResult(
                index: index,
                label: label,
                offeredDecimalOdds: offered,
                impliedProbabilityPercent: implied * 100.0,
                fairProbabilityPercent: fairProb * 100.0,
                fairDecimalOdds: fairDecimal
            )
        }

        return .calculated(
            VigResult(
                outcomes: outcomes,
                totalImpliedPercent: marketSum * 100.0,
                overroundPercent: overroundPercent,
                bookmakerHoldPercent: bookmakerHoldPercent
            )
        )
    }
}
