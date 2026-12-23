import SwiftUI

struct RouletteSimulationLabView: View {
    @ObservedObject var viewModel: RouletteViewModel
    let isWide: Bool

    private struct IntOption: Identifiable, Hashable {
        let value: Int
        var id: Int { value }
    }

    private struct DoubleOption: Identifiable, Hashable {
        let value: Double
        var id: Double { value }
    }

    var body: some View {
        ScrollView {
            Group {
                if isWide {
                    HStack(alignment: .top, spacing: 22) {
                        controlsPanel
                            .frame(width: 356)

                        resultsPanel
                            .frame(maxWidth: .infinity)
                    }
                } else {
                    VStack(spacing: 16) {
                        controlsPanel
                        resultsPanel
                    }
                }
            }
            .frame(maxWidth: AppTheme.Layout.maxWorkbenchWidth)
            .padding(.horizontal, isWide ? 28 : 16)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
        }
    }

    private var controlsPanel: some View {
        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 18) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Simulation Setup")
                    .font(AppTheme.Typography.editorialHeadline(.title3))
                    .foregroundColor(AppTheme.textPrimary)

                labeledSection("Wheel variant") {
                    DeskSegmentedControl(
                        options: RouletteVariant.allCases,
                        selection: viewModel.variant,
                        title: \.shortName,
                        subtitle: { AppTheme.formatPercent(-$0.houseEdgePercent, decimals: 2) },
                        onSelect: { viewModel.selectVariant($0) }
                    )
                }

