import Foundation

enum ValueBetValidationError: Equatable, Identifiable {
    case invalidStake
    case invalidOdds
    case invalidProbability

    var id: Self { self }

    var message: String {
        switch self {
        case .invalidStake:
            return "Enter a stake greater than $0."
        case .invalidOdds:
            return "Enter decimal odds greater than 1.00 (for example, 1.90 or 2.10)."
        case .invalidProbability:
            return "Enter a probability between 0% and 100%."
        }
    }
}

struct ValueBetPreset: Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    let stake: String
    let odds: String
    let probability: String

    static let defaults: [ValueBetPreset] = [
        ValueBetPreset(
            id: "bookmaker-vig",
            title: "Bookmaker Vig",
            stake: "100",
            odds: "1.90",
            probability: "50"
        ),
        ValueBetPreset(
            id: "positive-underdog",
            title: "+EV Underdog",
            stake: "100",
            odds: "2.25",
            probability: "50"
        ),
        ValueBetPreset(
            id: "roulette-red",
            title: "Roulette Red",
            stake: "100",
            odds: "2.00",
            probability: "47.37"
        ),
        ValueBetPreset(
            id: "fair-coin",
            title: "Fair Coin",
            stake: "100",
            odds: "2.00",
            probability: "50"
        )
    ]
}

struct ValueBetResult: Equatable {
    let stake: Double
    let decimalOdds: Double
    let winProbabilityPercent: Double
    let expectedValue: Double
    let impliedProbabilityPercent: Double

    var edgePercent: Double {
        winProbabilityPercent - impliedProbabilityPercent
    }

    var roiPercent: Double {
        guard stake > 0 else { return 0.0 }
        return (expectedValue / stake) * 100.0
    }

    var isPositiveValue: Bool {
        expectedValue > 0.005
    }

    var isNegativeValue: Bool {
        expectedValue < -0.005
    }
}

enum ValueBetEvaluation: Equatable {
    case incomplete
    case invalid([ValueBetValidationError])
    case calculated(ValueBetResult)
}

enum ValueBetCalculator {
    static func parseNumber(_ raw: String) -> Double? {
        let trimmed = raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")
        guard !trimmed.isEmpty, let value = Double(trimmed), value.isFinite else {
            return nil
        }
        return value
    }

    /// Evaluates expected value for European decimal odds:
    /// EV = p * (odds - 1) * stake - (1 - p) * stake
    static func evaluate(
        stakeText: String,
        oddsText: String,
        probabilityText: String
    ) -> ValueBetEvaluation {
        let trimmedStake = stakeText.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedOdds = oddsText.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedProb = probabilityText.trimmingCharacters(in: .whitespacesAndNewlines)

        var errors: [ValueBetValidationError] = []

        var parsedStake: Double?
        if !trimmedStake.isEmpty {
            if let stake = parseNumber(trimmedStake), stake > 0 {
                parsedStake = stake
            } else {
                errors.append(.invalidStake)
            }
        }

        var parsedOdds: Double?
        if !trimmedOdds.isEmpty {
            if let odds = parseNumber(trimmedOdds), odds > 1.0 {
                parsedOdds = odds
            } else {
                errors.append(.invalidOdds)
            }
        }

        var parsedProbability: Double?
        if !trimmedProb.isEmpty {
            if let probability = parseNumber(trimmedProb), (0.0...100.0).contains(probability) {
                parsedProbability = probability
            } else {
                errors.append(.invalidProbability)
            }
        }

        if !errors.isEmpty {
            return .invalid(errors)
        }

        guard let stake = parsedStake,
              let odds = parsedOdds,
              let probability = parsedProbability else {
            return .incomplete
        }

        let winProbability = probability / 100.0
        let loseProbability = 1.0 - winProbability
        let netWinProfit = (odds - 1.0) * stake
        let expectedValue = (winProbability * netWinProfit) - (loseProbability * stake)
        let impliedProbabilityPercent = (1.0 / odds) * 100.0

        return .calculated(
            ValueBetResult(
                stake: stake,
                decimalOdds: odds,
                winProbabilityPercent: probability,
                expectedValue: expectedValue,
                impliedProbabilityPercent: impliedProbabilityPercent
            )
        )
    }
}
