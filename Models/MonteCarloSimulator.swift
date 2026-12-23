import Foundation

struct SimulationPoint: Equatable, Sendable {
    let step: Int
    let actualBankroll: Double
    let expectedBankroll: Double
}

enum RouletteStrategy: String, CaseIterable, Identifiable, Equatable, Sendable {
    case flat
    case martingale

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .flat:
            return "Flat Bet"
        case .martingale:
            return "Martingale 2x"
        }
    }

    var shortDescription: String {
        switch self {
        case .flat:
            return "Wagers the same base stake on every spin."
        case .martingale:
            return "Doubles the wager after every loss (up to the table limit) and resets after a win."
        }
    }
}

struct RouletteSimulationConfig: Equatable, Sendable {
    let variant: RouletteVariant
    let strategy: RouletteStrategy
    let betColor: RouletteColor
    let startingBankroll: Double
    let baseStake: Double
    let tableLimit: Double
    let spinCount: Int

    static let spinCountOptions: [Int] = [10, 100, 1000]
    static let bankrollOptions: [Double] = [100, 500, 1000]
    static let baseStakeOptions: [Double] = [5, 10, 25]
    static let tableLimitOptions: [Double] = [200, 500, 1000]
}

struct RouletteSimulationResult: Equatable, Sendable {
    let config: RouletteSimulationConfig
    let points: [SimulationPoint]
    let completedSpins: Int
    let finalBankroll: Double
    let expectedFinalBankroll: Double
    let totalWagered: Double
    let peakBankroll: Double
    let lowestBankroll: Double
    let maxDrawdown: Double
    let maxDrawdownPercent: Double
    let wins: Int
    let losses: Int
    let longestLossStreak: Int
    let largestWagerPlaced: Double
    let tableLimitHits: Int
    let wentBankrupt: Bool

    var netProfit: Double {
        finalBankroll - config.startingBankroll
    }

    var expectedNetProfit: Double {
        expectedFinalBankroll - config.startingBankroll
    }
}

enum RouletteSimulator {
    static func run(
        config: RouletteSimulationConfig,
        randomPocketProvider: (Int) -> Int = { pocketCount in Int.random(in: 0..<pocketCount) }
    ) -> RouletteSimulationResult {
        let starting = max(0.0, config.startingBankroll)
        let baseStake = max(1.0, config.baseStake)
        let tableLimit = max(baseStake, config.tableLimit)
        let totalSpins = max(1, config.spinCount)
        let edgeRate = config.variant.houseEdgePercent / 100.0
        let winNetMultiplier = config.betColor.netProfitMultiplier(for: config.variant)

        var bankroll = starting
        var expectedBankroll = starting
        var desiredStake = baseStake

        var points: [SimulationPoint] = [
            SimulationPoint(step: 0, actualBankroll: starting, expectedBankroll: starting)
        ]
        points.reserveCapacity(totalSpins + 1)

        var completedSpins = 0
        var totalWagered = 0.0
        var peakBankroll = starting
        var lowestBankroll = starting
        var maxDrawdown = 0.0
        var maxDrawdownPercent = 0.0
        var wins = 0
        var losses = 0
        var currentLossStreak = 0
        var longestLossStreak = 0
        var largestWagerPlaced = 0.0
        var tableLimitHits = 0
        var wentBankrupt = bankroll < 1.0

        if !wentBankrupt {
            for spin in 1...totalSpins {
                guard bankroll >= 1.0 else {
                    wentBankrupt = true
                    break
                }

                let cappedByLimit: Double
                if config.strategy == .martingale && desiredStake > tableLimit {
                    tableLimitHits += 1
                    cappedByLimit = tableLimit
                } else {
                    cappedByLimit = min(desiredStake, tableLimit)
                }

                let wager = min(cappedByLimit, bankroll)
                guard wager > 0 else {
                    wentBankrupt = true
                    break
                }

                completedSpins = spin
                totalWagered += wager
                largestWagerPlaced = max(largestWagerPlaced, wager)
                expectedBankroll -= wager * edgeRate

                let pocketIndex = randomPocketProvider(config.variant.pocketCount)
                let landedPocket = config.variant.pocket(at: pocketIndex)

                if landedPocket.color == config.betColor {
                    bankroll += wager * winNetMultiplier
                    wins += 1
                    currentLossStreak = 0
                    desiredStake = baseStake
                } else {
                    bankroll -= wager
                    losses += 1
                    currentLossStreak += 1
                    longestLossStreak = max(longestLossStreak, currentLossStreak)
                    if config.strategy == .martingale {
                        desiredStake *= 2.0
                    }
                }

                if bankroll < 0.005 {
                    bankroll = 0.0
                }

                peakBankroll = max(peakBankroll, bankroll)
                lowestBankroll = min(lowestBankroll, bankroll)
                let drawdown = peakBankroll - bankroll
                if drawdown > maxDrawdown {
                    maxDrawdown = drawdown
                }
                if peakBankroll > 0 {
                    let drawdownPct = (drawdown / peakBankroll) * 100.0
                    if drawdownPct > maxDrawdownPercent {
                        maxDrawdownPercent = drawdownPct
                    }
                }

                points.append(
                    SimulationPoint(
                        step: spin,
                        actualBankroll: bankroll,
                        expectedBankroll: expectedBankroll
                    )
                )

                if bankroll < 1.0 {
                    wentBankrupt = true
                    break
                }
            }
        }

        return RouletteSimulationResult(
            config: config,
            points: points,
            completedSpins: completedSpins,
            finalBankroll: bankroll,
            expectedFinalBankroll: expectedBankroll,
            totalWagered: totalWagered,
            peakBankroll: peakBankroll,
            lowestBankroll: lowestBankroll,
            maxDrawdown: maxDrawdown,
            maxDrawdownPercent: maxDrawdownPercent,
            wins: wins,
            losses: losses,
            longestLossStreak: longestLossStreak,
            largestWagerPlaced: largestWagerPlaced,
            tableLimitHits: tableLimitHits,
            wentBankrupt: wentBankrupt
        )
    }
}

