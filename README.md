# WWDC-2023 | Gambling For Living?

An interactive SwiftUI iOS and iPadOS app built to promote responsible gambling through transparent probability math.

The app helps players distinguish between games where bookmaker mispricing can theoretically create positive expected value (at the cost of skill, discipline, and high variance) and fixed-odds casino games designed to favor the house on every spin.

## Features

### 1. Guided Story (Home)
- 7-slide interactive walkthrough covering bookmaker margins (overround vs. theoretical hold), value betting, bankroll variance, and fixed casino payout tables.
- Embedded Value Bet calculator on Slide 5 and direct navigation to the Challenge and Roulette screens.

### 2. Value Bet Toolkit
- **EV & Kelly Calculator**: Supports Decimal (`1.90`), American (`-110`, `+125`), and Fractional (`9/10`, `5/4`) odds with live cross-format conversion, one-tap educational presets, Break-even %, Your Edge %, and EV ROI %.
- **Bankroll & Kelly Sizing**: Optional bankroll input calculates Quarter, Half, and Full Kelly stake recommendations and flags over-betting and severe risk of ruin above 2x Full Kelly.
- **Bookmaker Vig & No-Vig Odds**: Analyzes 2-way and 3-way markets to uncover Total Implied %, Overround %, Bookmaker Hold %, and proportional No-Vig fair odds, with a one-tap handoff to the EV calculator.
- **Variance Simulator**: Simulates 200 or 500 bets across Fixed Stake, Half Kelly, and Full Kelly to visualize bankroll swings, drawdowns, and Kelly's automatic skip protection on negative-EV lines.

### 3. Spot the Value Bet Challenge
- 8 illustrative scenarios balancing mispriced underdogs, overpriced heavy favorites, vig traps, fair coin flips, and European roulette.
- Separates decision quality (optimal EV process) from simulated short-term luck so players see why a sound `+EV` bet can still lose and a `-EV` trap can still get lucky.

### 4. Roulette Table & Fast-Forward Lab
- **Three Wheel Variants**: Switch between Mini 19 (`-5.26%` edge, `18x` green), authentic single-zero European 37 (`-2.70%` edge, `36x` green), and authentic double-zero American 38 (`-5.26%` edge, `0` and `00`, `18x` green), all with radially numbered pockets.
- **Table Ergonomics**: Quick-bet chips (`+$5`, `+$10`, `+$25`, `Max`), explicit `On table` vs. `Available` balance readout, `Rebet` / `2x Wager` actions, haptic feedback, live SwiftUI tutorial cards (`@AppStorage` first-run persistence), Session Debrief modal, and a Responsible Gambling & Myths modal.
- **Gambler's Fallacy Independence Notice**: Triggers after long color streaks to display the exact unchanged probability fraction for the next spin.
- **Fast-Forward Monte Carlo & Martingale Lab**: Simulates 10, 100, or 1,000 spins using Flat Bet or Martingale 2x doubling against a casino table limit, plotting Actual Bankroll against Theoretical Expected Value on a native iOS 15.2+ vector chart.

## Project Structure

- `MyApp.swift`: Root `TabView` wiring all four screens and ViewModels.
- `Theme/`: WCAG AA verified `AppTheme` tokens, currency/percentage formatters, and `HapticFeedback`.
- `Models/`: Pure Swift domain models (`ValueBetCalculator`, `OddsFormat`, `KellyCriterion`, `VigCalculator`, `RouletteModels`, `MonteCarloSimulator`, `ChallengeModels`, `AppTab`).
- `Screens/`: MVVM screens (`Home`, `ValueBet`, `Challenge`, `Roulette`).
- `Components/`: Reusable SwiftUI components (`ValueBetCalculatorCard`, `VigCalculatorCard`, `ValueBetVarianceView`, `BankrollChartView`, `WheelView`, `RouletteSimulationLabView`, `BankruptModal`, `HowToPlayModal`, `ResponsibleGamblingModal`).
- `Tests/`: Automated iOS simulator typecheck and unit test runner (`Tests/AppTests.swift`, `Tests/run_tests.sh`).

## Running Verification Tests

```bash
./Tests/run_tests.sh
```

This typechecks the complete iOS Simulator target (`arm64-apple-ios15.2-simulator`) and compiles and executes all unit test suites.
