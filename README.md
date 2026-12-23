# WWDC-2023 | Gambling For Living?

An interactive SwiftUI app for iOS and iPadOS (iOS 15.2+) built to promote responsible gambling through transparent probability math.

The app contrasts markets where bookmaker mispricing can theoretically produce positive expected value (at the cost of skill, bankroll discipline, and variance) with fixed-odds casino games designed to favor the house on every spin. It uses an Editorial Casino Desk visual system with midnight-slate and baize-felt surfaces, serif display titles paired with tabular numerals, WCAG AA verified contrast, and an adaptive shell that switches between a wide editorial masthead (`Command+1` through `Command+4`) on iPad and a safe-area bottom dock on iPhone.

## App Previews & Features

### 1. Guided Story (Home)

A 7-chapter walkthrough pairs concise prose with an interactive visual proof on every screen: overround comparison bars (Chapter 1), a Fair 2.00 vs. Bookmaker 1.90 payout toggle (Chapter 2), a live probability-vs-odds slider (Chapter 3), an illustrative `+EV` drawdown path (Chapter 4), an embedded Value Bet calculator workbench (Chapter 5), a European 37 vs. American 38 pocket breakdown (Chapter 6), and direct launch cards for the Challenge and Roulette screens (Chapter 7). A tappable chapter progress rail and `Left`/`Right` keyboard shortcuts let readers jump to any chapter.

<img src="Screenshots/home-guided-story.webp" alt="Guided Story home screen on iPadOS showing the Gambling For Living opening chapter, editorial masthead navigation, tappable 7-chapter progress rail, and the live Fair 2.00 vs. Bookmaker 1.90 overround diagram" width="1600" height="1200">

### 2. Value Bet Toolkit

The Value Bet tab groups three live analytical workbenches under a shared mode switcher and header odds-format picker across Decimal (`1.90`), American (`-110`, `+125`), and Fractional (`9/10`, `5/4`) formats.

#### EV & Kelly Sizing
Enter a stake, bookmaker odds, and estimated true win probability (via text input, interactive slider, or 2x2 scenario presets) to view the live expected value readout, Break-even vs. True Win probability gauge, edge percentage, and EV ROI. Adding a bankroll (or tapping `$500`, `$1,000`, or `$5,000` shortcuts) plots your current stake along a proportional 4-zone Kelly risk meter (`0` to `2x+`) with one-tap Quarter, Half, and Full Kelly apply buttons and a collapsible formula reference.

<img src="Screenshots/value-bet-ev-kelly.webp" alt="EV and Kelly Sizing workbench showing the +EV Underdog preset at 2.25 odds, +$12.50 expected value, 44.4% break-even vs. 50.0% true win gauge, and the Kelly risk meter aligned at 1.00x Full Kelly for a $1,000 bankroll" width="1600" height="1200">

#### Bookmaker Vig & Fair Odds
Analyze 2-way (moneyline/spread) and 3-way (1X2) markets to inspect bookmaker hold, total implied probability, and overround on a proportional `100% Fair` bar alongside each outcome's offered vs. no-vig fair price. Tap `Test in EV` on any outcome to carry its offered odds and fair probability straight into the EV & Kelly workbench.

<img src="Screenshots/value-bet-vig.webp" alt="Bookmaker Vig workbench showing a 3-way Soccer 1X2 market with 4.59% bookmaker hold, 104.81% total implied probability, +4.81% overround bar, and fair no-vig odds with Test in EV actions" width="1600" height="1200">

#### Long-Run Variance Lab
Simulate 200 or 500 repeated bets using Fixed Stake, Half Kelly, or Full Kelly sizing to see how drawdowns and losing streaks unfold even when holding a positive statistical edge. Drag across the chart to inspect any individual bet's actual bankroll, expected trajectory, and variance delta. Under Kelly sizing, the simulator automatically skips zero-EV and negative-EV lines to preserve bankroll.

<img src="Screenshots/value-bet-variance.webp" alt="Long-Run Variance Lab plotting 200 Half Kelly bets on a +5.6% edge, showing actual bankroll swings, $1,161.49 final bankroll, and a 53.7% max drawdown against the rising expected value curve" width="1600" height="1200">

### 3. Spot the Value Bet Challenge

