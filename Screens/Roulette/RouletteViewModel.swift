import Foundation

enum RouletteScreenMode: String, CaseIterable, Identifiable, Equatable, Sendable {
    case playTable
    case simulationLab

    var id: String { rawValue }

    var title: String {
        switch self {
        case .playTable:
            return "Play Table"
        case .simulationLab:
            return "Fast-Forward Lab"
        }
    }
}

@MainActor
final class RouletteViewModel: ObservableObject {
    nonisolated static let initialBalance: Int = 100
    nonisolated static let quickChipValues: [Int] = [5, 10, 25]

    @Published var screenMode: RouletteScreenMode = .playTable
    @Published private(set) var variant: RouletteVariant
    @Published private(set) var balance: Int
    @Published private(set) var bets: RouletteBets = RouletteBets()
    @Published private(set) var lastWageredBets: RouletteBets? = nil
    @Published var betAmountText: String = ""
    @Published private(set) var isBankrupt: Bool = false
    @Published var isBankruptModalPresented: Bool = false
    @Published var isSessionDebriefPresented: Bool = false
    @Published var isResponsibleGamblingPresented: Bool = false
    @Published var isHowToPlayPresented: Bool = false
    @Published private(set) var betHistory: [BetRecord] = []
    @Published private(set) var lastSpin: BetRecord? = nil
    @Published private(set) var wheelDegree: Double = 0.0
    @Published private(set) var isSpinning: Bool = false

    // Fast-Forward Monte Carlo & Martingale Lab state
    @Published var simStrategy: RouletteStrategy = .flat
    @Published var simBetColor: RouletteColor = .red
    @Published var simSpinCount: Int = 100
    @Published var simStartingBankroll: Double = 500
    @Published var simBaseStake: Double = 10
    @Published var simTableLimit: Double = 500
    @Published private(set) var simulationResult: RouletteSimulationResult? = nil
    @Published private(set) var simulationRunID: Int = 0

    private let randomPocketProvider: (Int) -> Int
    private let randomOffsetProvider: () -> Double
    private let randomExtraSpinsProvider: () -> Int
    private let hapticsEnabled: Bool
    private var spinTask: Task<Void, Never>?

    init(
        initialBalance: Int = RouletteViewModel.initialBalance,
        variant: RouletteVariant = .mini19,
        hapticsEnabled: Bool = true,
        randomPocketProvider: @escaping (Int) -> Int = { pocketCount in Int.random(in: 0..<pocketCount) },
        randomOffsetProvider: @escaping () -> Double = { Double.random(in: 0.2...0.8) },
        randomExtraSpinsProvider: @escaping () -> Int = { Int.random(in: 4...7) }
    ) {
        let clampedBalance = max(0, initialBalance)
        self.variant = variant
        self.balance = clampedBalance
        self.isBankrupt = clampedBalance == 0
        self.hapticsEnabled = hapticsEnabled
        self.randomPocketProvider = randomPocketProvider
        self.randomOffsetProvider = randomOffsetProvider
        self.randomExtraSpinsProvider = randomExtraSpinsProvider
    }

    deinit {
        spinTask?.cancel()
    }

    var totalBets: Int {
        bets.total
    }

    var expectedValue: Double {
        bets.expectedValue(for: variant)
    }

    var remainingBettableBalance: Int {
        max(0, balance - bets.total)
    }

    var parsedBetAmount: Int {
        Int(betAmountText) ?? 0
    }

    var sessionStats: RouletteSessionStats {
        RouletteSessionStats.compute(from: betHistory)
    }

    var gamblersFallacyNotice: GamblersFallacyNotice? {
        guard let streak = sessionStats.currentColorStreak else { return nil }
        let threshold = streak.color == .green ? 2 : 4
        guard streak.length >= threshold else { return nil }
        return GamblersFallacyNotice(streak: streak, variant: variant)
    }

