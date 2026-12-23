import SwiftUI

struct RouletteSimulationLabView: View {
    @ObservedObject var viewModel: RouletteViewModel
    let isWide: Bool

    var body: some View {
        ScrollView {
            Group {
                if isWide {
                    HStack(alignment: .top, spacing: 20) {
                        controlsPanel
                            .frame(width: 340)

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
            .padding(isWide ? 24 : 16)
        }
    }

    private var controlsPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Simulation Setup")
                .font(.headline)
                .foregroundColor(AppTheme.textPrimary)

            labeledSection("Wheel variant") {
                HStack(spacing: 8) {
                    ForEach(RouletteVariant.allCases) { variant in
                        optionButton(
                            title: variant.shortName,
                            subtitle: AppTheme.formatPercent(-variant.houseEdgePercent, decimals: 2),
                            isSelected: viewModel.variant == variant
                        ) {
                            viewModel.selectVariant(variant)
                        }
                    }
                }
            }

            labeledSection("Betting strategy") {
                HStack(spacing: 8) {
                    ForEach(RouletteStrategy.allCases) { strategy in
                        optionButton(
                            title: strategy.displayName,
                            isSelected: viewModel.simStrategy == strategy
                        ) {
                            viewModel.simStrategy = strategy
                        }
                    }
                }

                Text(viewModel.simStrategy.shortDescription)
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            labeledSection("Bet color") {
                HStack(spacing: 8) {
                    ForEach(RouletteColor.allCases) { color in
                        optionButton(
                            title: color.displayName,
                            subtitle: color.payoutLabel(for: viewModel.variant),
                            isSelected: viewModel.simBetColor == color
                        ) {
                            viewModel.simBetColor = color
                        }
                    }
                }
            }

            labeledSection("Number of spins") {
                HStack(spacing: 8) {
                    ForEach(RouletteSimulationConfig.spinCountOptions, id: \.self) { count in
                        optionButton(
                            title: "\(count.formatted())",
                            isSelected: viewModel.simSpinCount == count
                        ) {
                            viewModel.simSpinCount = count
                        }
                    }
                }
            }

            labeledSection("Starting bankroll") {
                HStack(spacing: 8) {
                    ForEach(RouletteSimulationConfig.bankrollOptions, id: \.self) { amount in
                        optionButton(
                            title: AppTheme.formatWholeCurrency(Int(amount)),
                            isSelected: viewModel.simStartingBankroll == amount
                        ) {
                            viewModel.simStartingBankroll = amount
                        }
                    }
                }
            }

            labeledSection("Base wager") {
                HStack(spacing: 8) {
                    ForEach(RouletteSimulationConfig.baseStakeOptions, id: \.self) { stake in
                        optionButton(
                            title: AppTheme.formatWholeCurrency(Int(stake)),
                            isSelected: viewModel.simBaseStake == stake
                        ) {
                            viewModel.simBaseStake = stake
                        }
                    }
                }
            }

            if viewModel.simStrategy == .martingale {
                labeledSection("Casino table limit") {
                    HStack(spacing: 8) {
                        ForEach(RouletteSimulationConfig.tableLimitOptions, id: \.self) { limit in
                            optionButton(
                                title: AppTheme.formatWholeCurrency(Int(limit)),
                                isSelected: viewModel.simTableLimit == limit
                            ) {
                                viewModel.simTableLimit = limit
                            }
                        }
                    }
                }
            }

            Button {
                viewModel.runSimulation()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "play.fill")
                        .accessibilityHidden(true)
                    Text(viewModel.simulationResult == nil ? "Run Simulation" : "Run New Simulation")
                        .font(.headline)
                }
                .foregroundColor(AppTheme.textPrimary)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(AppTheme.crimson)
                .cornerRadius(AppTheme.CornerRadius.control)
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .padding(16)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.CornerRadius.card)
    }

    private var resultsPanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let result = viewModel.simulationResult {
                BankrollChartView(
                    title: chartQuestionTitle(for: result),
                    points: result.points,
                    startingBankroll: result.config.startingBankroll,
                    xAxisLabel: "Spins",
                    animationTrigger: viewModel.simulationRunID
                )

                metricsGrid(for: result)

                Text(simulationTakeaway(for: result))
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.elevatedSurface)
                    .cornerRadius(AppTheme.CornerRadius.control)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Law of Large Numbers & Martingale Lab")
                        .font(.title3.bold())
                        .foregroundColor(AppTheme.textPrimary)

                    Text("Single spins feel unpredictable. Fast-forward 10, 100, or 1,000 spins to watch how actual bankrolls track the mathematical house edge, or test why Martingale doubling breaks down against a table limit.")
                        .font(.body)
                        .foregroundColor(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("Choose a strategy and tap Run Simulation to plot your bankroll against expected value.")
                        .font(.subheadline)
                        .foregroundColor(AppTheme.amber)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 24)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.CornerRadius.card)
    }

    private func metricsGrid(for result: RouletteSimulationResult) -> some View {
        VStack(spacing: 0) {
            metricRow(
                label: "Final Bankroll",
                value: result.wentBankrupt
                    ? "$0.00 (Bankrupt at spin \(result.completedSpins))"
                    : AppTheme.formatCurrency(result.finalBankroll),
                valueColor: result.netProfit >= 0 ? AppTheme.emerald : AppTheme.lossText
            )
            dividerLine
            metricRow(
                label: "Expected Bankroll",
                value: AppTheme.formatCurrency(result.expectedFinalBankroll),
                valueColor: AppTheme.amber
            )
            dividerLine
            metricRow(
                label: "Total Wagered",
                value: AppTheme.formatCurrency(result.totalWagered),
                valueColor: AppTheme.textPrimary
            )
            dividerLine
            metricRow(
                label: "Max Drawdown",
                value: "\(AppTheme.formatCurrency(result.maxDrawdown)) (\(AppTheme.formatPercent(result.maxDrawdownPercent)))",
                valueColor: AppTheme.lossText
            )
            dividerLine
            metricRow(
                label: "Wins / Losses",
                value: "\(result.wins) / \(result.losses) (worst streak: \(result.longestLossStreak) losses)",
                valueColor: AppTheme.textPrimary
            )

            if result.config.strategy == .martingale {
                dividerLine
                metricRow(
                    label: "Largest Wager / Limit Hits",
                    value: "\(AppTheme.formatCurrency(result.largestWagerPlaced)) / \(result.tableLimitHits) capped",
                    valueColor: result.tableLimitHits > 0 ? AppTheme.lossText : AppTheme.textPrimary
                )
            }
        }
        .padding(.horizontal, 14)
        .background(AppTheme.elevatedSurface)
        .cornerRadius(AppTheme.CornerRadius.control)
    }

    private var dividerLine: some View {
        Rectangle()
            .fill(AppTheme.border.opacity(0.35))
            .frame(height: 1)
    }

    private func metricRow(label: String, value: String, valueColor: Color) -> some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
            Spacer(minLength: 10)
            Text(value)
                .font(.caption.bold().monospacedDigit())
                .foregroundColor(valueColor)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }

    private func chartQuestionTitle(for result: RouletteSimulationResult) -> String {
        let spinsText = result.completedSpins.formatted()
        return "\(result.config.strategy.displayName) on \(result.config.betColor.displayName): Actual vs. EV over \(spinsText) spins (\(result.config.variant.shortName))"
    }

    private func simulationTakeaway(for result: RouletteSimulationResult) -> String {
        let edgeText = AppTheme.formatPercent(-result.config.variant.houseEdgePercent, decimals: 2)
        if result.config.strategy == .martingale {
            if result.wentBankrupt {
                return "A losing streak of \(result.longestLossStreak) spins escalated wagers up to \(AppTheme.formatCurrency(result.largestWagerPlaced)) and wiped out the bankroll on spin \(result.completedSpins). Martingale turns frequent small wins into sudden catastrophic loss."
            }
            if result.tableLimitHits > 0 {
                return "Martingale hit the \(AppTheme.formatWholeCurrency(Int(result.config.tableLimit))) table cap \(result.tableLimitHits) \(result.tableLimitHits == 1 ? "time" : "times") during a \(result.longestLossStreak)-spin skid, preventing recovery while still paying the \(edgeText) house edge on \(AppTheme.formatCurrency(result.totalWagered)) wagered."
            }
            return "Even when Martingale avoids ruin in a short run, it risked up to \(AppTheme.formatCurrency(result.largestWagerPlaced)) for \(AppTheme.formatWholeCurrency(Int(result.config.baseStake))) base wins while accruing \(AppTheme.formatCurrency(result.expectedNetProfit, signed: true)) in expected house edge."
        }

        if result.wentBankrupt {
            return "Your bankroll ran out after \(result.completedSpins) spins on \(result.config.variant.displayName) (\(edgeText) edge per spin). Every dollar wagered carries the same negative expectation."
        }
        if result.netProfit >= 0 {
            return "You finished ahead (\(AppTheme.formatCurrency(result.netProfit, signed: true))) over \(result.completedSpins) spins thanks to positive variance, while expected value fell to \(AppTheme.formatCurrency(result.expectedFinalBankroll)). Try 1,000 spins to watch the Law of Large Numbers assert itself."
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

    private func optionButton(
        title: String,
        subtitle: String? = nil,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                HStack(spacing: 4) {
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.caption2.bold())
                            .accessibilityHidden(true)
                    }
                    Text(title)
                        .font(.caption.bold().monospacedDigit())
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                if let subtitle {
                    Text(subtitle)
                        .font(.caption2.monospacedDigit())
                }
            }
            .foregroundColor(isSelected ? AppTheme.canvas : AppTheme.textPrimary)
            .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
            .background(isSelected ? AppTheme.amber : AppTheme.elevatedSurface)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                    .stroke(isSelected ? AppTheme.amber : AppTheme.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