Eight illustrative scenarios mix mispriced underdogs, overpriced heavy favorites, standard vig traps, a fair coin toss, and European single-zero roulette. Players choose to bet (`B`) or pass (`P`) in their preferred odds format, then see a visual Break-even vs. True Win gauge, exact EV verdict, and a separate simulated match outcome. A live Session Ledger tracks the 8-round progress bar alongside `Captured EV` vs. `Simulated Luck` so good process is never confused with short-term luck.

<img src="Screenshots/challenge-spot-value.webp" alt="Spot the Value Bet Challenge showing Mispriced Home Underdog at 2.40 odds and 45% true win rate, graded as a Good Decision (+EV Bet) with a probability edge gauge and live Session Ledger comparing Captured EV against Simulated Luck" width="1600" height="1200">

### 4. Roulette Table & Fast-Forward Lab

#### Play Table
Switch between three radially numbered wheels mounted in a mahogany-and-brass bowl over baize felt: Mini 19 (`-5.26%` edge, `18x` green), authentic single-zero European 37 (`-2.70%` edge, `36x` green), and authentic double-zero American 38 (`-5.26%` edge, `0` and `00`, `18x` green). Table controls include circular casino chips (`+$5`, `+$10`, `+$25`, `Max`), felt-framed Red/Black/Green wager pads with brass chip badges, explicit `On table` vs. `Available` balances, live negative EV per wager, `Rebet` and `2x Wager` shortcuts, a recent-spins bead road marquee, a Spin Ledger, haptic feedback, and dedicated How to Play, Session Summary, and Responsible Gambling modals. After 4 consecutive Red/Black spins (or 2 Green spins), an independence check banner displays the unchanged probabilities for the next spin.

<img src="Screenshots/roulette-play-table.webp" alt="Roulette Play Table on iPadOS showing the 37-pocket European mahogany-and-brass wheel on baize felt, active Red ($25) and Green ($5) wagers, circular casino chips, -$0.81 expected value, recent-spins bead road, Spin Ledger, and the Gambler's Fallacy independence notice after 4 Reds in a row" width="1600" height="1200">

#### Fast-Forward Monte Carlo & Martingale Lab
Run 10, 100, or 1,000 spins with either Flat Bet or Martingale 2x doubling against selectable starting bankrolls (`$100`, `$500`, `$1,000`), base wagers (`$5`, `$10`, `$25`), and casino table limits (`$200`, `$500`, `$1,000`). The interactive SwiftUI vector chart plots actual bankroll against theoretical expected value with drag-to-scrub inspection and summarizes final bankroll, expected bankroll, max drawdown, total wagered, worst streak, and table-limit caps.

<img src="Screenshots/roulette-fast-forward-lab.webp" alt="Fast-Forward Monte Carlo and Martingale Lab showing Martingale 2x on Red over 100 American 38 spins, hitting 3 table-limit caps and an 87.7% max drawdown against a declining expected value line" width="1600" height="1200">

## Project Structure

- `MyApp.swift`: Root `EditorialAppShell` switching between wide masthead navigation and compact bottom dock, wiring all four screens and ViewModels.
- `Theme/`: WCAG AA verified `AppTheme` Editorial Casino Desk tokens, locale-independent currency/percentage formatters, and `HapticFeedback`.
- `Models/`: Pure Swift domain models (`ValueBetCalculator`, `OddsFormat`, `KellyCriterion`, `VigCalculator`, `RouletteModels`, `MonteCarloSimulator`, `ChallengeModels`, `AppTab`).
- `Screens/`: MVVM screens for `Home`, `ValueBet`, `Challenge`, and `Roulette`.
- `Components/`: Reusable SwiftUI views (`DeskUI`, `StoryVisualStage`, `ValueBetCalculatorCard`, `VigCalculatorCard`, `ValueBetVarianceView`, `BankrollChartView`, `WheelView`, `WheelBolt`, `WheelPointer`, `BetButton`, `RouletteSimulationLabView`, `BankruptModal`, `HowToPlayModal`, `ResponsibleGamblingModal`).
- `Screenshots/`: `1600x1200` iPadOS WebP feature previews embedded in this README (excluded from the app target in `Package.swift`).
- `Tests/`: Automated iOS Simulator typecheck and unit test runner (`Tests/AppTests.swift`, `Tests/run_tests.sh`).

## Running Verification Tests

```bash
./Tests/run_tests.sh
```

This script typechecks the full iOS Simulator target (`arm64-apple-ios15.2-simulator`) and compiles and runs all 18 unit test suites.