enum ValueBetSizingMode: String, CaseIterable, Identifiable, Equatable, Sendable {
    case fixedStake
    case halfKelly
    case fullKelly

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .fixedStake:
            return "Fixed Stake"
        case .halfKelly:
            return "Half Kelly"
        case .fullKelly:
            return "Full Kelly"
        }
    }
}

struct ValueBetSimulationConfig: Equatable, Sendable {
    let startingBankroll: Double
    let decimalOdds: Double
    let winProbabilityPercent: Double
    let fixedStake: Double
    let sizingMode: ValueBetSizingMode
    let betCount: Int

    static let betCountOptions: [Int] = [200, 500]
}

struct ValueBetSimulationResult: Equatable, Sendable {
    let config: ValueBetSimulationConfig
    let points: [SimulationPoint]
    let completedBets: Int
    let finalBankroll: Double
    let expectedFinalBankroll: Double
    let totalWagered: Double
    let peakBankroll: Double
    let lowestBankroll: Double
    let maxDrawdown: Double
    let maxDrawdownPercent: Double
    let wins: Int
    let losses: Int
    let longestLossStreak: Int
    let wentBankrupt: Bool
    let skippedDueToNoEdge: Bool

    var netProfit: Double {
        finalBankroll - config.startingBankroll
    }
}

