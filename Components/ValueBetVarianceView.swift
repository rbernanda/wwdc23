import SwiftUI

struct ValueBetVarianceView: View {
    @ObservedObject var viewModel: ValueBetViewModel
    var useWideSplit: Bool = false

    @State private var isFormulaExpanded: Bool = false

    private struct HorizonOption: Identifiable, Hashable {
        let count: Int
        var id: Int { count }
        var title: String { "\(count) Bets" }
    }

    var body: some View {
        Group {
            if useWideSplit {
                HStack(alignment: .top, spacing: 24) {
                    controlsCard
                        .frame(maxWidth: 380)
                    stageCard
                        .frame(maxWidth: .infinity)
                }
            } else {
                VStack(spacing: 18) {
                    controlsCard
                    stageCard
                }
            }
        }
    }

    private var controlsCard: some View {
        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 20) {
            VStack(alignment: .leading, spacing: 18) {
                switch viewModel.evaluation {
                case .calculated(let bet):
                    HStack {
                        Text("Simulation Setup")
                            .font(AppTheme.Typography.editorialHeadline(.title3))
                            .foregroundColor(AppTheme.textPrimary)
                        Spacer()
                        Button {
                            viewModel.activeTool = .evAndKelly
                        } label: {
                            Text("Edit Bet")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(AppTheme.brass)
                                .frame(minHeight: AppTheme.Layout.minimumTapTarget)
                        }
                        .buttonStyle(DeskPressButtonStyle())
                    }

                    activeBetSummary(bet)
                    sizingSelector
                    horizonSelector

                    Button {
                        viewModel.runVarianceSimulation()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "play.fill")
                                .font(.caption)
                                .accessibilityHidden(true)
                            Text(viewModel.varianceResult == nil ? "Run Variance Simulation" : "Run New Simulation")
                                .font(.headline)
                        }
                        .foregroundColor(AppTheme.textPrimary)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(AppTheme.crimson)
                        .cornerRadius(AppTheme.CornerRadius.control)
                    }
                    .buttonStyle(DeskPressButtonStyle())

                case .incomplete, .invalid:
                    setupPrompt
                }
            }
        }
    }

    private var stageCard: some View {
        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 22) {
            VStack(alignment: .leading, spacing: 18) {
                if case .calculated(let bet) = viewModel.evaluation, let result = viewModel.varianceResult {
                    resultSection(result, edgePercent: bet.edgePercent)
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Realized Variance vs. Expected Trajectory")
                            .font(AppTheme.Typography.editorialHeadline(.title3))
                            .foregroundColor(AppTheme.textPrimary)
                        BrassLedgerRule(highlightWidth: 40)
                        Text("Even with a real statistical edge, random losing streaks create deep bankroll swings. Run a 200-bet or 500-bet simulation to compare Fixed Stake against Half Kelly and Full Kelly.")
                            .font(.subheadline)
                            .lineSpacing(4)
                            .foregroundColor(AppTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.vertical, 12)
                }

                DisclosureGroup(isExpanded: $isFormulaExpanded) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Max Drawdown = Peak Bankroll - Subsequent Low")
                            .font(.footnote.monospacedDigit())
                            .foregroundColor(AppTheme.textPrimary)
                        Text("Expected value describes the long-run average, not a smooth curve. Over-betting magnifies drawdowns faster than it grows returns.")
                            .font(.caption)
                            .foregroundColor(AppTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 8)
                } label: {
                    Text("Formula Reference")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppTheme.brass)
                }
                .tint(AppTheme.brass)
            }
        }
    }

    private var setupPrompt: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Pick a scenario to simulate")
                .font(AppTheme.Typography.editorialHeadline(.title3))
                .foregroundColor(AppTheme.textPrimary)

            Text("Load a preset below to launch a 200-bet run immediately, or configure custom odds in EV & Kelly.")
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
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            Text("\(preset.formattedOdds(in: viewModel.oddsFormat)) @ \(preset.probability)%")
                                .font(.caption.monospacedDigit())
                                .foregroundColor(AppTheme.brass)
                        }
                        .foregroundColor(AppTheme.textPrimary)
                        .padding(.horizontal, 14)
                        .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                        .background(AppTheme.canvas)
                        .cornerRadius(AppTheme.CornerRadius.control)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                                .stroke(AppTheme.hairline, lineWidth: 1)
                        )
                    }
                    .buttonStyle(DeskPressButtonStyle())
                }
            }

            Button {
                viewModel.activeTool = .evAndKelly
            } label: {
                Text("Configure Custom Bet")
                    .font(.subheadline.bold())
                    .foregroundColor(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                    .background(AppTheme.elevatedSurface)
                    .cornerRadius(AppTheme.CornerRadius.control)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                            .stroke(AppTheme.border, lineWidth: 1)
                    )
            }
            .buttonStyle(DeskPressButtonStyle())
        }
    }

    private func activeBetSummary(_ bet: ValueBetResult) -> some View {
        let columns = [
            GridItem(.flexible(), spacing: 8),
            GridItem(.flexible(), spacing: 8)
        ]

        return LazyVGrid(columns: columns, spacing: 8) {
            summaryChip(label: "Offered Odds", value: viewModel.oddsFormat.format(decimalOdds: bet.decimalOdds))
            summaryChip(label: "True Win %", value: AppTheme.formatPercent(bet.winProbabilityPercent))
            summaryChip(
                label: "Edge",
                value: AppTheme.formatPercent(bet.edgePercent, signed: true),
                valueColor: bet.edgePercent > 0.05 ? AppTheme.emerald : (bet.edgePercent < -0.05 ? AppTheme.lossText : AppTheme.textPrimary)
            )
            summaryChip(label: "Starting Bankroll", value: AppTheme.formatWholeCurrency(Int(viewModel.simulationStartingBankroll)))
        }
    }

    private func summaryChip(label: String, value: String, valueColor: Color = AppTheme.textPrimary) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundColor(AppTheme.textSecondary)
            Text(value)
                .font(.subheadline.bold().monospacedDigit())
                .foregroundColor(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.canvas)
        .cornerRadius(AppTheme.CornerRadius.control)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                .stroke(AppTheme.hairline, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }

    private var sizingSelector: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Stake sizing")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary)

            DeskSegmentedControl(
                options: ValueBetSizingMode.allCases,
                selection: viewModel.varianceSizingMode,
                title: \.displayName,
                onSelect: { viewModel.varianceSizingMode = $0 }
            )
        }
    }

    private var horizonSelector: some View {
        let options = ValueBetSimulationConfig.betCountOptions.map { HorizonOption(count: $0) }
        return VStack(alignment: .leading, spacing: 6) {
            Text("Simulation length")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary)

            DeskSegmentedControl(
                options: options,
                selection: HorizonOption(count: viewModel.varianceBetCount),
                title: \.title,
                onSelect: { viewModel.varianceBetCount = $0.count }
            )
        }
    }

    @ViewBuilder
    private func resultSection(_ result: ValueBetSimulationResult, edgePercent: Double) -> some View {
        if result.skippedDueToNoEdge {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.title3)
                    .foregroundColor(AppTheme.emerald)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Capital preserved by Kelly sizing")
                        .font(.headline)
                        .foregroundColor(AppTheme.emerald)

                    Text("\(result.config.sizingMode.displayName) skipped all \(result.config.betCount) bets because expected value is zero or negative. Your \(AppTheme.formatCurrency(result.config.startingBankroll)) bankroll stayed intact. Switch to Fixed Stake to see what happens when betting without an edge.")
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.elevatedSurface)
            .cornerRadius(AppTheme.CornerRadius.control)
        } else {
            BankrollChartView(
                title: "How much variance does a \(AppTheme.formatPercent(edgePercent, signed: true)) edge face over \(result.completedBets) bets?",
                points: result.points,
                startingBankroll: result.config.startingBankroll,
                xAxisLabel: "Bets",
                animationTrigger: viewModel.varianceRunID,
                isInteractive: true,
                compactHeight: useWideSplit ? 250 : 200
            )

            let columns = [
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10)
            ]

            LazyVGrid(columns: columns, spacing: 10) {
                telemetryCard(
                    label: "Final Bankroll",
                    value: result.wentBankrupt
                        ? "$0.00"
                        : AppTheme.formatCurrency(result.finalBankroll),
                    detail: result.wentBankrupt
                        ? "Bankrupt at bet \(result.completedBets)"
                        : "Net \(AppTheme.formatCurrency(result.netProfit, signed: true))",
                    valueColor: result.netProfit >= 0 ? AppTheme.emerald : AppTheme.lossText
                )

                telemetryCard(
                    label: "Expected Trajectory",
                    value: AppTheme.formatCurrency(result.expectedFinalBankroll),
                    detail: "Theoretical EV curve",
                    valueColor: AppTheme.brass
                )

                telemetryCard(
                    label: "Max Drawdown",
                    value: AppTheme.formatPercent(result.maxDrawdownPercent),
                    detail: "\(AppTheme.formatCurrency(result.maxDrawdown)) peak-to-low",
                    valueColor: AppTheme.lossText
                )

                telemetryCard(
                    label: "Wins / Losses",
                    value: "\(result.wins) / \(result.losses)",
                    detail: "Worst skid: \(result.longestLossStreak) losses",
                    valueColor: AppTheme.textPrimary
                )
            }

            Text(varianceTakeaway(for: result, edgePercent: edgePercent))
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.elevatedSurface)
                .cornerRadius(AppTheme.CornerRadius.control)
        }
    }

    private func telemetryCard(label: String, value: String, detail: String, valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
            Text(value)
                .font(.title3.bold().monospacedDigit())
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
