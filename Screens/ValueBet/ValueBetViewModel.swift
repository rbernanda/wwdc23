import Foundation

enum ValueBetTool: String, CaseIterable, Identifiable, Equatable, Sendable {
    case evAndKelly
    case bookmakerVig

    var id: String { rawValue }

    var title: String {
        switch self {
        case .evAndKelly:
            return "EV & Kelly"
        case .bookmakerVig:
            return "Bookmaker Vig"
        }
    }
}

@MainActor
final class ValueBetViewModel: ObservableObject {
    @Published var activeTool: ValueBetTool = .evAndKelly
    @Published var oddsFormat: OddsFormat = .decimal

    // EV & Kelly inputs
    @Published var stake: String = ""
    @Published var odds: String = ""
    @Published var probability: String = ""
    @Published var bankroll: String = ""

    // Bookmaker Vig inputs
    @Published var vigMarketType: VigMarketType = .twoWay
    @Published var vigSideAOdds: String = ""
    @Published var vigSideBOdds: String = ""
    @Published var vigSideCOdds: String = ""

    let presets: [ValueBetPreset]
    let vigPresets: [VigPreset]

    init(
        presets: [ValueBetPreset] = ValueBetPreset.defaults,
        vigPresets: [VigPreset] = VigPreset.defaults
    ) {
        self.presets = presets
        self.vigPresets = vigPresets
    }

    var evaluation: ValueBetEvaluation {
        ValueBetCalculator.evaluate(
            stakeText: stake,
            oddsText: odds,
            probabilityText: probability,
            oddsFormat: oddsFormat
        )
    }

    var parsedDecimalOdds: Double? {
        oddsFormat.parseToDecimalOdds(odds)
    }

    var kellyEvaluation: KellyEvaluation {
        KellyCalculator.evaluate(
            bankrollText: bankroll,
            betEvaluation: evaluation
        )
    }

    var vigEvaluation: VigEvaluation {
        VigCalculator.evaluate(
            marketType: vigMarketType,
            oddsInputs: [vigSideAOdds, vigSideBOdds, vigSideCOdds],
            oddsFormat: oddsFormat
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
            || !bankroll.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var hasAnyVigInput: Bool {
        !vigSideAOdds.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !vigSideBOdds.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || (vigMarketType == .threeWay && !vigSideCOdds.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }

    func setOddsFormat(_ newFormat: OddsFormat) {
        guard newFormat != oddsFormat else { return }
        let oldFormat = oddsFormat

        if let currentDecimal = oldFormat.parseToDecimalOdds(odds) {
            odds = newFormat.format(decimalOdds: currentDecimal)
        }
        if let sideADecimal = oldFormat.parseToDecimalOdds(vigSideAOdds) {
            vigSideAOdds = newFormat.format(decimalOdds: sideADecimal)
        }
        if let sideBDecimal = oldFormat.parseToDecimalOdds(vigSideBOdds) {
            vigSideBOdds = newFormat.format(decimalOdds: sideBDecimal)
        }
        if let sideCDecimal = oldFormat.parseToDecimalOdds(vigSideCOdds) {
            vigSideCOdds = newFormat.format(decimalOdds: sideCDecimal)
        }

        oddsFormat = newFormat
    }

    func isPresetActive(_ preset: ValueBetPreset) -> Bool {
        guard stake.trimmingCharacters(in: .whitespacesAndNewlines) == preset.stake,
              probability.trimmingCharacters(in: .whitespacesAndNewlines) == preset.probability,
              let parsedOdds = parsedDecimalOdds else {
            return false
        }
        return abs(parsedOdds - preset.decimalOdds) < 0.015
    }

    func applyPreset(_ preset: ValueBetPreset) {
        stake = preset.stake
        odds = preset.formattedOdds(in: oddsFormat)
        probability = preset.probability
    }

    func applyKellyStake(_ recommendedStake: Double) {
        guard recommendedStake > 0 else { return }
        let rounded = (recommendedStake * 100.0).rounded() / 100.0
        if abs(rounded - rounded.rounded()) < 0.005 {
            stake = String(Int(rounded.rounded()))
        } else {
            stake = String(format: "%.2f", rounded)
        }
    }

    func isVigPresetActive(_ preset: VigPreset) -> Bool {
        guard vigMarketType == preset.marketType else { return false }
        let rawInputs = [vigSideAOdds, vigSideBOdds, vigSideCOdds].prefix(preset.decimalOdds.count)
        for (raw, target) in zip(rawInputs, preset.decimalOdds) {
            guard let parsed = oddsFormat.parseToDecimalOdds(raw),
                  abs(parsed - target) < 0.015 else {
                return false
            }
        }
        return true
    }

    func applyVigPreset(_ preset: VigPreset) {
        vigMarketType = preset.marketType
        vigSideAOdds = preset.decimalOdds.indices.contains(0)
            ? oddsFormat.format(decimalOdds: preset.decimalOdds[0])
            : ""
        vigSideBOdds = preset.decimalOdds.indices.contains(1)
            ? oddsFormat.format(decimalOdds: preset.decimalOdds[1])
            : ""
        vigSideCOdds = preset.decimalOdds.indices.contains(2)
            ? oddsFormat.format(decimalOdds: preset.decimalOdds[2])
            : ""
    }

    func sendVigOutcomeToEVCalculator(_ outcome: VigOutcomeResult) {
        if stake.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            stake = "100"
        }
        odds = oddsFormat.format(decimalOdds: outcome.offeredDecimalOdds)
        probability = String(format: "%.1f", outcome.fairProbabilityPercent)
        activeTool = .evAndKelly
    }

    func reset() {
        stake = ""
        odds = ""
        probability = ""
        bankroll = ""
    }

    func resetVig() {
        vigSideAOdds = ""
        vigSideBOdds = ""
        vigSideCOdds = ""
    }
}
