import Foundation

@MainActor
final class ValueBetViewModel: ObservableObject {
    @Published var stake: String = ""
    @Published var odds: String = ""
    @Published var probability: String = ""

    let presets: [ValueBetPreset]

    init(presets: [ValueBetPreset] = ValueBetPreset.defaults) {
        self.presets = presets
    }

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

    func isPresetActive(_ preset: ValueBetPreset) -> Bool {
        stake.trimmingCharacters(in: .whitespacesAndNewlines) == preset.stake
            && odds.trimmingCharacters(in: .whitespacesAndNewlines) == preset.odds
            && probability.trimmingCharacters(in: .whitespacesAndNewlines) == preset.probability
    }

    func applyPreset(_ preset: ValueBetPreset) {
        stake = preset.stake
        odds = preset.odds
        probability = preset.probability
    }

    func reset() {
        stake = ""
        odds = ""
        probability = ""
    }
}