    func runSimulation() {
        let config = RouletteSimulationConfig(
            variant: variant,
            strategy: simStrategy,
            betColor: simBetColor,
            startingBankroll: simStartingBankroll,
            baseStake: simBaseStake,
            tableLimit: simTableLimit,
            spinCount: simSpinCount
        )
        simulationResult = RouletteSimulator.run(
            config: config,
            randomPocketProvider: randomPocketProvider
        )
        simulationRunID += 1
    }

    var canPlaceBet: Bool {
        !isSpinning && !isBankrupt && parsedBetAmount > 0 && remainingBettableBalance > 0
    }

    var canUseQuickChips: Bool {
        !isSpinning && !isBankrupt && remainingBettableBalance > 0
    }

    var canSpin: Bool {
        !isSpinning && !isBankrupt && bets.total > 0 && bets.total <= balance
    }

    var canRebet: Bool {
        guard !isSpinning, !isBankrupt, bets.total == 0,
              let previous = lastWageredBets, previous.total > 0 else {
            return false
        }
        return previous.total <= balance
    }

    var canDoubleBets: Bool {
        guard !isSpinning, !isBankrupt else { return false }
        if bets.total > 0 {
            return (bets.total * 2) <= balance
        }
        if let previous = lastWageredBets, previous.total > 0 {
            return (previous.total * 2) <= balance
        }
        return false
    }

    var canClearBets: Bool {
        !isSpinning && (bets.total > 0 || !betAmountText.isEmpty)
    }

    var spinStatusMessage: String? {
        if isSpinning {
            return "Wheel is spinning..."
        }
        if isBankrupt {
            return "Your balance is $0. Tap Restart to play again."
        }
        if bets.total == 0 {
            if canRebet, let previous = lastWageredBets {
                return "Tap Rebet (\(AppTheme.formatWholeCurrency(previous.total))) or pick chips and a color to wager."
            }
            return "Choose a chip or enter a wager, then tap Red, Black, or Green."
        }
        if bets.total > balance {
            return "Your current bets (\(AppTheme.formatWholeCurrency(bets.total))) exceed your balance (\(AppTheme.formatWholeCurrency(balance))). Tap Clear to adjust."
        }
        return nil
    }

    func spinDuration(reduceMotion: Bool) -> Double {
        reduceMotion ? 0.35 : 1.6
    }

    func selectVariant(_ newVariant: RouletteVariant) {
        guard !isSpinning, newVariant != variant else { return }
        variant = newVariant
        wheelDegree = 0.0
    }

    func sanitizeBetAmountInput(_ rawValue: String) {
        if isBankrupt || remainingBettableBalance == 0 {
            if !betAmountText.isEmpty {
                betAmountText = ""
            }
            return
        }

        let digitsOnly = rawValue.filter { $0.isASCII && $0.isNumber }
        if digitsOnly.isEmpty {
            if betAmountText != "" {
                betAmountText = ""
            }
            return
        }

        let clamped = min(Int(digitsOnly) ?? remainingBettableBalance, remainingBettableBalance)
        let formatted = clamped > 0 ? String(clamped) : ""
        if betAmountText != formatted {
            betAmountText = formatted
        }
    }

    func addQuickChip(_ amount: Int) {
        guard canUseQuickChips, amount > 0 else { return }
        let updated = min(parsedBetAmount + amount, remainingBettableBalance)
        betAmountText = updated > 0 ? String(updated) : ""
        if hapticsEnabled {
            HapticFeedback.chipPlaced()
        }
    }

    func setMaxBetAmount() {
        guard canUseQuickChips else { return }
        betAmountText = String(remainingBettableBalance)
        if hapticsEnabled {
            HapticFeedback.chipPlaced()
        }
    }

    func placeBet(on color: RouletteColor) {
        guard !isSpinning, !isBankrupt else { return }
        let clampedAmount = min(parsedBetAmount, remainingBettableBalance)
        guard clampedAmount > 0 else { return }

        bets.add(clampedAmount, to: color)
        betAmountText = ""
        if hapticsEnabled {
            HapticFeedback.chipPlaced()
        }
    }

