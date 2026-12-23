import Foundation
import SwiftUI

private struct TestRunner {
    private(set) var passed = 0
    private(set) var failed = 0

    mutating func run(_ name: String, _ body: () throws -> Void) {
        do {
            try body()
            passed += 1
            print("PASS: \(name)")
        } catch {
            failed += 1
            print("FAIL: \(name) -> \(error)")
        }
    }

    @MainActor
    mutating func runMainActor(_ name: String, _ body: @MainActor () throws -> Void) {
        do {
            try body()
            passed += 1
            print("PASS: \(name)")
        } catch {
            failed += 1
            print("FAIL: \(name) -> \(error)")
        }
    }
}

private struct AssertionFailure: Error, CustomStringConvertible {
    let description: String
}

private func expect(_ condition: Bool, _ message: String, line: Int = #line) throws {
    if !condition {
        throw AssertionFailure(description: "Line \(line): \(message)")
    }
}

private func expectEqual<T: Equatable>(_ actual: T, _ expected: T, _ message: String = "", line: Int = #line) throws {
    if actual != expected {
        let suffix = message.isEmpty ? "" : " (\(message))"
        throw AssertionFailure(description: "Line \(line): expected \(expected), got \(actual)\(suffix)")
    }
}

private func expectApprox(_ actual: Double, _ expected: Double, tolerance: Double = 0.01, _ message: String = "", line: Int = #line) throws {
    if abs(actual - expected) > tolerance {
        let suffix = message.isEmpty ? "" : " (\(message))"
        throw AssertionFailure(description: "Line \(line): expected \(expected) +/- \(tolerance), got \(actual)\(suffix)")
    }
}

