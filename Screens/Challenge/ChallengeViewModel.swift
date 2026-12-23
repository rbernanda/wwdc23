import Foundation

@MainActor
final class ChallengeViewModel: ObservableObject {
    let scenarios: [ChallengeScenario]

    @Published var oddsFormat: OddsFormat = .decimal
    @Published private(set) var currentIndex: Int = 0
    @Published private(set) var currentAnswer: ChallengeAnswerRecord? = nil
    @Published private(set) var records: [ChallengeAnswerRecord] = []
    @Published private(set) var isCompleted: Bool = false

    private let randomUnitProvider: () -> Double

    init(
        scenarios: [ChallengeScenario] = ChallengeScenario.defaults,
        randomUnitProvider: @escaping () -> Double = { Double.random(in: 0.0..<1.0) }
    ) {
        precondition(!scenarios.isEmpty, "ChallengeViewModel requires at least one scenario.")
        self.scenarios = scenarios
        self.randomUnitProvider = randomUnitProvider
    }

    var currentScenario: ChallengeScenario {
        scenarios[min(currentIndex, scenarios.count - 1)]
    }

    var progressText: String {
        "\(min(currentIndex + 1, scenarios.count)) of \(scenarios.count)"
    }

    var hasAnsweredCurrent: Bool {
        currentAnswer != nil
    }

    var isLastScenario: Bool {
        currentIndex >= scenarios.count - 1
    }

    var summary: ChallengeSummary {
        ChallengeSummary.compute(from: records)
    }

    func submit(decision: ChallengeDecision) {
        guard !isCompleted, currentAnswer == nil else { return }
        let scenario = currentScenario
        let winProb = scenario.trueProbabilityPercent / 100.0
        let simulatedWon = randomUnitProvider() < winProb
        let record = ChallengeAnswerRecord(
            scenario: scenario,
            userDecision: decision,
            simulatedWon: simulatedWon
        )
        currentAnswer = record
        records.append(record)
    }

    func advance() {
        guard currentAnswer != nil else { return }
        if isLastScenario {
            currentAnswer = nil
            isCompleted = true
        } else {
            currentIndex += 1
            currentAnswer = nil
        }
    }

    func restart() {
        currentIndex = 0
        currentAnswer = nil
        records = []
        isCompleted = false
    }
}
