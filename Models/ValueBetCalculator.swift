import Foundation

enum ValueBetValidationError: Equatable, Identifiable, Sendable {
    case invalidStake
    case invalidOdds(OddsFormat)
    case invalidProbability

    var id: String {
        switch self {
        case .invalidStake:
            return "invalidStake"
        case .invalidOdds(let format):
            return "invalidOdds-\(format.rawValue)"
        case .invalidProbability:
            return "invalidProbability"
        }
    }

    var message: String {
        switch self {
        case .invalidStake:
            return "Enter a stake greater than $0."
        case .invalidOdds(let format):
            return format.validationMessage
        case .invalidProbability:
            return "Enter a probability between 0% and 100%."
        }
    }
}

struct ValueBetPreset: Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    let stake: String
    let decimalOdds: Double
    let probability: String

    var odds: String {
        OddsFormat.decimal.format(decimalOdds: decimalOdds)
    }

    func formattedOdds(in format: OddsFormat) -> String {
        format.format(decimalOdds: decimalOdds)
    }

    static let defaults: [ValueBetPreset] = [
        ValueBetPreset(
            id: "bookmaker-vig",
            title: "Bookmaker Vig",
            stake: "100",
            decimalOdds: 1.90,
            probability: "50"
        ),
        ValueBetPreset(
            id: "positive-underdog",
            title: "+EV Underdog",
            stake: "100",
            decimalOdds: 2.25,
            probability: "50"
        ),
        ValueBetPreset(
            id: "roulette-red",
            title: "Roulette Red",
            stake: "100",
            decimalOdds: 2.00,
            probability: "47.37"
        ),
        ValueBetPreset(
            id: "fair-coin",
            title: "Fair Coin",
            stake: "100",
            decimalOdds: 2.00,
            probability: "50"
        )
    ]
}

struct ValueBetResult: Equatable, Sendable {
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

enum ValueBetEvaluation: Equatable, Sendable {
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

    /// Evaluates expected value using odds in the chosen format:
    /// EV = p * (decimalOdds - 1) * stake - (1 - p) * stake
    static func evaluate(
        stakeText: String,
        oddsText: String,
        probabilityText: String,
        oddsFormat: OddsFormat = .decimal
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
            if let odds = oddsFormat.parseToDecimalOdds(trimmedOdds) {
                parsedOdds = odds
            } else {
                errors.append(.invalidOdds(oddsFormat))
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
