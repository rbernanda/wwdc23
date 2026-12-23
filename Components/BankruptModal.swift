import SwiftUI

struct BankruptModal: View {
    @Environment(\.dismiss) private var dismiss
    let stats: RouletteSessionStats
    let isBankrupt: Bool
    let onRestart: () -> Void

    init(
        stats: RouletteSessionStats = RouletteSessionStats.compute(from: []),
        isBankrupt: Bool = true,
        onRestart: @escaping () -> Void
    ) {
        self.stats = stats
        self.isBankrupt = isBankrupt
        self.onRestart = onRestart
    }

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text(isBankrupt ? "Your balance reached $0" : "Session Summary")
                    .font(AppTheme.Typography.editorialTitle(.title2))
                    .foregroundColor(AppTheme.textPrimary)

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .foregroundColor(AppTheme.textPrimary)
                        .frame(
                            width: AppTheme.Layout.minimumTapTarget,
                            height: AppTheme.Layout.minimumTapTarget
                        )
                        .background(AppTheme.surface)
                        .cornerRadius(AppTheme.CornerRadius.control)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                                .stroke(AppTheme.hairline, lineWidth: 1)
                        )
                }
                .buttonStyle(DeskPressButtonStyle())
                .accessibilityLabel("Close session summary")
                .keyboardShortcut(.cancelAction)
            }

            BrassLedgerRule(highlightWidth: 48)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if stats.totalSpins == 0 {
                        Text("No spins recorded yet. Place a wager and spin the wheel to compare your results against expected value.")
                            .font(.body)
                            .foregroundColor(AppTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text(
                            isBankrupt
                                ? "Here is how your session compared to the table's mathematical house edge."
                                : "Compare your actual results against what the wheel probabilities predicted."
                        )
                        .font(.body)
                        .foregroundColor(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)

                        metricsPanel

                        Text(mathTakeaway)
                            .font(.subheadline)
                            .lineSpacing(3)
                            .foregroundColor(AppTheme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(AppTheme.elevatedSurface)
                            .cornerRadius(AppTheme.CornerRadius.control)
                    }
                }
            }

            HStack(spacing: 12) {
                if isBankrupt || stats.totalSpins > 0 {
                    Button {
                        onRestart()
                        dismiss()
                    } label: {
                        Text("Restart Table")
                            .font(.headline)
                            .foregroundColor(AppTheme.canvas)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(AppTheme.emerald)
                            .cornerRadius(AppTheme.CornerRadius.control)
                    }
                    .buttonStyle(DeskPressButtonStyle())
                }

                Button {
                    dismiss()
                } label: {
                    Text("Close")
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
                .buttonStyle(DeskPressButtonStyle())
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.canvas.ignoresSafeArea())
    }

    private var metricsPanel: some View {
        VStack(spacing: 0) {
            metricRow(label: "Total Spins", value: "\(stats.totalSpins)", valueColor: AppTheme.textPrimary)
            dividerLine
            metricRow(
                label: "Total Wagered",
                value: AppTheme.formatWholeCurrency(stats.totalWagered),
                valueColor: AppTheme.textPrimary
            )
            dividerLine
            metricRow(
                label: "Actual Net Result",
                value: AppTheme.formatWholeCurrency(stats.actualNetProfit, signed: true),
                valueColor: actualResultColor
            )
            dividerLine
            metricRow(
                label: "Theoretical Expected Loss",
                value: AppTheme.formatCurrency(stats.expectedNetProfit, signed: true),
                valueColor: AppTheme.lossText
            )
            dividerLine
            metricRow(
                label: "Win / Break even / Loss",
                value: "\(stats.winCount) / \(stats.pushCount) / \(stats.lossCount)",
                valueColor: AppTheme.textPrimary
            )

            if let longest = stats.longestColorStreak {
                dividerLine
                metricRow(
                    label: "Longest Color Streak",
                    value: "\(longest.length) \(longest.color.displayName) in a row",
                    valueColor: AppTheme.brass
                )
            }
        }
        .padding(.horizontal, 16)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.CornerRadius.card)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.card)
                .stroke(AppTheme.hairline, lineWidth: 1)
        )
    }

    private var dividerLine: some View {
        Rectangle()
            .fill(AppTheme.hairline)
            .frame(height: 1)
    }

    private func metricRow(label: String, value: String, valueColor: Color) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
            Spacer(minLength: 12)
            Text(value)
                .font(.subheadline.bold().monospacedDigit())
                .foregroundColor(valueColor)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    private var actualResultColor: Color {
        if stats.actualNetProfit > 0 { return AppTheme.emerald }
        if stats.actualNetProfit < 0 { return AppTheme.lossText }
        return AppTheme.textPrimary
    }

    private var mathTakeaway: String {
        let wageredText = AppTheme.formatWholeCurrency(stats.totalWagered)
        let expectedText = AppTheme.formatCurrency(stats.expectedNetProfit, signed: true)
        let actualText = AppTheme.formatWholeCurrency(stats.actualNetProfit, signed: true)

        if stats.varianceFromExpected > 0.5 {
            let aheadText = AppTheme.formatCurrency(stats.varianceFromExpected, signed: true)
            return "Across \(wageredText) wagered, the table math predicted \(expectedText) on average. You finished \(aheadText) ahead of expectation (\(actualText)) due to short-term variance. Over more spins, the house edge pulls the average back down."
        }
        return "Across \(wageredText) wagered, the table math predicted \(expectedText) on average, and your actual net result was \(actualText). Every spin starts below break-even regardless of past outcomes."
    }
}
