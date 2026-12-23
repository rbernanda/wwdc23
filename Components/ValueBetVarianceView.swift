import SwiftUI

struct ValueBetVarianceView: View {
    @ObservedObject var viewModel: ValueBetViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            switch viewModel.evaluation {
            case .calculated(let bet):
                activeBetSummary(bet)
                sizingSelector
                horizonSelector

                Button {
                    viewModel.runVarianceSimulation()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill")
                            .accessibilityHidden(true)
                        Text(viewModel.varianceResult == nil ? "Run Variance Simulation" : "Run New Simulation")
                            .font(.headline)
                    }
                    .foregroundColor(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(AppTheme.crimson)
                    .cornerRadius(AppTheme.CornerRadius.control)
                }
                .buttonStyle(.plain)

                if let result = viewModel.varianceResult {
                    resultSection(result, edgePercent: bet.edgePercent)
                }

            case .incomplete, .invalid:
                setupPrompt
            }
        }
        .padding(20)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.CornerRadius.card)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.card)
                .stroke(AppTheme.border, lineWidth: 1)
        )
    }

    private var setupPrompt: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Pick a scenario or enter a bet first")
                .font(.headline)
                .foregroundColor(AppTheme.textPrimary)

            Text("Load a preset below to test how bankroll variance behaves over 200 or 500 bets, or configure your own odds in EV & Kelly.")
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 8) {
                ForEach(viewModel.presets) { preset in
                    Button {
                        viewModel.applyPreset(preset)
                        if viewModel.bankroll.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            viewModel.bankroll = "1000"
                        }
                        viewModel.runVarianceSimulation()
                    } label: {
                        HStack {
                            Text(preset.title)
                                .font(.subheadline.bold())
                            Spacer()
                            Text("\(preset.formattedOdds(in: viewModel.oddsFormat)) @ \(preset.probability)%")
                                .font(.caption.monospacedDigit())
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        .foregroundColor(AppTheme.textPrimary)
                        .padding(.horizontal, 14)
                        .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                        .background(AppTheme.elevatedSurface)
                        .cornerRadius(AppTheme.CornerRadius.control)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                                .stroke(AppTheme.border, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            Button {
                viewModel.activeTool = .evAndKelly
            } label: {
                Text("Go to EV & Kelly")
                    .font(.subheadline.bold())
                    .foregroundColor(AppTheme.canvas)
                    .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                    .background(AppTheme.amber)
                    .cornerRadius(AppTheme.CornerRadius.control)
            }
            .buttonStyle(.plain)
        }
    }

    private func activeBetSummary(_ bet: ValueBetResult) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Active bet parameters")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary)

            HStack(alignment: .top, spacing: 10) {
                summaryChip(label: "Odds", value: viewModel.oddsFormat.format(decimalOdds: bet.decimalOdds))
                summaryChip(label: "True Prob", value: AppTheme.formatPercent(bet.winProbabilityPercent))
                summaryChip(
                    label: "Edge",
                    value: AppTheme.formatPercent(bet.edgePercent, signed: true),
                    valueColor: bet.edgePercent > 0.05 ? AppTheme.emerald : (bet.edgePercent < -0.05 ? AppTheme.lossText : AppTheme.textPrimary)
                )
                summaryChip(label: "Bankroll", value: AppTheme.formatWholeCurrency(Int(viewModel.simulationStartingBankroll)))
            }
            .padding(.vertical, 8)
            .overlay(Rectangle().fill(AppTheme.border.opacity(0.4)).frame(height: 1), alignment: .top)
            .overlay(Rectangle().fill(AppTheme.border.opacity(0.4)).frame(height: 1), alignment: .bottom)
        }
    }

    private func summaryChip(label: String, value: String, valueColor: Color = AppTheme.textPrimary) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundColor(AppTheme.textSecondary)
            Text(value)
                .font(.caption.bold().monospacedDigit())
                .foregroundColor(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var sizingSelector: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Stake sizing")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary)

            HStack(spacing: 8) {
                ForEach(ValueBetSizingMode.allCases) { mode in
                    let isSelected = viewModel.varianceSizingMode == mode
                    Button {
                        viewModel.varianceSizingMode = mode
                    } label: {
                        HStack(spacing: 4) {
                            if isSelected {
                                Image(systemName: "checkmark")
                                    .font(.caption2.bold())
                                    .accessibilityHidden(true)
                            }
                            Text(mode.displayName)
                                .font(.caption.bold())
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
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
        }
    }

    private var horizonSelector: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Simulation length")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary)

            HStack(spacing: 8) {
                ForEach(ValueBetSimulationConfig.betCountOptions, id: \.self) { count in
                    let isSelected = viewModel.varianceBetCount == count
                    Button {
                        viewModel.varianceBetCount = count
                    } label: {
                        HStack(spacing: 5) {
                            if isSelected {
                                Image(systemName: "checkmark")
                                    .font(.caption2.bold())
                                    .accessibilityHidden(true)
                            }
                            Text("\(count) Bets")
                                .font(.caption.bold().monospacedDigit())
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
        }
    }

    @ViewBuilder
    private func resultSection(_ result: ValueBetSimulationResult, edgePercent: Double) -> some View {
        if result.skippedDueToNoEdge {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "checkmark.shield.fill")
                    .foregroundColor(AppTheme.emerald)
                    .accessibilityHidden(true)
                Text("\(result.config.sizingMode.displayName) skipped all \(result.config.betCount) bets because expected value is zero or negative. Your \(AppTheme.formatCurrency(result.config.startingBankroll)) bankroll stayed intact. Switch to Fixed Stake to see what happens when betting without an edge.")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.elevatedSurface)
            .cornerRadius(AppTheme.CornerRadius.control)
        } else {
            BankrollChartView(
                title: "How much variance does a \(AppTheme.formatPercent(edgePercent, signed: true)) edge face over \(result.completedBets) bets?",
                points: result.points,
                startingBankroll: result.config.startingBankroll,
                xAxisLabel: "Bets",
                animationTrigger: viewModel.varianceRunID
            )

            VStack(spacing: 0) {
                metricRow(
                    label: "Final Bankroll",
                    value: result.wentBankrupt
                        ? "$0.00 (Bankrupt at bet \(result.completedBets))"
                        : AppTheme.formatCurrency(result.finalBankroll),
                    valueColor: result.netProfit >= 0 ? AppTheme.emerald : AppTheme.lossText
                )
                dividerLine
                metricRow(
                    label: "Expected Trajectory",
                    value: AppTheme.formatCurrency(result.expectedFinalBankroll),
                    valueColor: AppTheme.amber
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
                    value: "\(result.wins) / \(result.losses) (worst skid: \(result.longestLossStreak) losses)",
                    valueColor: AppTheme.textPrimary
                )
            }
            .padding(.horizontal, 14)
            .background(AppTheme.elevatedSurface)
            .cornerRadius(AppTheme.CornerRadius.control)

            Text(varianceTakeaway(for: result, edgePercent: edgePercent))
                .font(.footnote)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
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

    private func varianceTakeaway(for result: ValueBetSimulationResult, edgePercent: Double) -> String {
        if result.wentBankrupt {
            return "The bankroll hit $0 at bet \(result.completedBets) despite starting with \(AppTheme.formatCurrency(result.config.startingBankroll)). Oversized stakes or negative EV make ruin likely even across a few hundred bets."
        }
        if edgePercent > 0.05 {
            return "Even with a positive edge, this run hit a \(AppTheme.formatPercent(result.maxDrawdownPercent)) drawdown and a \(result.longestLossStreak)-bet losing streak. Run it again to see how wide the spread of real outcomes can be."
        }
        return "With negative expected value, variance occasionally lifts short runs, yet the bankroll drifts downward as total volume climbs (\(AppTheme.formatCurrency(result.totalWagered)) wagered)."
    }
}