enum ValueBetSimulator {
    static func run(
        config: ValueBetSimulationConfig,
        randomUnitProvider: () -> Double = { Double.random(in: 0.0..<1.0) }
    ) -> ValueBetSimulationResult {
        let starting = max(0.0, config.startingBankroll)
        let odds = max(1.01, config.decimalOdds)
        let winProb = min(max(config.winProbabilityPercent / 100.0, 0.0), 1.0)
        let loseProb = 1.0 - winProb
        let netMultiplier = odds - 1.0
        let evRate = (winProb * netMultiplier) - loseProb
        let fullKellyFraction = min(max(((netMultiplier * winProb) - loseProb) / netMultiplier, 0.0), 1.0)
        let totalBets = max(1, config.betCount)

        if (config.sizingMode == .halfKelly || config.sizingMode == .fullKelly) && fullKellyFraction <= 0.0001 {
            let flatPoints = [
                SimulationPoint(step: 0, actualBankroll: starting, expectedBankroll: starting),
                SimulationPoint(step: totalBets, actualBankroll: starting, expectedBankroll: starting)
            ]
            return ValueBetSimulationResult(
                config: config,
                points: flatPoints,
                completedBets: 0,
                finalBankroll: starting,
                expectedFinalBankroll: starting,
                totalWagered: 0.0,
                peakBankroll: starting,
                lowestBankroll: starting,
                maxDrawdown: 0.0,
                maxDrawdownPercent: 0.0,
                wins: 0,
                losses: 0,
                longestLossStreak: 0,
                wentBankrupt: false,
                skippedDueToNoEdge: true
            )
        }

        var bankroll = starting
        var expectedBankroll = starting
        var points: [SimulationPoint] = [
            SimulationPoint(step: 0, actualBankroll: starting, expectedBankroll: starting)
        ]
        points.reserveCapacity(totalBets + 1)

        var completedBets = 0
        var totalWagered = 0.0
        var peakBankroll = starting
        var lowestBankroll = starting
        var maxDrawdown = 0.0
        var maxDrawdownPercent = 0.0
        var wins = 0
        var losses = 0
        var currentLossStreak = 0
        var longestLossStreak = 0
        var wentBankrupt = bankroll < 0.01

        if !wentBankrupt {
            for bet in 1...totalBets {
                guard bankroll >= 0.01 else {
                    wentBankrupt = true
                    break
                }

                let desiredWager: Double
                switch config.sizingMode {
                case .fixedStake:
                    desiredWager = max(0.01, config.fixedStake)
                case .halfKelly:
                    desiredWager = bankroll * (fullKellyFraction * 0.5)
                case .fullKelly:
                    desiredWager = bankroll * fullKellyFraction
                }

                let wager = min(desiredWager, bankroll)
                guard wager >= 0.01 else {
                    wentBankrupt = true
                    break
                }

                completedBets = bet
                totalWagered += wager

                let expectedWager: Double
                switch config.sizingMode {
                case .fixedStake:
                    expectedWager = min(max(0.01, config.fixedStake), max(expectedBankroll, 0.0))
                case .halfKelly:
                    expectedWager = max(expectedBankroll, 0.0) * (fullKellyFraction * 0.5)
                case .fullKelly:
                    expectedWager = max(expectedBankroll, 0.0) * fullKellyFraction
                }
                expectedBankroll += expectedWager * evRate

                let roll = randomUnitProvider()
                if roll < winProb {
                    bankroll += wager * netMultiplier
                    wins += 1
                    currentLossStreak = 0
                } else {
                    bankroll -= wager
                    losses += 1
                    currentLossStreak += 1
                    longestLossStreak = max(longestLossStreak, currentLossStreak)
                }

                if bankroll < 0.005 {
                    bankroll = 0.0
                }

                peakBankroll = max(peakBankroll, bankroll)
                lowestBankroll = min(lowestBankroll, bankroll)
                let drawdown = peakBankroll - bankroll
                if drawdown > maxDrawdown {
                    maxDrawdown = drawdown
                }
                if peakBankroll > 0 {
                    let drawdownPct = (drawdown / peakBankroll) * 100.0
                    if drawdownPct > maxDrawdownPercent {
                        maxDrawdownPercent = drawdownPct
                    }
                }

                points.append(
                    SimulationPoint(
                        step: bet,
                        actualBankroll: bankroll,
                        expectedBankroll: expectedBankroll
                    )
                )

                if bankroll < 0.01 {
                    wentBankrupt = true
                    break
                }
            }
        }

        return ValueBetSimulationResult(
            config: config,
            points: points,
            completedBets: completedBets,
            finalBankroll: bankroll,
            expectedFinalBankroll: expectedBankroll,
            totalWagered: totalWagered,
            peakBankroll: peakBankroll,
            lowestBankroll: lowestBankroll,
            maxDrawdown: maxDrawdown,
            maxDrawdownPercent: maxDrawdownPercent,
            wins: wins,
            losses: losses,
            longestLossStreak: longestLossStreak,
            wentBankrupt: wentBankrupt,
            skippedDueToNoEdge: false
        )
    }
}

struct GamblersFallacyNotice: Equatable, Sendable {
    let streak: ColorStreak
    let variant: RouletteVariant

    var headline: String {
        "\(streak.length) \(streak.color.displayName) in a row: Independence check"
    }

    var explanation: String {
        let total = variant.pocketCount
        let rbCount = variant.redBlackPocketCountEach
        let rbPct = AppTheme.formatPercent((Double(rbCount) / Double(total)) * 100.0)
        let greenCount = variant.greenPocketCount
        let greenPct = AppTheme.formatPercent((Double(greenCount) / Double(total)) * 100.0)

        if streak.color == .green {
            return "Past spins do not change the wheel. On \(variant.displayName), Green is still \(greenCount)/\(total) (\(greenPct)) and Red or Black is still \(rbCount)/\(total) (\(rbPct)) on the next spin."
        }
        let opposite = streak.color == .red ? "Black" : "Red"
        return "Past spins have no memory. On \(variant.displayName), \(opposite) is still \(rbCount)/\(total) (\(rbPct)) and \(streak.color.displayName) is still \(rbCount)/\(total) (\(rbPct)) on the next spin."
    }
}
