import Foundation

enum ChallengeDecision: String, Equatable, Sendable {
    case bet
    case pass

    var displayName: String {
        switch self {
        case .bet:
            return "Bet"
        case .pass:
            return "Pass"
        }
    }
}

struct ChallengeScenario: Identifiable, Equatable, Sendable {
    let id: String
    let category: String
    let title: String
    let prompt: String
    let stake: Double
    let decimalOdds: Double
    let trueProbabilityPercent: Double
    let explanation: String

    var impliedProbabilityPercent: Double {
        (1.0 / decimalOdds) * 100.0
    }

    var edgePercent: Double {
        trueProbabilityPercent - impliedProbabilityPercent
    }

    var expectedValue: Double {
        let winProb = trueProbabilityPercent / 100.0
        let loseProb = 1.0 - winProb
        let netProfit = (decimalOdds - 1.0) * stake
        return (winProb * netProfit) - (loseProb * stake)
    }

    var optimalDecision: ChallengeDecision {
        expectedValue > 0.005 ? .bet : .pass
    }

    static let defaults: [ChallengeScenario] = [
        ChallengeScenario(
            id: "vig-coin-flip",
            category: "Illustrative Spread",
            title: "50/50 Match at Standard Vig",
            prompt: "Your model puts both sides at an exact 50% chance to win. The bookmaker prices your side at 1.90.",
            stake: 100,
            decimalOdds: 1.90,
            trueProbabilityPercent: 50,
            explanation: "At 1.90 odds, the implied break-even rate is 52.6%. Betting a 50% coin flip into standard vig gives -$5.00 EV per $100 wagered."
        ),
        ChallengeScenario(
            id: "mispriced-underdog",
            category: "Illustrative Basketball Line",
            title: "Mispriced Home Underdog",
            prompt: "Injury news shifted the market, leaving the home underdog at 2.40 while your estimate gives them a 45% chance to win.",
            stake: 100,
            decimalOdds: 2.40,
            trueProbabilityPercent: 45,
            explanation: "You do not need a 50%+ win rate to make money. Odds of 2.40 only need 41.7% to break even, so 45% yields +$8.00 EV."
        ),
        ChallengeScenario(
            id: "heavy-favorite-trap",
            category: "Illustrative Favorite Trap",
            title: "Overpriced Heavy Favorite",
            prompt: "A strong contender has a 76% true chance to win, and the bookmaker offers 1.25 on their moneyline.",
            stake: 100,
            decimalOdds: 1.25,
            trueProbabilityPercent: 76,
            explanation: "Winning 76% of the time feels safe, but 1.25 odds require an 80.0% win rate just to break even. This line carries -$5.00 EV."
        ),
        ChallengeScenario(
            id: "longshot-value",
            category: "Illustrative Soccer Line",
            title: "High-Variance Longshot",
            prompt: "An away underdog is priced at 4.50 while your scouting estimate gives them a 25% chance to pull off the upset.",
            stake: 100,
            decimalOdds: 4.50,
            trueProbabilityPercent: 25,
            explanation: "Odds of 4.50 imply 22.2%. A 25% true chance produces +$12.50 EV, though high variance requires disciplined small stake sizing."
        ),
        ChallengeScenario(
            id: "european-roulette-red",
            category: "Fixed Casino Odds",
            title: "European Single-Zero Red",
            prompt: "A European 37-pocket wheel pays 2.00 on Red (18 red, 18 black, 1 green zero, or 48.65% true win chance).",
            stake: 100,
            decimalOdds: 2.00,
            trueProbabilityPercent: 48.65,
            explanation: "European roulette cuts American roulette's edge in half, yet 48.65% still falls below 50.0% break-even, yielding -$2.70 EV per $100."
        ),
        ChallengeScenario(
            id: "value-favorite",
            category: "Illustrative Tennis Line",
            title: "Underpriced Slight Favorite",
            prompt: "Surface matchup numbers give the favorite a 62% true chance to win, and the current line sits at 1.75.",
            stake: 100,
            decimalOdds: 1.75,
            trueProbabilityPercent: 62,
            explanation: "Favorites can be value bets too. Odds of 1.75 imply 57.1%, so a 62% true probability creates a +4.9% edge and +$8.50 EV."
        ),
        ChallengeScenario(
            id: "zero-vig-fair-coin",
            category: "Illustrative Fair Market",
            title: "Zero-Vig Fair Coin Toss",
            prompt: "A friend offers even 2.00 odds on a fair coin flip with an exact 50% chance to win.",
            stake: 100,
            decimalOdds: 2.00,
            trueProbabilityPercent: 50,
            explanation: "Fair odds carry $0.00 expected value: variance with no statistical edge. Value bettors pass unless expected value is strictly positive."
        ),
        ChallengeScenario(
            id: "three-way-draw",
            category: "Illustrative 3-Way Draw",
            title: "Mispriced Draw Outcome",
            prompt: "Two defensive teams project a 30% chance of finishing level, while the bookmaker lists the Draw at 3.60.",
            stake: 100,
            decimalOdds: 3.60,
            trueProbabilityPercent: 30,
            explanation: "Odds of 3.60 imply 27.8% break-even. At a 30% true draw probability, the wager delivers a +2.2% edge and +$8.00 EV."
        )
    ]
}