                labeledSection("Betting strategy") {
                    DeskSegmentedControl(
                        options: RouletteStrategy.allCases,
                        selection: viewModel.simStrategy,
                        title: \.displayName,
                        onSelect: { viewModel.simStrategy = $0 }
                    )

                    Text(viewModel.simStrategy.shortDescription)
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                labeledSection("Bet color") {
                    DeskSegmentedControl(
                        options: RouletteColor.allCases,
                        selection: viewModel.simBetColor,
                        title: \.displayName,
                        subtitle: { $0.payoutLabel(for: viewModel.variant) },
                        onSelect: { viewModel.simBetColor = $0 }
                    )
                }

                labeledSection("Number of spins") {
                    let options = RouletteSimulationConfig.spinCountOptions.map { IntOption(value: $0) }
                    DeskSegmentedControl(
                        options: options,
                        selection: IntOption(value: viewModel.simSpinCount),
                        title: { AppTheme.formatWholeNumber($0.value) },
                        onSelect: { viewModel.simSpinCount = $0.value }
                    )
                }

                labeledSection("Starting bankroll") {
                    let options = RouletteSimulationConfig.bankrollOptions.map { DoubleOption(value: $0) }
                    DeskSegmentedControl(
                        options: options,
                        selection: DoubleOption(value: viewModel.simStartingBankroll),
                        title: { AppTheme.formatWholeCurrency(Int($0.value)) },
                        onSelect: { viewModel.simStartingBankroll = $0.value }
                    )
                }

                labeledSection("Base wager") {
                    let options = RouletteSimulationConfig.baseStakeOptions.map { DoubleOption(value: $0) }
                    DeskSegmentedControl(
                        options: options,
                        selection: DoubleOption(value: viewModel.simBaseStake),
                        title: { AppTheme.formatWholeCurrency(Int($0.value)) },
                        onSelect: { viewModel.simBaseStake = $0.value }
                    )
                }

                if viewModel.simStrategy == .martingale {
                    labeledSection("Casino table limit") {
                        let options = RouletteSimulationConfig.tableLimitOptions.map { DoubleOption(value: $0) }
                        DeskSegmentedControl(
                            options: options,
                            selection: DoubleOption(value: viewModel.simTableLimit),
                            title: { AppTheme.formatWholeCurrency(Int($0.value)) },
                            onSelect: { viewModel.simTableLimit = $0.value }
                        )
                    }
                }

                Button {
                    viewModel.runSimulation()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill")
                            .font(.caption)
                            .accessibilityHidden(true)
                        Text(viewModel.simulationResult == nil ? "Run Simulation" : "Run New Simulation")
                            .font(.headline)
                    }
                    .foregroundColor(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(AppTheme.crimson)
                    .cornerRadius(AppTheme.CornerRadius.control)
                }
                .buttonStyle(DeskPressButtonStyle())
                .padding(.top, 2)
            }
        }
    }

    private var resultsPanel: some View {
        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 22) {
            VStack(alignment: .leading, spacing: 18) {
                if let result = viewModel.simulationResult {
                    BankrollChartView(
                        title: chartQuestionTitle(for: result),
                        points: result.points,
                        startingBankroll: result.config.startingBankroll,
                        xAxisLabel: "Spins",
                        animationTrigger: viewModel.simulationRunID,
                        isInteractive: true,
                        compactHeight: isWide ? 255 : 205
                    )

                    telemetryGrid(for: result)

                    Text(simulationTakeaway(for: result))
                        .font(.subheadline)
                        .lineSpacing(3)
                        .foregroundColor(AppTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppTheme.elevatedSurface)
                        .cornerRadius(AppTheme.CornerRadius.control)
                } else {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Law of Large Numbers & Martingale Lab")
                            .font(AppTheme.Typography.editorialTitle(.title2))
                            .foregroundColor(AppTheme.textPrimary)

                        BrassLedgerRule(highlightWidth: 44)

                        Text("Single spins feel unpredictable. Fast-forward 10, 100, or 1,000 spins to watch how actual bankrolls drift toward the house edge, or test why Martingale doubling breaks down against a table limit.")
                            .font(.body)
                            .lineSpacing(4)
                            .foregroundColor(AppTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)

                        Text("Configure a strategy on the left and tap Run Simulation to plot actual bankroll against expected value.")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(AppTheme.brass)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.vertical, 20)
                }
            }
        }
    }

    private func telemetryGrid(for result: RouletteSimulationResult) -> some View {
        let columns = isWide
            ? [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
            : [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

        return LazyVGrid(columns: columns, spacing: 10) {
            telemetryTile(
                label: "Final Bankroll",
                value: result.wentBankrupt ? "$0.00" : AppTheme.formatCurrency(result.finalBankroll),
                detail: result.wentBankrupt
                    ? "Bankrupt at spin \(AppTheme.formatWholeNumber(result.completedSpins))"
                    : "Net \(AppTheme.formatCurrency(result.netProfit, signed: true))",
                valueColor: result.netProfit >= 0 ? AppTheme.emerald : AppTheme.lossText
            )

            telemetryTile(
                label: "Expected Bankroll",
                value: AppTheme.formatCurrency(result.expectedFinalBankroll),
                detail: "EV \(AppTheme.formatCurrency(result.expectedNetProfit, signed: true))",
                valueColor: AppTheme.brass
            )

            telemetryTile(
                label: "Max Drawdown",
                value: AppTheme.formatPercent(result.maxDrawdownPercent),
                detail: "\(AppTheme.formatCurrency(result.maxDrawdown)) peak-to-low",
                valueColor: AppTheme.lossText
            )

            telemetryTile(
                label: "Total Wagered",
                value: AppTheme.formatCurrency(result.totalWagered),
                detail: "\(AppTheme.formatWholeNumber(result.completedSpins)) spins completed",
                valueColor: AppTheme.textPrimary
            )

            telemetryTile(
                label: "Wins / Losses",
                value: "\(result.wins) / \(result.losses)",
                detail: "Worst skid: \(result.longestLossStreak) losses",
                valueColor: AppTheme.textPrimary
            )

            if result.config.strategy == .martingale {
                telemetryTile(
                    label: "Peak Wager / Caps",
                    value: AppTheme.formatCurrency(result.largestWagerPlaced),
                    detail: "\(result.tableLimitHits) table-limit \(result.tableLimitHits == 1 ? "cap" : "caps")",
                    valueColor: result.tableLimitHits > 0 ? AppTheme.lossText : AppTheme.textPrimary
                )
            }
        }
    }

    private func telemetryTile(label: String, value: String, detail: String, valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
            Text(value)
                .font(.headline.bold().monospacedDigit())
                .foregroundColor(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(detail)
                .font(.caption2.monospacedDigit())
                .foregroundColor(AppTheme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.elevatedSurface)
        .cornerRadius(AppTheme.CornerRadius.control)
        .accessibilityElement(children: .combine)
    }

    private func chartQuestionTitle(for result: RouletteSimulationResult) -> String {
        let spinsText = AppTheme.formatWholeNumber(result.completedSpins)
        return "\(result.config.strategy.displayName) on \(result.config.betColor.displayName): Actual vs. EV over \(spinsText) spins (\(result.config.variant.shortName))"
    }

    private func simulationTakeaway(for result: RouletteSimulationResult) -> String {
        let edgeText = AppTheme.formatPercent(-result.config.variant.houseEdgePercent, decimals: 2)
        if result.config.strategy == .martingale {
            if result.wentBankrupt {
                return "A losing streak of \(result.longestLossStreak) spins escalated wagers up to \(AppTheme.formatCurrency(result.largestWagerPlaced)) and wiped out the bankroll on spin \(AppTheme.formatWholeNumber(result.completedSpins)). Martingale turns frequent small wins into sudden catastrophic loss."
            }
            if result.tableLimitHits > 0 {
                return "Martingale hit the \(AppTheme.formatWholeCurrency(Int(result.config.tableLimit))) table cap \(result.tableLimitHits) \(result.tableLimitHits == 1 ? "time" : "times") during a \(result.longestLossStreak)-spin skid, preventing recovery while still paying the \(edgeText) house edge on \(AppTheme.formatCurrency(result.totalWagered)) wagered."
            }
            return "Even when Martingale avoids ruin in a short run, it risked up to \(AppTheme.formatCurrency(result.largestWagerPlaced)) for \(AppTheme.formatWholeCurrency(Int(result.config.baseStake))) base wins while accruing \(AppTheme.formatCurrency(result.expectedNetProfit, signed: true)) in expected house edge."
        }

        if result.wentBankrupt {
            return "Your bankroll ran out after \(AppTheme.formatWholeNumber(result.completedSpins)) spins on \(result.config.variant.displayName) (\(edgeText) edge per spin). Every dollar wagered carries the same negative expectation."
        }
        if result.netProfit >= 0 {
            return "You finished ahead (\(AppTheme.formatCurrency(result.netProfit, signed: true))) over \(AppTheme.formatWholeNumber(result.completedSpins)) spins thanks to positive variance, while expected value fell to \(AppTheme.formatCurrency(result.expectedFinalBankroll)). Try 1,000 spins to watch the Law of Large Numbers assert itself."
        }
        return "Across \(AppTheme.formatCurrency(result.totalWagered)) total wagered on \(result.config.variant.displayName) (\(edgeText) edge), expected loss was \(AppTheme.formatCurrency(result.expectedNetProfit, signed: true)) and your actual change was \(AppTheme.formatCurrency(result.netProfit, signed: true))."
    }

    private func labeledSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary)
            content()
        }
    }
}
