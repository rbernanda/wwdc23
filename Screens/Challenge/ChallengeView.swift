import SwiftUI

struct ChallengeView: View {
    @ObservedObject var viewModel: ChallengeViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerSection

                if viewModel.isCompleted {
                    completionSummaryView
                } else {
                    activeScenarioView
                }
            }
            .frame(maxWidth: AppTheme.Layout.readableMaxWidth, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.vertical, 28)
            .frame(maxWidth: .infinity)
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Spot the Value Bet")
                    .font(.largeTitle.bold())
                    .foregroundColor(AppTheme.textPrimary)

                Spacer()

                if !viewModel.records.isEmpty && !viewModel.isCompleted {
                    let correct = viewModel.records.filter(\.isOptimalDecision).count
                    Text("Process: \(correct)/\(viewModel.records.count)")
                        .font(.subheadline.bold().monospacedDigit())
                        .foregroundColor(AppTheme.amber)
                }
            }

            Text("Decide whether to bet or pass on 8 illustrative lines. You are graded on expected value process, not short-term luck.")
                .font(.body)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            oddsFormatPicker
        }
    }

    private var oddsFormatPicker: some View {
        HStack(spacing: 8) {
            ForEach(OddsFormat.allCases) { format in
                let isSelected = viewModel.oddsFormat == format
                Button {
                    viewModel.oddsFormat = format
                } label: {
                    HStack(spacing: 5) {
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.caption2.bold())
                                .accessibilityHidden(true)
                        }
                        Text(format.displayName)
                            .font(.caption.bold())
                    }
                    .foregroundColor(isSelected ? AppTheme.canvas : AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                    .background(isSelected ? AppTheme.amber : AppTheme.surface)
                    .cornerRadius(AppTheme.CornerRadius.control)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                            .stroke(isSelected ? AppTheme.amber : AppTheme.border, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Display odds in \(format.displayName) format")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }

    private var activeScenarioView: some View {
        let scenario = viewModel.currentScenario

        return VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Scenario \(viewModel.progressText)")
                    .font(.caption.bold().monospacedDigit())
                    .foregroundColor(AppTheme.amber)

                Text("·")
                    .foregroundColor(AppTheme.textSecondary)
                    .accessibilityHidden(true)

                Text(scenario.category)
                    .font(.caption.weight(.medium))
                    .foregroundColor(AppTheme.textSecondary)

                Spacer()
            }

            VStack(alignment: .leading, spacing: 10) {
                Text(scenario.title)
                    .font(.title2.bold())
                    .foregroundColor(AppTheme.textPrimary)

                Text(scenario.prompt)
                    .font(.body)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(alignment: .top, spacing: 12) {
                scenarioMetric(
                    label: "Offered Odds",
                    value: viewModel.oddsFormat.format(decimalOdds: scenario.decimalOdds),
                    valueColor: AppTheme.amber
                )
                scenarioMetric(
                    label: "True Win %",
                    value: AppTheme.formatPercent(scenario.trueProbabilityPercent),
                    valueColor: AppTheme.textPrimary
                )
                scenarioMetric(
                    label: "Stake",
                    value: AppTheme.formatWholeCurrency(Int(scenario.stake)),
                    valueColor: AppTheme.textPrimary
                )
            }
            .padding(.vertical, 12)
            .overlay(Rectangle().fill(AppTheme.border.opacity(0.4)).frame(height: 1), alignment: .top)
            .overlay(Rectangle().fill(AppTheme.border.opacity(0.4)).frame(height: 1), alignment: .bottom)

            if let answer = viewModel.currentAnswer {
                feedbackSection(for: answer)
            } else {
                decisionButtons(for: scenario)
            }
        }
        .padding(20)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.CornerRadius.card)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.card)
                .stroke(AppTheme.border, lineWidth: 1)
        )
        .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: viewModel.currentAnswer?.id)
    }

    private func scenarioMetric(label: String, value: String, valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
            Text(value)
                .font(.title3.bold().monospacedDigit())
                .foregroundColor(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func decisionButtons(for scenario: ChallengeScenario) -> some View {
        HStack(spacing: 12) {
            Button {
                viewModel.submit(decision: .bet)
            } label: {
                Text("Bet \(AppTheme.formatWholeCurrency(Int(scenario.stake)))")
                    .font(.headline)
                    .foregroundColor(AppTheme.canvas)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(AppTheme.emerald)
                    .cornerRadius(AppTheme.CornerRadius.control)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Place a \(AppTheme.formatWholeCurrency(Int(scenario.stake))) bet on this scenario")

            Button {
                viewModel.submit(decision: .pass)
            } label: {
                Text("Pass")
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(AppTheme.elevatedSurface)
                    .cornerRadius(AppTheme.CornerRadius.control)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                            .stroke(AppTheme.border, lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Pass on this scenario")
        }
    }

    private func feedbackSection(for answer: ChallengeAnswerRecord) -> some View {
        let scenario = answer.scenario
        let verdictColor = answer.isOptimalDecision ? AppTheme.emerald : AppTheme.lossText
        let verdictIcon = answer.isOptimalDecision ? "checkmark.circle.fill" : "exclamationmark.triangle.fill"

        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: verdictIcon)
                        .foregroundColor(verdictColor)
                        .accessibilityHidden(true)
                    Text(answer.verdictTitle)
                        .font(.headline)
                        .foregroundColor(verdictColor)
                }

                HStack(spacing: 12) {
                    breakdownItem(
                        label: "Break-even",
                        value: AppTheme.formatPercent(scenario.impliedProbabilityPercent),
                        color: AppTheme.textPrimary
                    )
                    breakdownItem(
                        label: "Edge",
                        value: AppTheme.formatPercent(scenario.edgePercent, signed: true),
                        color: scenario.edgePercent > 0.05 ? AppTheme.emerald : (scenario.edgePercent < -0.05 ? AppTheme.lossText : AppTheme.textPrimary)
                    )
                    breakdownItem(
                        label: "EV on $100",
                        value: AppTheme.formatCurrency(scenario.expectedValue, signed: true),
                        color: scenario.expectedValue > 0.005 ? AppTheme.emerald : (scenario.expectedValue < -0.005 ? AppTheme.lossText : AppTheme.textPrimary)
                    )
                }

                Text(scenario.explanation)
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(answer.luckNote)
                    .font(.footnote)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.elevatedSurface)
            .cornerRadius(AppTheme.CornerRadius.control)

            Button {
                viewModel.advance()
            } label: {
                Text(viewModel.isLastScenario ? "View Results" : "Next Scenario")
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(AppTheme.crimson)
                    .cornerRadius(AppTheme.CornerRadius.control)
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.return, modifiers: [])
        }
    }

    private func breakdownItem(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundColor(AppTheme.textSecondary)
            Text(value)
                .font(.subheadline.bold().monospacedDigit())
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var completionSummaryView: some View {
        let summary = viewModel.summary

        return VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text(summary.gradeHeadline)
                    .font(.title2.bold())
                    .foregroundColor(AppTheme.textPrimary)

                Text("You made \(summary.optimalDecisions) of \(summary.totalScenarios) optimal EV decisions (\(AppTheme.formatPercent(summary.accuracyPercent))).")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(spacing: 0) {
                summaryRow(
                    label: "Optimal EV Decisions",
                    value: "\(summary.optimalDecisions) / \(summary.totalScenarios)",
                    valueColor: summary.accuracyPercent >= 75 ? AppTheme.emerald : AppTheme.amber
                )
                dividerLine
                summaryRow(
                    label: "Bets Placed / Passed",
                    value: "\(summary.betsPlaced) / \(summary.passesMade)",
                    valueColor: AppTheme.textPrimary
                )
                dividerLine
                summaryRow(
                    label: "Captured EV vs. Max Available",
                    value: "\(AppTheme.formatCurrency(summary.capturedExpectedValue, signed: true)) / \(AppTheme.formatCurrency(summary.maxPossibleExpectedValue, signed: true))",
                    valueColor: summary.capturedExpectedValue >= 0 ? AppTheme.emerald : AppTheme.lossText
                )
                dividerLine
                summaryRow(
                    label: "Simulated Short-Term Net P/L",
                    value: AppTheme.formatCurrency(summary.simulatedNetProfit, signed: true),
                    valueColor: summary.simulatedNetProfit >= 0 ? AppTheme.emerald : AppTheme.lossText
                )
            }
            .padding(.horizontal, 16)
            .background(AppTheme.surface)
            .cornerRadius(AppTheme.CornerRadius.card)

            Text("Notice how short-term simulated profit can swing above or below your captured EV over just 8 bets. Disciplined bettors judge decisions by expected value, not a single match result.")
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 8) {
                Text("Round Breakdown")
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary)

                ForEach(viewModel.records) { record in
                    HStack(spacing: 10) {
                        Image(systemName: record.isOptimalDecision ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundColor(record.isOptimalDecision ? AppTheme.emerald : AppTheme.lossText)
                            .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(record.scenario.title)
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(AppTheme.textPrimary)
                            Text("You chose \(record.userDecision.displayName) · Optimal: \(record.scenario.optimalDecision.displayName)")
                                .font(.caption)
                                .foregroundColor(AppTheme.textSecondary)
                        }

                        Spacer(minLength: 8)

                        Text(AppTheme.formatCurrency(record.scenario.expectedValue, signed: true))
                            .font(.subheadline.bold().monospacedDigit())
                            .foregroundColor(record.scenario.expectedValue > 0.005 ? AppTheme.emerald : AppTheme.lossText)
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(AppTheme.surface)
                    .cornerRadius(AppTheme.CornerRadius.control)
                    .accessibilityElement(children: .combine)
                }
            }

            Button {
                viewModel.restart()
            } label: {
                Text("Play Again")
                    .font(.headline)
                    .foregroundColor(AppTheme.canvas)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(AppTheme.emerald)
                    .cornerRadius(AppTheme.CornerRadius.control)
            }
            .buttonStyle(.plain)
        }
    }

    private var dividerLine: some View {
        Rectangle()
            .fill(AppTheme.border.opacity(0.35))
            .frame(height: 1)
    }

    private func summaryRow(label: String, value: String, valueColor: Color) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
            Spacer(minLength: 10)
            Text(value)
                .font(.subheadline.bold().monospacedDigit())
                .foregroundColor(valueColor)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}