struct ChallengeAnswerRecord: Identifiable, Equatable, Sendable {
    let scenario: ChallengeScenario
    let userDecision: ChallengeDecision
    let simulatedWon: Bool

    var id: String { scenario.id }

    var isOptimalDecision: Bool {
        userDecision == scenario.optimalDecision
    }

    var capturedExpectedValue: Double {
        userDecision == .bet ? scenario.expectedValue : 0.0
    }

    var simulatedNetProfit: Double {
        guard userDecision == .bet else { return 0.0 }
        if simulatedWon {
            return (scenario.decimalOdds - 1.0) * scenario.stake
        }
        return -scenario.stake
    }

    var verdictTitle: String {
        switch (userDecision, scenario.optimalDecision) {
        case (.bet, .bet):
            return "Good Decision (+EV Bet)"
        case (.pass, .pass):
            return "Smart Pass (Avoided Trap)"
        case (.bet, .pass):
            return "Negative-EV Trap"
        case (.pass, .bet):
            return "Missed Value"
        }
    }

    var luckNote: String {
        switch userDecision {
        case .bet:
            let profitText = AppTheme.formatCurrency(simulatedNetProfit, signed: true)
            if simulatedWon && isOptimalDecision {
                return "Simulated result: Won (\(profitText)). Good process aligned with the outcome this time."
            }
            if !simulatedWon && isOptimalDecision {
                return "Simulated result: Lost (\(profitText)). Good process, unlucky result: positive-EV bets still lose regularly in the short run."
            }
            if simulatedWon && !isOptimalDecision {
                return "Simulated result: Won (\(profitText)). Bad process, lucky outcome: one win does not make a negative-EV line profitable."
            }
            return "Simulated result: Lost (\(profitText)). Both the math and the simulated outcome went against this wager."

        case .pass:
            let outcomeWord = simulatedWon ? "would have won" : "would have lost"
            if isOptimalDecision {
                return "Simulated outcome \(outcomeWord), and passing was still the right call because the line offered no positive edge."
            }
            return "Simulated outcome \(outcomeWord), and passing left \(AppTheme.formatCurrency(scenario.expectedValue, signed: true)) of expected value on the table."
        }
    }
}

struct ChallengeSummary: Equatable, Sendable {
    let totalScenarios: Int
    let optimalDecisions: Int
    let betsPlaced: Int
    let passesMade: Int
    let capturedExpectedValue: Double
    let maxPossibleExpectedValue: Double
    let simulatedNetProfit: Double

    var accuracyPercent: Double {
        guard totalScenarios > 0 else { return 0.0 }
        return (Double(optimalDecisions) / Double(totalScenarios)) * 100.0
    }

    var gradeHeadline: String {
        if optimalDecisions == totalScenarios {
            return "Sharp EV Discipline"
        }
        if accuracyPercent >= 75.0 {
            return "Strong Process"
        }
        if accuracyPercent >= 50.0 {
            return "Building Your Edge"
        }
        return "Watch Out for Vig Traps"
    }

    static func compute(from records: [ChallengeAnswerRecord]) -> ChallengeSummary {
        let optimal = records.filter(\.isOptimalDecision).count
        let bets = records.filter { $0.userDecision == .bet }.count
        let passes = records.count - bets
        let capturedEV = records.map(\.capturedExpectedValue).reduce(0.0, +)
        let maxEV = records.map { max($0.scenario.expectedValue, 0.0) }.reduce(0.0, +)
        let simNet = records.map(\.simulatedNetProfit).reduce(0.0, +)

        return ChallengeSummary(
            totalScenarios: records.count,
            optimalDecisions: optimal,
            betsPlaced: bets,
            passesMade: passes,
            capturedExpectedValue: capturedEV,
            maxPossibleExpectedValue: maxEV,
            simulatedNetProfit: simNet
        )
    }
}