@main
struct AppTestsMain {
    @MainActor
    static func main() {
        var runner = TestRunner()

        // MARK: - AppTheme formatting

        runner.run("AppTheme formats currency and percentages consistently") {
            try expectEqual(AppTheme.formatCurrency(12.5, signed: true), "+$12.50")
            try expectEqual(AppTheme.formatCurrency(-5.0, signed: true), "-$5.00")
            try expectEqual(AppTheme.formatCurrency(-0.001, signed: true), "$0.00")
            try expectEqual(AppTheme.formatCurrency(1161.49), "$1,161.49")
            try expectEqual(AppTheme.formatWholeCurrency(100, signed: true), "+$100")
            try expectEqual(AppTheme.formatWholeCurrency(1000), "$1,000")
            try expectEqual(AppTheme.formatWholeCurrency(-20, signed: true), "-$20")
            try expectEqual(AppTheme.formatWholeCurrency(0, signed: true), "$0")
            try expectEqual(AppTheme.formatWholeNumber(1000), "1,000")
            try expectEqual(AppTheme.formatPercent(5.556, decimals: 1, signed: true), "+5.6%")
            try expectEqual(AppTheme.formatPercent(-2.63, decimals: 1, signed: true), "-2.6%")
            try expectEqual(AppTheme.formatPercent(-0.01, decimals: 1, signed: true), "0.0%")
        }

        // MARK: - ValueBetCalculator

        runner.run("ValueBetCalculator computes positive, negative, and fair EV accurately") {
            guard case .calculated(let positive) = ValueBetCalculator.evaluate(
                stakeText: "100",
                oddsText: "2.25",
                probabilityText: "50"
            ) else {
                throw AssertionFailure(description: "Expected calculated positive EV result")
            }
            try expectApprox(positive.expectedValue, 12.50)
            try expectApprox(positive.impliedProbabilityPercent, 44.44)
            try expectApprox(positive.edgePercent, 5.56)
            try expectApprox(positive.roiPercent, 12.50)
            try expect(positive.isPositiveValue, "Expected positive value flag")
            try expect(!positive.isNegativeValue, "Did not expect negative value flag")

            guard case .calculated(let negative) = ValueBetCalculator.evaluate(
                stakeText: "100",
                oddsText: "1,90",
                probabilityText: "50"
            ) else {
                throw AssertionFailure(description: "Expected calculated negative EV result with comma decimal")
            }
            try expectApprox(negative.expectedValue, -5.00)
            try expectApprox(negative.impliedProbabilityPercent, 52.63)
            try expectApprox(negative.edgePercent, -2.63)
            try expectApprox(negative.roiPercent, -5.00)
            try expect(negative.isNegativeValue, "Expected negative value flag")

            guard case .calculated(let fair) = ValueBetCalculator.evaluate(
                stakeText: "100",
                oddsText: "2.00",
                probabilityText: "50"
            ) else {
                throw AssertionFailure(description: "Expected calculated fair result")
            }
            try expectApprox(fair.expectedValue, 0.0)
            try expect(!fair.isPositiveValue && !fair.isNegativeValue, "Expected fair odds neutral flags")
        }

        runner.run("ValueBetCalculator validates incomplete and invalid inputs") {
            try expectEqual(
                ValueBetCalculator.evaluate(stakeText: "100", oddsText: "", probabilityText: "50"),
                .incomplete
            )
            try expectEqual(
                ValueBetCalculator.evaluate(stakeText: "0", oddsText: "1.0", probabilityText: "105"),
                .invalid([.invalidStake, .invalidOdds(.decimal), .invalidProbability])
            )
            try expectEqual(
                ValueBetCalculator.evaluate(stakeText: "100", oddsText: "+50", probabilityText: "50", oddsFormat: .american),
                .invalid([.invalidOdds(.american)])
            )
            try expectEqual(
                ValueBetCalculator.evaluate(stakeText: "-10", oddsText: "2.0", probabilityText: "-1"),
                .invalid([.invalidStake, .invalidProbability])
            )
            try expectEqual(
                ValueBetCalculator.evaluate(stakeText: "abc", oddsText: "2.0", probabilityText: "50"),
                .invalid([.invalidStake])
            )
        }

        runner.runMainActor("ValueBetViewModel applies presets and resets cleanly") {
            let vm = ValueBetViewModel()
            try expect(!vm.hasAnyInput, "Expected clean initial state")
            try expectEqual(vm.presets.count, 4)

            for preset in vm.presets {
                vm.applyPreset(preset)
                try expect(vm.isPresetActive(preset), "Preset \(preset.id) should be active")
                guard case .calculated = vm.evaluation else {
                    throw AssertionFailure(description: "Preset \(preset.id) must calculate cleanly")
                }
            }

            vm.reset()
            try expect(!vm.hasAnyInput, "Expected inputs cleared after reset")
            try expectEqual(vm.expectedValue, 0.0)
        }

        // MARK: - OddsFormat, KellyCriterion, and VigCalculator

        runner.run("OddsFormat converts accurately between Decimal, American, and Fractional") {
            try expectApprox(OddsFormat.decimal.parseToDecimalOdds("1,90") ?? 0, 1.90, tolerance: 0.0001)
            try expectApprox(OddsFormat.american.parseToDecimalOdds("+125") ?? 0, 2.25, tolerance: 0.0001)
            try expectApprox(OddsFormat.american.parseToDecimalOdds("-110") ?? 0, 1.9091, tolerance: 0.001)
            try expectApprox(OddsFormat.american.parseToDecimalOdds("-200") ?? 0, 1.50, tolerance: 0.0001)
            try expectApprox(OddsFormat.american.parseToDecimalOdds("+100") ?? 0, 2.00, tolerance: 0.0001)
            try expectApprox(OddsFormat.american.parseToDecimalOdds("-100") ?? 0, 2.00, tolerance: 0.0001)
            try expectEqual(OddsFormat.american.parseToDecimalOdds("0"), nil)
            try expectEqual(OddsFormat.american.parseToDecimalOdds("-99"), nil)
            try expectEqual(OddsFormat.american.parseToDecimalOdds("50"), nil)

            try expectApprox(OddsFormat.fractional.parseToDecimalOdds("9/10") ?? 0, 1.90, tolerance: 0.0001)
            try expectApprox(OddsFormat.fractional.parseToDecimalOdds("5/4") ?? 0, 2.25, tolerance: 0.0001)
            try expectApprox(OddsFormat.fractional.parseToDecimalOdds("1/1") ?? 0, 2.00, tolerance: 0.0001)
            try expectEqual(OddsFormat.fractional.parseToDecimalOdds("5/0"), nil)
            try expectEqual(OddsFormat.fractional.parseToDecimalOdds("0/5"), nil)
            try expectEqual(OddsFormat.fractional.parseToDecimalOdds("2.5"), nil)

            try expectEqual(OddsFormat.american.format(decimalOdds: 2.25), "+125")
            try expectEqual(OddsFormat.american.format(decimalOdds: 1.90), "-111")
            try expectEqual(OddsFormat.american.format(decimalOdds: 1.50), "-200")
            try expectEqual(OddsFormat.fractional.format(decimalOdds: 2.25), "5/4")
            try expectEqual(OddsFormat.fractional.format(decimalOdds: 1.90), "9/10")
            try expectEqual(OddsFormat.fractional.format(decimalOdds: 1.9091), "10/11")

            guard case .calculated(let decRes) = ValueBetCalculator.evaluate(stakeText: "100", oddsText: "2.25", probabilityText: "50", oddsFormat: .decimal),
                  case .calculated(let amRes) = ValueBetCalculator.evaluate(stakeText: "100", oddsText: "+125", probabilityText: "50", oddsFormat: .american),
                  case .calculated(let frRes) = ValueBetCalculator.evaluate(stakeText: "100", oddsText: "5/4", probabilityText: "50", oddsFormat: .fractional) else {
                throw AssertionFailure(description: "Expected identical EV calculation across all three odds formats")
            }
            try expectApprox(decRes.expectedValue, 12.50)
            try expectApprox(amRes.expectedValue, 12.50)
            try expectApprox(frRes.expectedValue, 12.50)
        }

        runner.run("KellyCalculator computes fractions, stakes, and over-betting risk tiers") {
            let positiveBet = ValueBetCalculator.evaluate(stakeText: "40", oddsText: "2.25", probabilityText: "50")
            try expectEqual(KellyCalculator.evaluate(bankrollText: "", betEvaluation: positiveBet), .empty)
            try expectEqual(KellyCalculator.evaluate(bankrollText: "0", betEvaluation: positiveBet), .invalidBankroll)
            try expectEqual(KellyCalculator.evaluate(bankrollText: "1000", betEvaluation: .incomplete), .waitingForBet)

            guard case .calculated(let conservative) = KellyCalculator.evaluate(bankrollText: "1000", betEvaluation: positiveBet) else {
                throw AssertionFailure(description: "Expected calculated Kelly result")
            }
            try expectApprox(conservative.fullKellyFraction, 0.10, tolerance: 0.0001)
            try expectApprox(conservative.fullKellyStake, 100.0)
            try expectApprox(conservative.halfKellyStake, 50.0)
            try expectApprox(conservative.quarterKellyStake, 25.0)
            try expectEqual(conservative.riskLevel, .conservative)

            let aggressiveBet = ValueBetCalculator.evaluate(stakeText: "80", oddsText: "2.25", probabilityText: "50")
            guard case .calculated(let aggressive) = KellyCalculator.evaluate(bankrollText: "1000", betEvaluation: aggressiveBet) else {
                throw AssertionFailure(description: "Expected aggressive Kelly result")
            }
            try expectEqual(aggressive.riskLevel, .optimalToAggressive)

            let overBet = ValueBetCalculator.evaluate(stakeText: "150", oddsText: "2.25", probabilityText: "50")
            guard case .calculated(let over) = KellyCalculator.evaluate(bankrollText: "1000", betEvaluation: overBet) else {
                throw AssertionFailure(description: "Expected over-betting Kelly result")
            }
            try expectEqual(over.riskLevel, .overBetting)

            let ruinBet = ValueBetCalculator.evaluate(stakeText: "250", oddsText: "2.25", probabilityText: "50")
            guard case .calculated(let ruin) = KellyCalculator.evaluate(bankrollText: "1000", betEvaluation: ruinBet) else {
                throw AssertionFailure(description: "Expected severe ruin risk Kelly result")
            }
            try expectEqual(ruin.riskLevel, .severeRuinRisk)

            let negativeBet = ValueBetCalculator.evaluate(stakeText: "50", oddsText: "1.90", probabilityText: "50")
            guard case .calculated(let noEdge) = KellyCalculator.evaluate(bankrollText: "1000", betEvaluation: negativeBet) else {
                throw AssertionFailure(description: "Expected no-edge Kelly result")
            }
            try expectEqual(noEdge.fullKellyFraction, 0.0)
            try expectEqual(noEdge.fullKellyStake, 0.0)
            try expectEqual(noEdge.riskLevel, .noEdge)
        }

        runner.run("VigCalculator computes 2-way, 3-way, American, and arbitrage markets accurately") {
            guard case .calculated(let even190) = VigCalculator.evaluate(
                marketType: .twoWay,
                oddsInputs: ["1.90", "1.90"],
                oddsFormat: .decimal
            ) else {
                throw AssertionFailure(description: "Expected calculated 2-way 1.90 vig result")
            }
            try expectApprox(even190.totalImpliedPercent, 105.26, tolerance: 0.02)
            try expectApprox(even190.overroundPercent, 5.26, tolerance: 0.02)
            try expectApprox(even190.bookmakerHoldPercent, 5.00, tolerance: 0.02)
            try expectApprox(even190.outcomes[0].fairProbabilityPercent, 50.0, tolerance: 0.01)
            try expectApprox(even190.outcomes[0].fairDecimalOdds, 2.00, tolerance: 0.01)

            guard case .calculated(let std110) = VigCalculator.evaluate(
                marketType: .twoWay,
                oddsInputs: ["-110", "-110"],
                oddsFormat: .american
            ) else {
                throw AssertionFailure(description: "Expected calculated American -110 vig result")
            }
            try expectApprox(std110.overroundPercent, 4.76, tolerance: 0.02)
            try expectApprox(std110.bookmakerHoldPercent, 4.55, tolerance: 0.02)

            guard case .calculated(let soccer) = VigCalculator.evaluate(
                marketType: .threeWay,
                oddsInputs: ["2.10", "3.40", "3.60"],
                oddsFormat: .decimal
            ) else {
                throw AssertionFailure(description: "Expected calculated 3-way soccer vig result")
            }
            try expectEqual(soccer.outcomes.count, 3)
            let fairSum = soccer.outcomes.map(\.fairProbabilityPercent).reduce(0.0, +)
            try expectApprox(fairSum, 100.0, tolerance: 0.001)
            try expectApprox(soccer.overroundPercent, 4.81, tolerance: 0.02)

            guard case .calculated(let arb) = VigCalculator.evaluate(
                marketType: .twoWay,
                oddsInputs: ["2.10", "2.10"],
                oddsFormat: .decimal
            ) else {
                throw AssertionFailure(description: "Expected calculated arbitrage result")
            }
            try expect(arb.isArbitrage, "2.10 / 2.10 should flag arbitrage")
            try expectEqual(
                VigCalculator.evaluate(marketType: .twoWay, oddsInputs: ["1.90", ""], oddsFormat: .decimal),
                .incomplete
            )
        }

        runner.runMainActor("ValueBetViewModel converts odds formats, applies Kelly stakes, and bridges Vig to EV") {
            let vm = ValueBetViewModel()
            vm.applyPreset(ValueBetPreset.defaults[1]) // +EV Underdog: $100, 2.25, 50%
            vm.bankroll = "1000"
            vm.setOddsFormat(.american)
            try expectEqual(vm.odds, "+125")
            vm.setOddsFormat(.fractional)
            try expectEqual(vm.odds, "5/4")

            if case .calculated(let kelly) = vm.kellyEvaluation {
                vm.applyKellyStake(kelly.halfKellyStake)
                try expectEqual(vm.stake, "50")
            } else {
                throw AssertionFailure(description: "Expected Kelly evaluation on view model")
            }

            vm.setOddsFormat(.decimal)
            vm.activeTool = .bookmakerVig
            vm.applyVigPreset(VigPreset.defaults[0]) // Even 1.90 / 1.90
            try expect(vm.isVigPresetActive(VigPreset.defaults[0]), "Vig preset should show active")
            if case .calculated(let vig) = vm.vigEvaluation {
                vm.sendVigOutcomeToEVCalculator(vig.outcomes[0])
                try expectEqual(vm.activeTool, .evAndKelly)
                try expectEqual(vm.odds, "1.90")
                try expectEqual(vm.probability, "50.0")
            } else {
                throw AssertionFailure(description: "Expected Vig evaluation on view model")
            }
        }

        // MARK: - RouletteModels & Wheel Variants

        runner.run("RouletteVariant pocket layouts, counts, and house edges are exact") {
            let mini = RouletteVariant.mini19
            try expectEqual(mini.pocketCount, 19)
            try expectEqual(mini.pockets.filter { $0.color == .green }.count, 1)
            try expectEqual(mini.pockets.filter { $0.color == .red }.count, 9)
            try expectEqual(mini.pockets.filter { $0.color == .black }.count, 9)
            try expectEqual(mini.greenGrossPayoutMultiplier, 18)
            try expectApprox(mini.houseEdgePercent, 100.0 / 19.0, tolerance: 0.0001)
            try expectEqual(Set(mini.pockets.map(\.label)).count, 19)

            let euro = RouletteVariant.european37
            try expectEqual(euro.pocketCount, 37)
            try expectEqual(euro.pockets.filter { $0.color == .green }.count, 1)
            try expectEqual(euro.pockets.filter { $0.color == .red }.count, 18)
            try expectEqual(euro.pockets.filter { $0.color == .black }.count, 18)
            try expectEqual(euro.greenGrossPayoutMultiplier, 36)
            try expectApprox(euro.houseEdgePercent, 100.0 / 37.0, tolerance: 0.0001)
            try expectEqual(Set(euro.pockets.map(\.label)).count, 37)
            try expectEqual(euro.pocket(at: 0).label, "0")

            let us = RouletteVariant.american38
            try expectEqual(us.pocketCount, 38)
            try expectEqual(us.pockets.filter { $0.color == .green }.count, 2)
            try expectEqual(us.pockets.filter { $0.color == .red }.count, 18)
            try expectEqual(us.pockets.filter { $0.color == .black }.count, 18)
            try expectEqual(us.greenGrossPayoutMultiplier, 18)
            try expectApprox(us.houseEdgePercent, 200.0 / 38.0, tolerance: 0.0001)
            try expectEqual(Set(us.pockets.map(\.label)).count, 38)
            try expectEqual(us.pocket(at: 0).label, "0")
            try expectEqual(us.pocket(at: 19).label, "00")
            try expectEqual(us.pocket(at: 19).color, .green)
        }

        runner.run("RouletteWheel stop-angle mapping round-trips across all three variants") {
            let startingDegrees = [0.0, 42.5, 359.9, 1432.8]
            let offsets = [0.15, 0.5, 0.85]
            for variant in RouletteVariant.allCases {
                for start in startingDegrees {
                    for pocket in 0..<variant.pocketCount {
                        for offset in offsets {
                            let stop = RouletteWheel.targetStopDegree(
                                from: start,
                                forPocketIndex: pocket,
                                variant: variant,
                                extraFullSpins: 5,
                                offsetFraction: offset
                            )
                            try expect(stop > start + 360.0, "Wheel must spin forward by more than one full turn")
                            let resolved = RouletteWheel.pocketIndex(forDegree: stop, variant: variant)
                            try expectEqual(resolved, pocket, "variant=\(variant.rawValue) start=\(start) offset=\(offset)")
                        }
                    }
                }
            }
        }

        runner.run("RouletteBets expected value matches exact house edge across variants") {
            let miniBet = RouletteBets(red: 20, black: 10, green: 8)
            try expectApprox(miniBet.expectedValue(for: .mini19), -38.0 / 19.0, tolerance: 0.0001)
            try expectEqual(miniBet.grossPayout(for: .red, variant: .mini19), 40)
            try expectEqual(miniBet.grossPayout(for: .green, variant: .mini19), 144)

            let euroBet = RouletteBets(red: 17, black: 10, green: 10)
            try expectApprox(euroBet.expectedValue(for: .european37), -37.0 / 37.0, tolerance: 0.0001)
            try expectEqual(euroBet.grossPayout(for: .green, variant: .european37), 360)

            let usBet = RouletteBets(red: 19, black: 10, green: 9)
            try expectApprox(usBet.expectedValue(for: .american38), -38.0 * (2.0 / 38.0), tolerance: 0.0001)
            try expectEqual(usBet.grossPayout(for: .green, variant: .american38), 162)
        }

        // MARK: - RouletteViewModel

        runner.runMainActor("RouletteViewModel handles chips, rebet, 2x, variants, debrief stats, bankruptcy, and restart") {
            var nextPocket = 1 // Mini 19 pocket 1 is Red
            let vm = RouletteViewModel(
                initialBalance: 100,
                variant: .mini19,
                hapticsEnabled: false,
                randomPocketProvider: { _ in nextPocket },
                randomOffsetProvider: { 0.5 },
                randomExtraSpinsProvider: { 4 }
            )

            try expectEqual(vm.balance, 100)
            try expect(!vm.isHowToPlayPresented, "How to play should default to false in view model")
            try expect(!vm.canSpin, "Cannot spin without wagers")
            try expect(!vm.canRebet, "Cannot rebet before first spin")

            // Quick chips accumulate and clamp cleanly
            vm.addQuickChip(10)
            vm.addQuickChip(10)
            try expectEqual(vm.betAmountText, "20")
            vm.placeBet(on: .red)
            try expectEqual(vm.bets.red, 20)
            try expectEqual(vm.remainingBettableBalance, 80)

            vm.setMaxBetAmount()
            try expectEqual(vm.betAmountText, "80")
            vm.sanitizeBetAmountInput("$250abc")
            try expectEqual(vm.betAmountText, "80", "Input should strip non-digits and clamp to remaining balance")
            vm.betAmountText = ""

            // Win on Red (#1)
            nextPocket = 1
            vm.spinWheel(reduceMotion: true, settleImmediately: true)
            try expectEqual(vm.balance, 120)
            try expectEqual(vm.totalBets, 0, "Table bets should clear after settling")
            try expectEqual(vm.lastSpin?.outcome, .win)
            try expectEqual(vm.lastSpin?.netProfit, 20)
            try expect(vm.canRebet, "Should allow rebet after spin")
            try expect(vm.canDoubleBets, "Should allow doubling previous bet")

            // Rebet + add matching Black for break-even push
            vm.rebet()
            try expectEqual(vm.bets.red, 20)
            vm.addQuickChip(20)
            vm.placeBet(on: .black)
            nextPocket = 2 // Mini 19 Black
            vm.spinWheel(reduceMotion: true, settleImmediately: true)
            try expectEqual(vm.balance, 120)
            try expectEqual(vm.lastSpin?.outcome, .push)
            try expectEqual(vm.lastSpin?.netProfit, 0)

            // Double previous wager ($40 -> $80)
            vm.doubleBets()
            try expectEqual(vm.bets.red, 40)
            try expectEqual(vm.bets.black, 40)
            try expect(!vm.canDoubleBets, "Cannot double $80 when balance is $120")
            vm.clearBets()

            // Switch to European 37 and win on Green 0 (36x payout)
            vm.selectVariant(.european37)
            try expectEqual(vm.wheelDegree, 0.0, "Switching variants should reset wheel rotation")
            vm.addQuickChip(10)
            vm.placeBet(on: .green)
            nextPocket = 0
            vm.spinWheel(reduceMotion: true, settleImmediately: true)
            try expectEqual(vm.balance, 470) // 120 - 10 + 360
            try expectEqual(vm.lastSpin?.landedPocketLabel, "0")
            try expectEqual(vm.lastSpin?.netProfit, 350)

            // Switch to American 38 and land on 00 (index 19, 18x payout)
            vm.selectVariant(.american38)
            vm.addQuickChip(10)
            vm.placeBet(on: .green)
            nextPocket = 19
            vm.spinWheel(reduceMotion: true, settleImmediately: true)
            try expectEqual(vm.balance, 640) // 470 - 10 + 180
            try expectEqual(vm.lastSpin?.landedPocketLabel, "00")
            try expectEqual(vm.lastSpin?.landedColor, .green)

            // Verify Session Debrief stats across mixed variants
            let stats = vm.sessionStats
            try expectEqual(stats.totalSpins, 4)
            try expectEqual(stats.totalWagered, 80) // 20 + 40 + 10 + 10
            try expectEqual(stats.actualNetProfit, 540) // 640 - 100
            try expectEqual(stats.winCount, 3)
            try expectEqual(stats.pushCount, 1)
            try expectEqual(stats.lossCount, 0)
            let expectedEVSum = (-20.0 / 19.0) + (-40.0 / 19.0) + (-10.0 / 37.0) + (-10.0 * 2.0 / 38.0)
            try expectApprox(stats.expectedNetProfit, expectedEVSum, tolerance: 0.001)
            try expectEqual(stats.longestColorStreak, ColorStreak(color: .green, length: 2))
            try expectEqual(stats.currentColorStreak, ColorStreak(color: .green, length: 2))

            // Go bankrupt
            vm.setMaxBetAmount()
            vm.placeBet(on: .red)
            nextPocket = 1 // American pocket 1 is Black 28
            vm.spinWheel(reduceMotion: true, settleImmediately: true)
            try expectEqual(vm.balance, 0)
            try expect(vm.isBankrupt, "Balance of $0 should mark bankrupt")
            try expect(vm.isBankruptModalPresented, "Bankrupt modal should present on $0 balance")
            try expect(!vm.canSpin && !vm.canRebet, "Cannot spin or rebet when bankrupt")

            // Restart
            vm.restart()
            try expectEqual(vm.balance, RouletteViewModel.initialBalance)
            try expectEqual(vm.totalBets, 0)
            try expectEqual(vm.lastWageredBets, nil)
            try expect(vm.betHistory.isEmpty, "History should clear on restart")
            try expect(!vm.isBankrupt && !vm.isBankruptModalPresented, "Restart should clear bankrupt state")
        }

        // MARK: - Monte Carlo Simulator, Martingale Lab, and Gambler's Fallacy

        runner.run("RouletteSimulator tracks Flat EV, Martingale doubling, table caps, and bankruptcy") {
            var altStep = 0
            let flatConfig = RouletteSimulationConfig(
                variant: .mini19,
                strategy: .flat,
                betColor: .red,
                startingBankroll: 500,
                baseStake: 10,
                tableLimit: 500,
                spinCount: 10
            )
            let flatResult = RouletteSimulator.run(config: flatConfig) { _ in
                altStep += 1
                return altStep.isMultiple(of: 2) ? 2 : 1 // Alternating Red (#1) and Black (#2)
            }
            try expectEqual(flatResult.completedSpins, 10)
            try expectEqual(flatResult.wins, 5)
            try expectEqual(flatResult.losses, 5)
            try expectApprox(flatResult.totalWagered, 100.0)
            try expectApprox(flatResult.finalBankroll, 500.0)
            try expectApprox(flatResult.expectedFinalBankroll, 500.0 - (100.0 / 19.0), tolerance: 0.01)
            try expect(!flatResult.wentBankrupt, "Flat alternating run should not go bankrupt")

            // Martingale doubling into a table limit and ruin
            let martingaleRuinConfig = RouletteSimulationConfig(
                variant: .mini19,
                strategy: .martingale,
                betColor: .red,
                startingBankroll: 100,
                baseStake: 10,
                tableLimit: 50,
                spinCount: 20
            )
            let ruinResult = RouletteSimulator.run(config: martingaleRuinConfig) { _ in 2 } // Always Black
            try expect(ruinResult.wentBankrupt, "Consecutive losses must bankrupt Martingale")
            try expectEqual(ruinResult.completedSpins, 4) // 10 + 20 + 40 + 30 = 100
            try expectEqual(ruinResult.tableLimitHits, 1) // Spin 4 wants $80 > $50 cap
            try expectApprox(ruinResult.largestWagerPlaced, 40.0)
            try expectEqual(ruinResult.longestLossStreak, 4)
            try expectApprox(ruinResult.finalBankroll, 0.0)

            // Martingale resets stake after win
            let outcomes = [2, 2, 1, 1] // Loss (-10), Loss (-20), Win (+40), Win (+10)
            var idx = 0
            let resetConfig = RouletteSimulationConfig(
                variant: .mini19,
                strategy: .martingale,
                betColor: .red,
                startingBankroll: 500,
                baseStake: 10,
                tableLimit: 500,
                spinCount: 4
            )
            let resetResult = RouletteSimulator.run(config: resetConfig) { _ in
                let pocket = outcomes[idx]
                idx += 1
                return pocket
            }
            try expectApprox(resetResult.finalBankroll, 520.0)
            try expectApprox(resetResult.maxDrawdown, 30.0)
            try expectEqual(resetResult.longestLossStreak, 2)
        }

        runner.run("ValueBetSimulator handles Half Kelly compounding, drawdowns, and negative-EV protection") {
            let rolls = [0.8, 0.8, 0.2, 0.2] // Loss, Loss, Win, Win at 50%
            var idx = 0
            let kellyConfig = ValueBetSimulationConfig(
                startingBankroll: 1000,
                decimalOdds: 2.25,
                winProbabilityPercent: 50,
                fixedStake: 100,
                sizingMode: .halfKelly,
                betCount: 4
            )
            let kellyResult = ValueBetSimulator.run(config: kellyConfig) {
                let value = rolls[idx]
                idx += 1
                return value
            }
            try expect(!kellyResult.skippedDueToNoEdge, "Positive EV should not skip")
            try expectEqual(kellyResult.completedBets, 4)
            try expectEqual(kellyResult.wins, 2)
            try expectEqual(kellyResult.losses, 2)
            try expectEqual(kellyResult.longestLossStreak, 2)
            // Half Kelly = 5%: 1000 -> 950 -> 902.5 -> 958.90625 -> 1018.83789
            try expectApprox(kellyResult.lowestBankroll, 902.50, tolerance: 0.05)
            try expectApprox(kellyResult.maxDrawdown, 97.50, tolerance: 0.05)
            try expectApprox(kellyResult.finalBankroll, 1018.84, tolerance: 0.05)

            // Negative EV with Kelly skips all bets
            let negKellyConfig = ValueBetSimulationConfig(
                startingBankroll: 1000,
                decimalOdds: 1.90,
                winProbabilityPercent: 50,
                fixedStake: 100,
                sizingMode: .halfKelly,
                betCount: 200
            )
            let skipped = ValueBetSimulator.run(config: negKellyConfig) { 0.9 }
            try expect(skipped.skippedDueToNoEdge, "Half Kelly must skip negative-EV bets")
            try expectApprox(skipped.finalBankroll, 1000.0)
            try expectApprox(skipped.totalWagered, 0.0)

            // Negative EV fixed stake all losses goes bankrupt at bet 10
            let fixedRuinConfig = ValueBetSimulationConfig(
                startingBankroll: 1000,
                decimalOdds: 1.90,
                winProbabilityPercent: 50,
                fixedStake: 100,
                sizingMode: .fixedStake,
                betCount: 200
            )
            let fixedRuin = ValueBetSimulator.run(config: fixedRuinConfig) { 0.9 }
            try expect(fixedRuin.wentBankrupt, "10 straight $100 losses on $1000 must go bankrupt")
            try expectEqual(fixedRuin.completedBets, 10)
            try expectApprox(fixedRuin.finalBankroll, 0.0)
        }

        runner.runMainActor("Gambler's Fallacy streak notice and ViewModel simulation triggers work accurately") {
            let rouletteVM = RouletteViewModel(
                initialBalance: 100,
                variant: .mini19,
                hapticsEnabled: false,
                randomPocketProvider: { _ in 1 }, // Red
                randomOffsetProvider: { 0.5 },
                randomExtraSpinsProvider: { 4 }
            )

            for spin in 1...4 {
                rouletteVM.addQuickChip(5)
                rouletteVM.placeBet(on: .red)
                rouletteVM.spinWheel(reduceMotion: true, settleImmediately: true)
                if spin < 4 {
                    try expectEqual(rouletteVM.gamblersFallacyNotice, nil, "Notice should not fire before 4 consecutive Red/Black")
                }
            }

            guard let miniNotice = rouletteVM.gamblersFallacyNotice else {
                throw AssertionFailure(description: "Expected Gambler's Fallacy notice after 4 Reds")
            }
            try expect(miniNotice.headline.contains("4 Red"), "Headline should mention 4 Red streak")
            try expect(miniNotice.explanation.contains("9/19"), "Mini 19 notice should cite 9/19")
            try expect(miniNotice.explanation.contains("47.4%"), "Mini 19 notice should cite 47.4%")
            try expect(!miniNotice.explanation.contains("%%"), "Notice must not double-format percent sign")

            rouletteVM.selectVariant(.european37)
            guard let euroNotice = rouletteVM.gamblersFallacyNotice else {
                throw AssertionFailure(description: "Expected updated notice after switching to European 37")
            }
            try expect(euroNotice.explanation.contains("18/37"), "European 37 notice should cite 18/37")
            try expect(euroNotice.explanation.contains("48.6%"), "European 37 notice should cite 48.6%")

            rouletteVM.runSimulation()
            try expect(rouletteVM.simulationResult != nil, "Simulation result should populate")
            try expectEqual(rouletteVM.simulationRunID, 1)

            let valueVM = ValueBetViewModel(randomUnitProvider: { 0.25 })
            valueVM.applyPreset(ValueBetPreset.defaults[1]) // +EV Underdog
            valueVM.runVarianceSimulation()
            try expect(valueVM.varianceResult != nil, "Variance result should populate")
            try expectEqual(valueVM.varianceRunID, 1)
        }

        // MARK: - HomeViewModel

        runner.runMainActor("HomeViewModel slide navigation and copy checks") {
            let vm = HomeViewModel()
            try expectEqual(vm.slides.count, 7)
            try expect(vm.showsIntroHeader, "Slide 0 shows intro header")
            try expect(!vm.canGoBack, "Cannot go back on slide 0")
            try expectEqual(vm.progressText, "1 of 7")

            vm.prev()
            try expectEqual(vm.step, 0)

            for expectedStep in 1..<vm.slides.count {
                vm.next()
                try expectEqual(vm.step, expectedStep)
            }
            try expect(vm.isLastSlide, "Should be on last slide")
            vm.next()
            try expectEqual(vm.step, vm.slides.count - 1)

            vm.goTo(step: 2)
            try expectEqual(vm.step, 2)
            vm.goTo(step: -1)
            try expectEqual(vm.step, 2)
            vm.goTo(step: 99)
            try expectEqual(vm.step, 2)

            try expect(vm.slides[4].showsCalculator, "Slide index 4 should embed calculator")
            for slide in vm.slides {
                try expect(!slide.headline.contains("\u{2014}"), "Slide headline must not contain em dashes")
                try expect(!slide.chapterLabel.contains("\u{2014}"), "Slide chapter label must not contain em dashes")
                for paragraph in slide.paragraphs {
                    try expect(!paragraph.contains("\u{2014}"), "Slide copy must not contain em dashes")
                }
            }
        }

        // MARK: - Spot the Value Bet Challenge

        runner.run("ChallengeScenario defaults balance +EV and -EV traps with exact EV math") {
            let defaults = ChallengeScenario.defaults
            try expectEqual(defaults.count, 8)
            try expectEqual(defaults.filter { $0.optimalDecision == .bet }.count, 4)
            try expectEqual(defaults.filter { $0.optimalDecision == .pass }.count, 4)
            try expectEqual(AppTab.allCases.count, 4)

            let maxAvailableEV = defaults.map { max($0.expectedValue, 0.0) }.reduce(0.0, +)
            try expectApprox(maxAvailableEV, 37.00, tolerance: 0.05)

            for scenario in defaults {
                try expect(!scenario.title.contains("\u{2014}"), "Scenario title must not contain em dashes")
                try expect(!scenario.prompt.contains("\u{2014}"), "Scenario prompt must not contain em dashes")
                try expect(!scenario.explanation.contains("\u{2014}"), "Scenario explanation must not contain em dashes")
            }
        }

        runner.runMainActor("ChallengeViewModel tracks EV process, simulated luck, summary, and restart") {
            // Deterministic roll 0.99 makes every bet lose in simulation to prove process vs. luck separation
            let vm = ChallengeViewModel(randomUnitProvider: { 0.99 })
            try expectEqual(vm.progressText, "1 of 8")
            try expect(!vm.isCompleted, "Should not start completed")

            for scenario in vm.scenarios {
                vm.submit(decision: scenario.optimalDecision)
                try expect(vm.hasAnsweredCurrent, "Current answer should be recorded")
                let countBeforeDup = vm.records.count
                vm.submit(decision: .pass) // Ignored while waiting to advance
                try expectEqual(vm.records.count, countBeforeDup)
                vm.advance()
            }

            try expect(vm.isCompleted, "Challenge should complete after final scenario")
            let summary = vm.summary
            try expectEqual(summary.totalScenarios, 8)
            try expectEqual(summary.optimalDecisions, 8)
            try expectEqual(summary.betsPlaced, 4)
            try expectEqual(summary.passesMade, 4)
            try expectApprox(summary.accuracyPercent, 100.0)
            try expectApprox(summary.capturedExpectedValue, 37.00, tolerance: 0.05)
            try expectApprox(summary.maxPossibleExpectedValue, 37.00, tolerance: 0.05)
            try expectApprox(summary.simulatedNetProfit, -400.0, tolerance: 0.01) // 4 optimal bets lost to variance
            try expectEqual(summary.gradeHeadline, "Sharp EV Discipline")

            vm.restart()
            try expectEqual(vm.currentIndex, 0)
            try expect(!vm.isCompleted, "Restart should clear completed flag")
            try expect(vm.records.isEmpty, "Restart should clear recorded answers")
        }

        print("\nResults: \(runner.passed) passed, \(runner.failed) failed")
        if runner.failed > 0 {
            exit(1)
        }
    }
}