    func rebet() {
        guard canRebet, let previous = lastWageredBets else { return }
        bets = previous
        betAmountText = ""
        if hapticsEnabled {
            HapticFeedback.chipPlaced()
        }
    }

    func doubleBets() {
        guard canDoubleBets else { return }
        if bets.total > 0 {
            bets = bets.doubled
        } else if let previous = lastWageredBets {
            bets = previous.doubled
        }
        betAmountText = ""
        if hapticsEnabled {
            HapticFeedback.chipPlaced()
        }
    }

    func clearBets() {
        guard !isSpinning else { return }
        bets = RouletteBets()
        betAmountText = ""
    }

    func spinWheel(reduceMotion: Bool = false, settleImmediately: Bool = false) {
        guard canSpin else { return }

        let activeVariant = variant
        let activeBets = bets
        let targetPocket = randomPocketProvider(activeVariant.pocketCount)
        let offsetFraction = randomOffsetProvider()
        let extraSpins = reduceMotion ? 1 : randomExtraSpinsProvider()

        lastWageredBets = activeBets
        balance -= activeBets.total
        betAmountText = ""
        isSpinning = true

        if hapticsEnabled {
            HapticFeedback.spinStarted()
        }

        wheelDegree = RouletteWheel.targetStopDegree(
            from: wheelDegree,
            forPocketIndex: targetPocket,
            variant: activeVariant,
            extraFullSpins: extraSpins,
            offsetFraction: offsetFraction
        )

        spinTask?.cancel()

        if settleImmediately {
            let resolvedIndex = RouletteWheel.pocketIndex(forDegree: wheelDegree, variant: activeVariant)
            settleSpin(pocketIndex: resolvedIndex, activeBets: activeBets, activeVariant: activeVariant)
            return
        }

        let durationNanoseconds = UInt64(spinDuration(reduceMotion: reduceMotion) * 1_000_000_000)
        spinTask = Task { [weak self] in
            do {
                try await Task.sleep(nanoseconds: durationNanoseconds)
            } catch {
                return
            }
            guard !Task.isCancelled, let self else { return }
            let resolvedIndex = RouletteWheel.pocketIndex(forDegree: self.wheelDegree, variant: activeVariant)
            self.settleSpin(pocketIndex: resolvedIndex, activeBets: activeBets, activeVariant: activeVariant)
        }
    }

    func restart() {
        spinTask?.cancel()
        spinTask = nil
        balance = Self.initialBalance
        bets = RouletteBets()
        lastWageredBets = nil
        betAmountText = ""
        isBankrupt = false
        isBankruptModalPresented = false
        isSessionDebriefPresented = false
        betHistory = []
        lastSpin = nil
        wheelDegree = 0.0
        isSpinning = false
    }

    private func settleSpin(pocketIndex: Int, activeBets: RouletteBets, activeVariant: RouletteVariant) {
        let pocket = RouletteWheel.pocket(forIndex: pocketIndex, variant: activeVariant)
        let grossPayout = activeBets.grossPayout(for: pocket.color, variant: activeVariant)
        let record = BetRecord(
            landedPocket: pocket.index,
            landedPocketLabel: pocket.label,
            landedColor: pocket.color,
            variant: activeVariant,
            totalWagered: activeBets.total,
            grossPayout: grossPayout,
            expectedValue: activeBets.expectedValue(for: activeVariant)
        )

        balance += grossPayout
        bets = RouletteBets()
        betHistory.append(record)
        lastSpin = record
        isSpinning = false

        let wentBankrupt = balance <= 0
        if wentBankrupt {
            balance = 0
            isBankrupt = true
            isBankruptModalPresented = true
        }

        if hapticsEnabled {
            HapticFeedback.outcome(record.outcome, isBankrupt: wentBankrupt)
        }
    }
}
