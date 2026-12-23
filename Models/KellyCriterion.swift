import Foundation

enum KellyRiskLevel: Equatable, Sendable {
    case noEdge
    case conservative
    case optimalToAggressive
    case overBetting
    case severeRuinRisk

    var title: String {
        switch self {
        case .noEdge:
            return "No Edge (Skip Bet)"
        case .conservative:
            return "Disciplined Stake"
        case .optimalToAggressive:
            return "Aggressive Growth"
        case .overBetting:
            return "Over-Betting"
        case .severeRuinRisk:
            return "High Risk of Ruin"
        }
    }

    var explanation: String {
        switch self {
        case .noEdge:
            return "Expected value is zero or negative. Kelly sizing recommends $0 because any wager shrinks your bankroll over time."
        case .conservative:
            return "At or below Half Kelly. Captures roughly 75% of maximum compound growth while sharply reducing bankroll swings."
        case .optimalToAggressive:
            return "Between Half and Full Kelly. High theoretical growth rate, but expect deep short-term drawdowns."
        case .overBetting:
            return "Above Full Kelly. Betting larger than Full Kelly lowers long-term compound growth and increases volatility."
        case .severeRuinRisk:
            return "Above 2x Full Kelly. Even on a positive-EV bet, over-betting this heavily produces negative long-term compound growth and severe risk of ruin."
        }
    }
}

struct KellyResult: Equatable, Sendable {
    let bankroll: Double
    let fullKellyFraction: Double
    let halfKellyFraction: Double
    let quarterKellyFraction: Double
    let fullKellyStake: Double
    let halfKellyStake: Double
    let quarterKellyStake: Double
    let currentStakePercentOfBankroll: Double
    let riskLevel: KellyRiskLevel

    var hasPositiveEdge: Bool {
        fullKellyFraction > 0.0001
    }
}

enum KellyEvaluation: Equatable, Sendable {
    case empty
    case invalidBankroll
    case waitingForBet
    case calculated(KellyResult)
}

enum KellyCalculator {
    /// Computes Kelly Criterion sizing for European decimal odds (> 1.0) and win probability in [0, 100].
    /// Formula: f* = (b * p - q) / b, where b = decimalOdds - 1 and q = 1 - p.
    static func evaluate(
        bankrollText: String,
        betEvaluation: ValueBetEvaluation
    ) -> KellyEvaluation {
        let trimmed = bankrollText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return .empty
        }

        guard let bankroll = ValueBetCalculator.parseNumber(trimmed), bankroll > 0 else {
            return .invalidBankroll
        }

        guard case .calculated(let bet) = betEvaluation else {
            return .waitingForBet
        }

        let netMultiplier = bet.decimalOdds - 1.0
        guard netMultiplier > 0 else {
            return .waitingForBet
        }

        let winProb = bet.winProbabilityPercent / 100.0
        let loseProb = 1.0 - winProb
        let rawFraction = ((netMultiplier * winProb) - loseProb) / netMultiplier
        let fullFraction = min(max(rawFraction, 0.0), 1.0)
        let halfFraction = fullFraction * 0.5
        let quarterFraction = fullFraction * 0.25

        let fullStake = bankroll * fullFraction
        let halfStake = bankroll * halfFraction
        let quarterStake = bankroll * quarterFraction
        let stakePercent = (bet.stake / bankroll) * 100.0

        let riskLevel: KellyRiskLevel
        if fullFraction <= 0.0001 {
            riskLevel = .noEdge
        } else if bet.stake <= halfStake + 0.005 {
            riskLevel = .conservative
        } else if bet.stake <= fullStake + 0.005 {
            riskLevel = .optimalToAggressive
        } else if bet.stake <= (fullStake * 2.0) + 0.005 {
            riskLevel = .overBetting
        } else {
            riskLevel = .severeRuinRisk
        }

        return .calculated(
            KellyResult(
                bankroll: bankroll,
                fullKellyFraction: fullFraction,
                halfKellyFraction: halfFraction,
                quarterKellyFraction: quarterFraction,
                fullKellyStake: fullStake,
                halfKellyStake: halfStake,
                quarterKellyStake: quarterStake,
                currentStakePercentOfBankroll: stakePercent,
                riskLevel: riskLevel
            )
        )
    }
}
