import SwiftUI

struct ChallengeView: View {
    @ObservedObject var viewModel: ChallengeViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            let isWide = geometry.size.width >= AppTheme.Layout.wideBreakpoint

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    headerSection(isWide: isWide)

                    if viewModel.isCompleted {
                        completionSummaryView(isWide: isWide)
                    } else if isWide {
                        HStack(alignment: .top, spacing: 24) {
                            activeScenarioView
                                .frame(maxWidth: .infinity)

                            liveSessionLedger
                                .frame(width: 320)
                        }
                    } else {
                        VStack(spacing: 16) {
                            compactProgressStrip
                            activeScenarioView
                        }
                    }
                }
                .frame(maxWidth: AppTheme.Layout.maxWorkbenchWidth, alignment: .leading)
                .padding(.horizontal, isWide ? 32 : 18)
                .padding(.vertical, isWide ? 28 : 20)
                .frame(maxWidth: .infinity)
            }
        }
    }

    @ViewBuilder
    private func headerSection(isWide: Bool) -> some View {
        if isWide {
            HStack(alignment: .bottom, spacing: 24) {
                titleBlock
                Spacer(minLength: 16)
                oddsFormatPicker
                    .frame(width: 280)
            }
        } else {
            VStack(alignment: .leading, spacing: 14) {
                titleBlock
                oddsFormatPicker
            }
        }
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Spot the Value Bet")
                .font(AppTheme.Typography.editorialTitle(.largeTitle))
                .foregroundColor(AppTheme.textPrimary)

            Text("Decide whether to bet or pass across 8 illustrative lines. You are graded on expected value process separately from short-term luck.")
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var oddsFormatPicker: some View {
        DeskSegmentedControl(
            options: OddsFormat.allCases,
            selection: viewModel.oddsFormat,
            title: \.displayName,
            accessibilityLabelForOption: { "Display odds in \($0.displayName) format" },
            onSelect: { viewModel.oddsFormat = $0 }
        )
    }

    private var compactProgressStrip: some View {
        let summary = viewModel.summary
        return LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 14) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Round \(viewModel.progressText)")
                        .font(.caption.bold().monospacedDigit())
                        .foregroundColor(AppTheme.brass)
                    Spacer()
                    if !viewModel.records.isEmpty {
                        Text("Process \(summary.optimalDecisions)/\(summary.totalScenarios)")
                            .font(.caption.bold().monospacedDigit())
                            .foregroundColor(AppTheme.textPrimary)
                        Text("·")
                            .foregroundColor(AppTheme.textSecondary)
                            .accessibilityHidden(true)
                        Text("EV \(AppTheme.formatCurrency(summary.capturedExpectedValue, signed: true))")
                            .font(.caption.bold().monospacedDigit())
                            .foregroundColor(summary.capturedExpectedValue >= 0 ? AppTheme.emerald : AppTheme.lossText)
                    }
                }
                roundSlotsBar
            }
        }
    }

    private var liveSessionLedger: some View {
        let summary = viewModel.summary

        return LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 20) {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Session Ledger")
                            .font(AppTheme.Typography.editorialHeadline(.title3))
                            .foregroundColor(AppTheme.textPrimary)
                        Spacer()
                        Text(viewModel.progressText)
                            .font(.caption.bold().monospacedDigit())
                            .foregroundColor(AppTheme.brass)
                    }

                    roundSlotsBar
                }

                BrassLedgerRule(highlightWidth: 36)

                VStack(spacing: 10) {
                    ledgerMetricBox(
                        label: "Optimal EV Process",
                        value: viewModel.records.isEmpty
                            ? "0 / 0"
                            : "\(summary.optimalDecisions) / \(summary.totalScenarios)",
                        detail: viewModel.records.isEmpty
                            ? "No decisions recorded yet"
                            : "\(AppTheme.formatPercent(summary.accuracyPercent, decimals: 0)) accuracy",
                        valueColor: viewModel.records.isEmpty
                            ? AppTheme.textSecondary
                            : (summary.accuracyPercent >= 75 ? AppTheme.emerald : AppTheme.brass)
                    )

                    HStack(spacing: 10) {
                        ledgerMetricBox(
                            label: "Captured EV",
                            value: AppTheme.formatCurrency(summary.capturedExpectedValue, signed: true),
                            detail: "Math edge",
                            valueColor: summary.capturedExpectedValue >= 0 ? AppTheme.emerald : AppTheme.lossText
                        )

                        ledgerMetricBox(
                            label: "Simulated Luck",
                            value: AppTheme.formatCurrency(summary.simulatedNetProfit, signed: true),
                            detail: "Short-term P/L",
                            valueColor: summary.simulatedNetProfit >= 0 ? AppTheme.emerald : AppTheme.lossText
                        )
                    }
                }

                if !viewModel.records.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Decisions so far")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppTheme.textSecondary)

                        VStack(spacing: 6) {
                            ForEach(viewModel.records.reversed()) { record in
                                HStack(spacing: 8) {
                                    Image(systemName: record.isOptimalDecision ? "checkmark.circle.fill" : "xmark.circle.fill")
                                        .font(.caption)
                                        .foregroundColor(record.isOptimalDecision ? AppTheme.emerald : AppTheme.lossText)
                                        .accessibilityHidden(true)

                                    Text(record.scenario.title)
                                        .font(.caption.weight(.medium))
                                        .foregroundColor(AppTheme.textPrimary)
                                        .lineLimit(1)

                                    Spacer(minLength: 4)

                                    Text(record.userDecision.displayName)
                                        .font(.caption2.weight(.semibold))
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                                .padding(.vertical, 6)
                                .padding(.horizontal, 10)
                                .background(AppTheme.canvas)
                                .cornerRadius(AppTheme.CornerRadius.control - 2)
                                .accessibilityElement(children: .combine)
                            }
                        }
                    }
                }
            }
        }
    }

    private var roundSlotsBar: some View {
        HStack(spacing: 5) {
            ForEach(0..<viewModel.scenarios.count, id: \.self) { index in
                let color: Color = {
                    if index < viewModel.records.count {
                        return viewModel.records[index].isOptimalDecision ? AppTheme.emerald : AppTheme.lossText
                    }
                    if index == viewModel.currentIndex && !viewModel.isCompleted {
                        return AppTheme.brass
                    }
                    return AppTheme.hairline
                }()

                RoundedRectangle(cornerRadius: 2)
                    .fill(color)
                    .frame(height: index == viewModel.currentIndex && !viewModel.isCompleted ? 6 : 4)
            }
        }
        .accessibilityHidden(true)
    }

    private func ledgerMetricBox(label: String, value: String, detail: String, valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundColor(AppTheme.textSecondary)
            Text(value)
                .font(.headline.monospacedDigit())
                .foregroundColor(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(detail)
                .font(.caption2)
                .foregroundColor(AppTheme.textSecondary)
                .lineLimit(1)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.elevatedSurface)
        .cornerRadius(AppTheme.CornerRadius.control)
        .accessibilityElement(children: .combine)
    }

    private var activeScenarioView: some View {
        let scenario = viewModel.currentScenario

        return LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 24) {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 8) {
                    Text("Scenario \(viewModel.progressText)")
                        .font(.caption.bold().monospacedDigit())
                        .foregroundColor(AppTheme.brass)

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
                        .font(AppTheme.Typography.editorialTitle(.title2))
                        .foregroundColor(AppTheme.textPrimary)

                    Text(scenario.prompt)
                        .font(.body)
                        .lineSpacing(4)
                        .foregroundColor(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                HStack(alignment: .top, spacing: 12) {
                    scenarioMetric(
                        label: "Offered Odds",
                        value: viewModel.oddsFormat.format(decimalOdds: scenario.decimalOdds),
                        valueColor: AppTheme.brass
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
                .padding(16)
                .background(AppTheme.canvas)
                .cornerRadius(AppTheme.CornerRadius.control)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                        .stroke(AppTheme.hairline, lineWidth: 1)
                )

                if let answer = viewModel.currentAnswer {
                    feedbackSection(for: answer)
                } else {
                    decisionButtons(for: scenario)
                }
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: viewModel.currentAnswer?.id)
    }

    private func scenarioMetric(label: String, value: String, valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .serif).monospacedDigit())
                .foregroundColor(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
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
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(AppTheme.emerald)
                    .cornerRadius(AppTheme.CornerRadius.control)
            }
            .buttonStyle(DeskPressButtonStyle())
            .keyboardShortcut("b", modifiers: [])
            .accessibilityLabel("Place a \(AppTheme.formatWholeCurrency(Int(scenario.stake))) bet on this scenario")

            Button {
                viewModel.submit(decision: .pass)
            } label: {
                Text("Pass")
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(AppTheme.elevatedSurface)
                    .cornerRadius(AppTheme.CornerRadius.control)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                            .stroke(AppTheme.border, lineWidth: 1)
                    )
            }
            .buttonStyle(DeskPressButtonStyle())
            .keyboardShortcut("p", modifiers: [])
            .accessibilityLabel("Pass on this scenario")
        }
    }

    private func feedbackSection(for answer: ChallengeAnswerRecord) -> some View {
        let scenario = answer.scenario
        let verdictColor = answer.isOptimalDecision ? AppTheme.emerald : AppTheme.lossText
        let verdictIcon = answer.isOptimalDecision ? "checkmark.circle.fill" : "exclamationmark.triangle.fill"

        return VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    Image(systemName: verdictIcon)
                        .font(.title3)
                        .foregroundColor(verdictColor)
                        .accessibilityHidden(true)
                    Text(answer.verdictTitle)
                        .font(.headline)
                        .foregroundColor(verdictColor)
                    Spacer()
                    Text("EV \(AppTheme.formatCurrency(scenario.expectedValue, signed: true))")
                        .font(.subheadline.bold().monospacedDigit())
                        .foregroundColor(scenario.expectedValue > 0.005 ? AppTheme.emerald : (scenario.expectedValue < -0.005 ? AppTheme.lossText : AppTheme.textPrimary))
                }

                ProbabilityEdgeGauge(
                    impliedPercent: scenario.impliedProbabilityPercent,
                    truePercent: scenario.trueProbabilityPercent
                )

                Text(scenario.explanation)
                    .font(.subheadline)
                    .lineSpacing(3)
                    .foregroundColor(AppTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "die.face.5")
                        .font(.caption)
                        .foregroundColor(AppTheme.brass)
                        .padding(.top, 2)
                        .accessibilityHidden(true)
                    Text(answer.luckNote)
                        .font(.footnote)
                        .foregroundColor(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.canvas)
                .cornerRadius(AppTheme.CornerRadius.control - 2)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.elevatedSurface)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                    .stroke(verdictColor.opacity(0.45), lineWidth: 1)
            )

            Button {
                viewModel.advance()
            } label: {
                Text(viewModel.isLastScenario ? "View Final Scorecard" : "Next Scenario")
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(AppTheme.crimson)
                    .cornerRadius(AppTheme.CornerRadius.control)
            }
            .buttonStyle(DeskPressButtonStyle())
            .keyboardShortcut(.return, modifiers: [])
        }
    }

    private func completionSummaryView(isWide: Bool) -> some View {
        let summary = viewModel.summary

        return VStack(alignment: .leading, spacing: 20) {
            LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.brass.opacity(0.45), padding: 24) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Challenge Complete")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(AppTheme.brass)
                            Text(summary.gradeHeadline)
                                .font(AppTheme.Typography.editorialTitle(.title))
                                .foregroundColor(AppTheme.textPrimary)
                        }
                        Spacer()
                        Text("\(summary.optimalDecisions)/\(summary.totalScenarios)")
                            .font(.system(size: 36, weight: .bold, design: .serif).monospacedDigit())
                            .foregroundColor(summary.accuracyPercent >= 75 ? AppTheme.emerald : AppTheme.brass)
                    }

                    Text("You made \(summary.optimalDecisions) of \(summary.totalScenarios) optimal EV decisions (\(AppTheme.formatPercent(summary.accuracyPercent))). Notice how short-term simulated profit can swing away from your mathematical edge over just 8 trials.")
                        .font(.subheadline)
                        .lineSpacing(3)
                        .foregroundColor(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)

                    let columns = isWide
                        ? [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
                        : [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

                    LazyVGrid(columns: columns, spacing: 10) {
                        ledgerMetricBox(
                            label: "EV Process Score",
                            value: AppTheme.formatPercent(summary.accuracyPercent, decimals: 0),
                            detail: "\(summary.optimalDecisions) of \(summary.totalScenarios) optimal",
                            valueColor: summary.accuracyPercent >= 75 ? AppTheme.emerald : AppTheme.brass
                        )

                        ledgerMetricBox(
                            label: "Bets / Passes",
                            value: "\(summary.betsPlaced) / \(summary.passesMade)",
                            detail: "Selection split",
                            valueColor: AppTheme.textPrimary
                        )

                        ledgerMetricBox(
                            label: "Captured EV",
                            value: AppTheme.formatCurrency(summary.capturedExpectedValue, signed: true),
                            detail: "Max available \(AppTheme.formatCurrency(summary.maxPossibleExpectedValue, signed: true))",
                            valueColor: summary.capturedExpectedValue >= 0 ? AppTheme.emerald : AppTheme.lossText
                        )

                        ledgerMetricBox(
                            label: "Simulated P/L",
                            value: AppTheme.formatCurrency(summary.simulatedNetProfit, signed: true),
                            detail: "8-bet variance",
                            valueColor: summary.simulatedNetProfit >= 0 ? AppTheme.emerald : AppTheme.lossText
                        )
                    }

                    Button {
                        viewModel.restart()
                    } label: {
                        Text("Play Another 8-Round Audit")
                            .font(.headline)
                            .foregroundColor(AppTheme.canvas)
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .background(AppTheme.emerald)
                            .cornerRadius(AppTheme.CornerRadius.control)
                    }
                    .buttonStyle(DeskPressButtonStyle())
                }
            }

            LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Round-by-Round Audit")
                        .font(AppTheme.Typography.editorialHeadline(.title3))
                        .foregroundColor(AppTheme.textPrimary)

                    VStack(spacing: 8) {
                        ForEach(viewModel.records) { record in
                            HStack(spacing: 12) {
                                Image(systemName: record.isOptimalDecision ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundColor(record.isOptimalDecision ? AppTheme.emerald : AppTheme.lossText)
                                    .accessibilityHidden(true)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(record.scenario.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundColor(AppTheme.textPrimary)
                                    Text("Chose \(record.userDecision.displayName) · Optimal: \(record.scenario.optimalDecision.displayName)")
                                        .font(.caption)
                                        .foregroundColor(AppTheme.textSecondary)
                                }

                                Spacer(minLength: 8)

                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("EV \(AppTheme.formatCurrency(record.scenario.expectedValue, signed: true))")
                                        .font(.subheadline.bold().monospacedDigit())
                                        .foregroundColor(record.scenario.expectedValue > 0.005 ? AppTheme.emerald : AppTheme.lossText)
                                    if record.userDecision == .bet {
                                        Text("Sim \(AppTheme.formatCurrency(record.simulatedNetProfit, signed: true))")
                                            .font(.caption2.monospacedDigit())
                                            .foregroundColor(AppTheme.textSecondary)
                                    }
                                }
                            }
                            .padding(.vertical, 10)
                            .padding(.horizontal, 12)
                            .background(AppTheme.canvas)
                            .cornerRadius(AppTheme.CornerRadius.control)
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
            }
        }
    }
}
