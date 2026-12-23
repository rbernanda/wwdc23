import Foundation

@MainActor
final class ValueBetViewModel: ObservableObject {
    @Published var stake: String = ""
    @Published var odds: String = ""
    @Published var probability: String = ""

    var evaluation: ValueBetEvaluation {
        ValueBetCalculator.evaluate(
            stakeText: stake,
            oddsText: odds,
            probabilityText: probability
        )
    }

    var expectedValue: Double {
        if case .calculated(let result) = evaluation {
            return result.expectedValue
        }
        return 0.0
    }

    var hasAnyInput: Bool {
        !stake.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !odds.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !probability.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func reset() {
        stake = ""
        odds = ""
        probability = ""
    }
}
