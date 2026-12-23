import Foundation

@MainActor
final class RouletteViewModel: ObservableObject {
    nonisolated static let initialBalance: Int = 100

    @Published private(set) var balance: Int
    @Published private(set) var bets: RouletteBets = RouletteBets()
    @Published var betAmountText: String = ""
    @Published private(set) var isBankrupt: Bool = false
    @Published var isBankruptModalPresented: Bool = false
    @Published var isHowToPlayPresented: Bool = false
    @Published private(set) var betHistory: [BetRecord] = []
    @Published private(set) var lastSpin: BetRecord? = nil
    @Published private(set) var wheelDegree: Double = 0.0
    @Published private(set) var isSpinning: Bool = false

    private let randomPocketProvider: () -> Int
    private let randomOffsetProvider: () -> Double
    private let randomExtraSpinsProvider: () -> Int
    private var spinTask: Task<Void, Never>?

    init(
        initialBalance: Int = RouletteViewModel.initialBalance,
        randomPocketProvider: @escaping () -> Int = { Int.random(in: 0..<RouletteWheel.pocketCount) },
        randomOffsetProvider: @escaping () -> Double = { Double.random(in: 0.2...0.8) },
        randomExtraSpinsProvider: @escaping () -> Int = { Int.random(in: 4...7) }
    ) {
        let clampedBalance = max(0, initialBalance)
        self.balance = clampedBalance
        self.isBankrupt = clampedBalance == 0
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
        bets.expectedValue
    }

    var remainingBettableBalance: Int {
        max(0, balance - bets.total)
    }

    var parsedBetAmount: Int {
        Int(betAmountText) ?? 0
    }

    var canPlaceBet: Bool {
        !isSpinning && !isBankrupt && parsedBetAmount > 0 && remainingBettableBalance > 0
    }

    var canSpin: Bool {
        !isSpinning && !isBankrupt && bets.total > 0 && bets.total <= balance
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
            return "Enter a wager and tap Red, Black, or Green to place a bet."
        }
        if bets.total > balance {
            return "Your current bets (\(AppTheme.formatWholeCurrency(bets.total))) exceed your balance (\(AppTheme.formatWholeCurrency(balance))). Tap Clear to adjust."
        }
        return nil
    }

    func spinDuration(reduceMotion: Bool) -> Double {
        reduceMotion ? 0.35 : 1.6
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

    func placeBet(on color: RouletteColor) {
        guard !isSpinning, !isBankrupt else { return }
        let clampedAmount = min(parsedBetAmount, remainingBettableBalance)
        guard clampedAmount > 0 else { return }

        bets.add(clampedAmount, to: color)
        betAmountText = ""
    }

    func clearBets() {
        guard !isSpinning else { return }
        bets = RouletteBets()
        betAmountText = ""
    }

    func spinWheel(reduceMotion: Bool = false, settleImmediately: Bool = false) {
        guard canSpin else { return }

        let activeBets = bets
        let targetPocket = randomPocketProvider()
        let offsetFraction = randomOffsetProvider()
        let extraSpins = reduceMotion ? 1 : randomExtraSpinsProvider()

        balance -= activeBets.total
        betAmountText = ""
        isSpinning = true

        wheelDegree = RouletteWheel.targetStopDegree(
            from: wheelDegree,
            forPocketIndex: targetPocket,
            extraFullSpins: extraSpins,
            offsetFraction: offsetFraction
        )

        spinTask?.cancel()

        if settleImmediately {
            settleSpin(pocketIndex: RouletteWheel.pocketIndex(forDegree: wheelDegree), activeBets: activeBets)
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
            let resolvedPocket = RouletteWheel.pocketIndex(forDegree: self.wheelDegree)
            self.settleSpin(pocketIndex: resolvedPocket, activeBets: activeBets)
        }
    }

    func restart() {
        spinTask?.cancel()
        spinTask = nil
        balance = Self.initialBalance
        bets = RouletteBets()
        betAmountText = ""
        isBankrupt = false
        isBankruptModalPresented = false
        betHistory = []
        lastSpin = nil
        wheelDegree = 0.0
        isSpinning = false
    }

    private func settleSpin(pocketIndex: Int, activeBets: RouletteBets) {
        let landedColor = RouletteWheel.color(forPocketIndex: pocketIndex)
        let grossPayout = activeBets.grossPayout(for: landedColor)
        let record = BetRecord(
            landedPocket: pocketIndex,
            landedColor: landedColor,
            totalWagered: activeBets.total,
            grossPayout: grossPayout
        )

        balance += grossPayout
        betHistory.append(record)
        lastSpin = record
        isSpinning = false

        if balance <= 0 {
            balance = 0
            isBankrupt = true
            isBankruptModalPresented = true
        }
    }
}
