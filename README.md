# WWDC-2023 | Gambling For Living?

An interactive SwiftUI app (iOS/iPadOS 15.2+) that promotes responsible gambling through probability math.

It contrasts betting markets, where bookmaker mispricing can theoretically yield positive expected value (at the cost of skill, bankroll discipline, and variance), with fixed-odds casino games built to favor the house on every spin.

Built with a WCAG AA Editorial Casino Desk UI (midnight-slate and baize felt, serif titles, tabular numerals), the shell adapts between an iPad masthead (`Command+1` to `Command+4`) and an iPhone safe-area bottom dock.

## Features

### 1. Guided Story (Home)

Seven chapters pair brief explanations with an interactive visual proof, navigable via the progress rail or `Left`/`Right` keys:

1. Overround comparison bars
2. Fair 2.00 vs. Bookmaker 1.90 payout toggle
3. Live probability vs. odds slider
4. Illustrative `+EV` drawdown path
5. Embedded Value Bet calculator
6. European (37) vs. American (38) pocket breakdown
7. Launch cards for the Challenge and Roulette screens

<img src="Screenshots/home-guided-story.webp" alt="Guided Story on iPadOS showing chapter 1, masthead navigation, 7-chapter rail, and the Fair 2.00 vs. Bookmaker 1.90 overround chart" width="1600" height="1200">

### 2. Value Bet Toolkit

Three calculators share a mode switcher and odds format picker: Decimal (`1.90`), American (`-110`, `+125`), and Fractional (`9/10`, `5/4`).

#### EV & Kelly Sizing

Enter stake, bookmaker odds, and estimated true win probability (via text, slider, or 2x2 presets) to view EV, edge %, EV ROI, and a Break-even vs. True Win gauge.

Add a bankroll (`$500`, `$1,000`, `$5,000`, or custom) to plot your stake on a 4-zone Kelly risk meter (`0` to `2x+`), apply Quarter, Half, or Full Kelly in one tap, or open the formula reference.

<img src="Screenshots/value-bet-ev-kelly.webp" alt="EV and Kelly Sizing workbench showing the +EV Underdog preset (+$12.50 EV at 2.25 odds) and 1.00x Full Kelly meter on a $1,000 bankroll" width="1600" height="1200">

#### Bookmaker Vig & Fair Odds

Inspect bookmaker hold, total implied probability, and overround on a `100% Fair` bar for 2-way (moneyline/spread) and 3-way (1X2) markets alongside no-vig fair odds. Tap `Test in EV` on any outcome to carry its offered odds and fair probability straight into EV & Kelly.

<img src="Screenshots/value-bet-vig.webp" alt="Bookmaker Vig workbench showing a 3-way Soccer 1X2 market with 4.59% hold, +4.81% overround bar, and no-vig fair odds" width="1600" height="1200">

#### Long-Run Variance Lab

Simulate 200 or 500 bets with Fixed Stake, Half Kelly, or Full Kelly sizing to see how drawdowns and losing streaks unfold even with `+EV`. Drag across the chart to inspect actual bankroll, expected path, and variance delta per bet. Kelly modes automatically skip zero-EV and negative-EV bets to preserve bankroll.

<img src="Screenshots/value-bet-variance.webp" alt="Long-Run Variance Lab plotting 200 Half Kelly bets on a +5.6% edge, ending at $1,161.49 with a 53.7% max drawdown" width="1600" height="1200">

### 3. Spot the Value Bet Challenge

Bet (`B`) or pass (`P`) across 8 scenarios: mispriced underdogs, overpriced favorites, vig traps, a fair coin toss, and European single-zero roulette. Each round reveals a Break-even vs. True Win gauge, exact EV verdict, and a separate simulated outcome in your chosen odds format.

The Session Ledger tracks `Captured EV` vs. `Simulated Luck` across all 8 rounds so good process stays separate from short-term luck.

<img src="Screenshots/challenge-spot-value.webp" alt="Spot the Value Bet Challenge grading Mispriced Home Underdog (2.40 odds, 45% win rate) as a Good Decision alongside the Session Ledger" width="1600" height="1200">

### 4. Roulette Table & Fast-Forward Lab

#### Play Table

Play three radially numbered wheels in a mahogany-and-brass bowl over baize felt:

| Wheel | Pockets | House edge | Green payout |
| --- | --- | --- | --- |
| Mini 19 | 19 (`0`) | `-5.26%` | `18x` |
| European 37 | 37 (`0`) | `-2.70%` | `36x` |
| American 38 | 38 (`0`, `00`) | `-5.26%` | `18x` |

- Red, Black, and Green felt wager pads with casino chips (`+$5`, `+$10`, `+$25`, `Max`), `Rebet`, and `2x Wager`
- `On table` vs. `Available` balances, live negative EV per wager, recent-spins bead road, and Spin Ledger
- Haptic feedback plus How to Play, Session Summary, and Responsible Gambling modals
- Independence banner after 4 straight Red/Black spins (or 2 Green) showing unchanged next-spin probabilities

<img src="Screenshots/roulette-play-table.webp" alt="Roulette Play Table on iPadOS with the European 37 wheel, Red ($25) and Green ($5) wagers, -$0.81 EV, Spin Ledger, and 4-Red independence notice" width="1600" height="1200">

#### Fast-Forward Monte Carlo & Martingale Lab

Run 10, 100, or 1,000 spins using Flat Bet or Martingale 2x doubling with selectable bankrolls (`$100`, `$500`, `$1,000`), base wagers (`$5`, `$10`, `$25`), and table limits (`$200`, `$500`, `$1,000`).

A scrubbable SwiftUI vector chart plots actual bankroll against theoretical EV alongside final bankroll, expected bankroll, max drawdown, total wagered, worst streak, and table-limit caps.

<img src="Screenshots/roulette-fast-forward-lab.webp" alt="Fast-Forward Lab simulating 100 American 38 spins with Martingale 2x on Red, hitting 3 table-limit caps and an 87.7% max drawdown" width="1600" height="1200">

## Project Structure

| Path | Role |
| --- | --- |
| `MyApp.swift` | Adaptive `EditorialAppShell` (iPad masthead / iPhone dock) wiring all four screens and ViewModels |
| `Theme/` | WCAG AA `AppTheme` tokens, locale-independent formatters, and `HapticFeedback` |
| `Models/` | Pure Swift models (`ValueBetCalculator`, `OddsFormat`, `KellyCriterion`, `VigCalculator`, `RouletteModels`, `MonteCarloSimulator`, `ChallengeModels`, `AppTab`) |
| `Screens/` | MVVM screens for `Home`, `ValueBet`, `Challenge`, and `Roulette` |
| `Components/` | Reusable SwiftUI views (`DeskUI`, `StoryVisualStage`, calculators, charts, roulette wheel/controls, and modals) |
| `Screenshots/` | `1600x1200` iPadOS WebP previews embedded above (excluded in `Package.swift`) |
| `Tests/` | iOS Simulator typecheck and unit test runner (`Tests/AppTests.swift`, `Tests/run_tests.sh`) |

## Running Tests

```bash
./Tests/run_tests.sh
```

This script typechecks the `arm64-apple-ios15.2-simulator` target, then compiles and runs all 18 unit test suites.
