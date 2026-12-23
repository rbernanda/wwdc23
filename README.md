# WWDC-2023 | Gambling For Living?

An interactive SwiftUI app for iOS and iPadOS (iOS 15.2+) built to promote responsible gambling through transparent probability math.

The app contrasts markets where bookmaker mispricing can theoretically produce positive expected value (at the cost of skill, bankroll discipline, and variance) with fixed-odds casino games designed to favor the house on every spin.

## App Previews & Features

### 1. Guided Story (Home)

A 7-slide walkthrough introduces how bookmakers build margin (overround vs. theoretical hold), how value betting works, why variance makes professional betting difficult, and why fixed casino payout tables cannot be beaten by betting systems. Slide 5 embeds the live Value Bet calculator, and Slide 7 links directly to the Challenge and Roulette tabs.

<img src="Screenshots/home-guided-story.webp" alt="Guided Story home screen on iPadOS showing the Gambling For Living logo, intro text on bookmaker margin, and 4-tab navigation" width="1600" height="1200">

### 2. Value Bet Toolkit

The Value Bet tab groups three calculators under one mode switcher, sharing live odds-format conversion across Decimal (`1.90`), American (`-110`, `+125`), and Fractional (`9/10`, `5/4`) formats.

#### EV & Kelly Sizing
Enter a stake, bookmaker odds, and estimated true win probability (or load one of four built-in presets) to compute expected value, break-even probability, edge percentage, and EV ROI. Adding a total bankroll calculates Quarter, Half, and Full Kelly stakes with one-tap apply buttons and flags over-betting or severe risk of ruin above 2x Full Kelly.

<img src="Screenshots/value-bet-ev-kelly.webp" alt="EV and Kelly Calculator showing the +EV Underdog preset at 2.25 decimal odds, +$12.50 expected value, and Quarter, Half, and Full Kelly stake recommendations for a $1,000 bankroll" width="1600" height="1200">

#### Bookmaker Vig & No-Vig Fair Odds
Analyze 2-way (moneyline/spread) and 3-way (1X2) markets to calculate total implied probability, overround, bookmaker hold, and proportional no-vig fair odds for each outcome. Tap `Test in EV` on any outcome to send its offered odds and fair probability straight to the EV calculator.

<img src="Screenshots/value-bet-vig.webp" alt="Bookmaker Vig calculator showing a 3-way Soccer 1X2 market with 104.81% total implied probability, +4.81% overround, 4.59% book hold, and fair no-vig odds" width="1600" height="1200">

#### Long-Run Variance Simulator
Simulate 200 or 500 repeated bets using Fixed Stake, Half Kelly, or Full Kelly sizing to see how drawdowns and losing streaks unfold even when holding a positive statistical edge. Under Kelly sizing, the simulator automatically skips zero-EV and negative-EV lines to preserve bankroll.

<img src="Screenshots/value-bet-variance.webp" alt="Variance Simulator plotting 200 Half Kelly bets on a +5.6% edge, showing actual bankroll swings and a 51.5% max drawdown against the rising expected value curve" width="1600" height="1200">

### 3. Spot the Value Bet Challenge

Eight illustrative scenarios mix mispriced underdogs, overpriced heavy favorites, standard vig traps, a fair coin toss, and European single-zero roulette. Players choose to bet or pass in their preferred odds format, then see both the exact EV process verdict and a simulated match outcome so a losing `+EV` bet or a lucky `-EV` trap never blurs decision quality with luck.

<img src="Screenshots/challenge-spot-value.webp" alt="Spot the Value Bet Challenge scenario showing Mispriced Home Underdog at 2.40 odds and 45% true win rate, graded as a good +EV decision despite a simulated loss" width="1600" height="1200">

### 4. Roulette Table & Fast-Forward Lab

#### Play Table
Switch between three radially numbered wheels: Mini 19 (`-5.26%` edge, `18x` green), authentic single-zero European 37 (`-2.70%` edge, `36x` green), and authentic double-zero American 38 (`-5.26%` edge, `0` and `00`, `18x` green). Table controls include quick chips (`+$5`, `+$10`, `+$25`, `Max`), explicit `On table` vs. `Available` balances, live negative EV per wager, `Rebet` and `2x Wager` shortcuts, haptic feedback, a live SwiftUI How to Play modal (`@AppStorage` first-run state), a Session Debrief modal, and a Responsible Gambling & Myths modal. After 4 consecutive Red/Black spins (or 2 Green spins), an independence check banner appears with the exact unchanged probabilities for the next spin.

<img src="Screenshots/roulette-play-table.webp" alt="Roulette Play Table on iPadOS showing the 37-pocket European wheel, active Red and Green wagers, live -$0.81 expected value, bet history, and the Gambler's Fallacy independence notice after 4 Reds in a row" width="1600" height="1200">

#### Fast-Forward Monte Carlo & Martingale Lab
Run 10, 100, or 1,000 spins with either Flat Bet or Martingale 2x doubling against selectable starting bankrolls (`$100`, `$500`, `$1,000`), base wagers (`$5`, `$10`, `$25`), and casino table limits (`$200`, `$500`, `$1,000`). A native iOS 15.2+ SwiftUI vector chart plots actual bankroll against theoretical expected value and tracks max drawdown, longest losing streak, largest wager, and table-limit caps.

<img src="Screenshots/roulette-fast-forward-lab.webp" alt="Fast-Forward Monte Carlo and Martingale Lab showing Martingale 2x on American 38 climbing to $830 before hitting 3 table-limit caps and going bankrupt at spin 76 against a declining expected value line" width="1600" height="1200">

## Project Structure

- `MyApp.swift`: Root `TabView` wiring all four screens and ViewModels.
- `Theme/`: WCAG AA verified `AppTheme` color tokens, currency and percentage formatters, and `HapticFeedback`.
- `Models/`: Pure Swift domain models (`ValueBetCalculator`, `OddsFormat`, `KellyCriterion`, `VigCalculator`, `RouletteModels`, `MonteCarloSimulator`, `ChallengeModels`, `AppTab`).
- `Screens/`: MVVM screens for `Home`, `ValueBet`, `Challenge`, and `Roulette`.
- `Components/`: Reusable SwiftUI views (`ValueBetCalculatorCard`, `VigCalculatorCard`, `ValueBetVarianceView`, `BankrollChartView`, `WheelView`, `RouletteSimulationLabView`, `BankruptModal`, `HowToPlayModal`, `ResponsibleGamblingModal`).
- `Screenshots/`: iPadOS simulator feature previews embedded in this README (excluded from the app target in `Package.swift`).
- `Tests/`: Automated iOS Simulator typecheck and unit test runner (`Tests/AppTests.swift`, `Tests/run_tests.sh`).

## Running Verification Tests

```bash
./Tests/run_tests.sh
```

This script typechecks the full iOS Simulator target (`arm64-apple-ios15.2-simulator`) and compiles and runs all 18 unit test suites.
