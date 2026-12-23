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
            try expectEqual(AppTheme.formatWholeCurrency(100, signed: true), "+$100")
            try expectEqual(AppTheme.formatWholeCurrency(-20, signed: true), "-$20")
            try expectEqual(AppTheme.formatWholeCurrency(0, signed: true), "$0")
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
                .invalid([.invalidStake, .invalidOdds, .invalidProbability])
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

        // MARK: - RouletteModels & Wheel Geometry

        runner.run("RouletteWheel pocket distribution and stop-angle mapping are exact") {
            let colors = (0..<RouletteWheel.pocketCount).map { RouletteWheel.color(forPocketIndex: $0) }
            try expectEqual(colors.filter { $0 == .green }.count, 1)
            try expectEqual(colors.filter { $0 == .red }.count, 9)
            try expectEqual(colors.filter { $0 == .black }.count, 9)
            try expectEqual(RouletteWheel.color(forPocketIndex: 0), .green)

            let startingDegrees = [0.0, 42.5, 359.9, 1432.8]
            let offsets = [0.15, 0.5, 0.85]
            for start in startingDegrees {
                for pocket in 0..<RouletteWheel.pocketCount {
                    for offset in offsets {
                        let stop = RouletteWheel.targetStopDegree(
                            from: start,
                            forPocketIndex: pocket,
                            extraFullSpins: 5,
                            offsetFraction: offset
                        )
                        try expect(stop > start + 360.0, "Wheel must spin forward by more than one full turn")
                        let resolved = RouletteWheel.pocketIndex(forDegree: stop)
                        try expectEqual(resolved, pocket, "start=\(start) offset=\(offset)")
                    }
                }
            }
        }

        runner.run("RouletteBets expected value matches -1/19 house edge across all combinations") {
            var redOnly = RouletteBets()
            redOnly.add(19, to: .red)
            try expectApprox(redOnly.expectedValue, -1.0, tolerance: 0.0001)

            var greenOnly = RouletteBets()
            greenOnly.add(19, to: .green)
            try expectApprox(greenOnly.expectedValue, -1.0, tolerance: 0.0001)

            let mixed = RouletteBets(red: 20, black: 10, green: 8)
            try expectApprox(mixed.expectedValue, -38.0 / 19.0, tolerance: 0.0001)
            try expectEqual(mixed.grossPayout(for: .red), 40)
            try expectEqual(mixed.grossPayout(for: .black), 20)
            try expectEqual(mixed.grossPayout(for: .green), 144)
        }

        // MARK: - RouletteViewModel

        runner.runMainActor("RouletteViewModel handles sanitization, wins, pushes, bankruptcy, and restart") {
            var nextPocket = 1 // Red
            let vm = RouletteViewModel(
                initialBalance: 100,
                randomPocketProvider: { nextPocket },
                randomOffsetProvider: { 0.5 },
                randomExtraSpinsProvider: { 4 }
            )

            try expectEqual(vm.balance, 100)
            try expect(!vm.isHowToPlayPresented, "How to play should default to false in view model")
            try expect(!vm.canSpin, "Cannot spin without wagers")

            vm.sanitizeBetAmountInput("$250abc")
            try expectEqual(vm.betAmountText, "100", "Input should strip non-digits and clamp to balance")

            vm.sanitizeBetAmountInput("20")
            vm.placeBet(on: .red)
            try expectEqual(vm.bets.red, 20)
            try expectEqual(vm.remainingBettableBalance, 80)
            try expect(vm.canSpin, "Should be able to spin after placing a bet")

            // Win on Red (#1)
            nextPocket = 1
            vm.spinWheel(reduceMotion: true, settleImmediately: true)
            try expectEqual(vm.balance, 120)
            try expectEqual(vm.lastSpin?.outcome, .win)
            try expectEqual(vm.lastSpin?.netProfit, 20)

            // Push: $20 Red + $20 Black on Black (#2)
            vm.sanitizeBetAmountInput("20")
            vm.placeBet(on: .black)
            nextPocket = 2
            vm.spinWheel(reduceMotion: true, settleImmediately: true)
            try expectEqual(vm.balance, 120)
            try expectEqual(vm.lastSpin?.outcome, .push)
            try expectEqual(vm.lastSpin?.netProfit, 0)

            // Green win (#0)
            vm.clearBets()
            vm.sanitizeBetAmountInput("10")
            vm.placeBet(on: .green)
            nextPocket = 0
            vm.spinWheel(reduceMotion: true, settleImmediately: true)
            try expectEqual(vm.balance, 290)
            try expectEqual(vm.lastSpin?.netProfit, 170)

            // Go bankrupt
            vm.clearBets()
            vm.sanitizeBetAmountInput("290")
            vm.placeBet(on: .red)
            nextPocket = 2 // Black
            vm.spinWheel(reduceMotion: true, settleImmediately: true)
            try expectEqual(vm.balance, 0)
            try expect(vm.isBankrupt, "Balance of $0 should mark bankrupt")
            try expect(vm.isBankruptModalPresented, "Bankrupt modal should present on $0 balance")
            try expect(!vm.canSpin, "Cannot spin when bankrupt")

            // Restart
            vm.restart()
            try expectEqual(vm.balance, RouletteViewModel.initialBalance)
            try expectEqual(vm.totalBets, 0)
            try expect(vm.betHistory.isEmpty, "History should clear on restart")
            try expect(!vm.isBankrupt && !vm.isBankruptModalPresented, "Restart should clear bankrupt state")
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

            try expect(vm.slides[4].showsCalculator, "Slide index 4 should embed calculator")
            for slide in vm.slides {
                for paragraph in slide.paragraphs {
                    try expect(!paragraph.contains("\u{2014}"), "Slide copy must not contain em dashes")
                }
            }
        }

        print("\nResults: \(runner.passed) passed, \(runner.failed) failed")
        if runner.failed > 0 {
            exit(1)
        }
    }
}
