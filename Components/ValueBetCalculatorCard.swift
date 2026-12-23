import SwiftUI

struct ValueBetCalculatorCard: View {
    @ObservedObject var viewModel: ValueBetViewModel
    var showResetButton: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 12) {
                inputField(
                    label: "Stake ($)",
                    iconName: "dollarsign",
                    placeholder: "100",
                    text: $viewModel.stake
                )

                inputField(
                    label: "Decimal odds offered by the bookmaker",
                    iconName: "arrow.up.right",
                    placeholder: "2.10",
                    text: $viewModel.odds
                )

                inputField(
                    label: "Your estimated true probability (%)",
                    iconName: "percent",
                    placeholder: "50",
                    text: $viewModel.probability
                )
            }

            resultSection

            if showResetButton && viewModel.hasAnyInput {
                Button(action: viewModel.reset) {
                    Label("Clear fields", systemImage: "xmark.circle")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(AppTheme.textSecondary)
                        .frame(minHeight: AppTheme.Layout.minimumTapTarget)
                }
                .buttonStyle(.plain)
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

    private func inputField(
        label: String,
        iconName: String,
        placeholder: String,
        text: Binding<String>
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.subheadline.weight(.medium))
                .foregroundColor(AppTheme.textPrimary)

            HStack(spacing: 10) {
                Image(systemName: iconName)
                    .foregroundColor(AppTheme.amber)
                    .frame(width: 20)
                    .accessibilityHidden(true)

                TextField(placeholder, text: text)
                    .keyboardType(.decimalPad)
                    .foregroundColor(AppTheme.textPrimary)
                    .accessibilityLabel(label)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: AppTheme.Layout.minimumTapTarget)
            .background(AppTheme.elevatedSurface)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                    .stroke(AppTheme.border, lineWidth: 1)
            )
        }
    }

    @ViewBuilder
    private var resultSection: some View {
        switch viewModel.evaluation {
        case .incomplete:
            Text("Enter a stake, decimal odds above 1.00, and a probability from 0% to 100% to calculate expected value.")
                .font(.footnote)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            resultBanner(
                title: "Expected Value",
                valueText: "$0.00",
                backgroundColor: AppTheme.elevatedSurface,
                foregroundColor: AppTheme.textPrimary,
                showsBorder: true
            )

        case .invalid(let errors):
            VStack(alignment: .leading, spacing: 6) {
                ForEach(errors) { error in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(AppTheme.lossText)
                            .accessibilityHidden(true)
                        Text(error.message)
                            .font(.footnote)
                            .foregroundColor(AppTheme.lossText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .accessibilityElement(children: .combine)

            resultBanner(
                title: "Expected Value",
                valueText: "Check inputs",
                backgroundColor: AppTheme.elevatedSurface,
                foregroundColor: AppTheme.lossText,
                showsBorder: true
            )

        case .calculated(let result):
            VStack(alignment: .leading, spacing: 8) {
                Text(summaryText(for: result))
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(
                    "Implied odds: \(String(format: "%.1f", result.impliedProbabilityPercent))% · Your estimate: \(String(format: "%.1f", result.winProbabilityPercent))%"
                )
                .font(.footnote.monospacedDigit())
                .foregroundColor(AppTheme.textSecondary)
            }

            resultBanner(
                title: bannerTitle(for: result),
                valueText: AppTheme.formatCurrency(result.expectedValue, signed: true),
                backgroundColor: bannerBackground(for: result),
                foregroundColor: bannerForeground(for: result),
                showsBorder: !result.isPositiveValue && !result.isNegativeValue
            )
        }
    }

    private func resultBanner(
        title: String,
        valueText: String,
        backgroundColor: Color,
        foregroundColor: Color,
        showsBorder: Bool
    ) -> some View {
        HStack {
            Text(title)
                .font(.headline)
            Spacer()
            Text(valueText)
                .font(.headline.monospacedDigit())
        }
        .foregroundColor(foregroundColor)
        .padding(.horizontal, 16)
        .frame(minHeight: 48)
        .background(backgroundColor)
        .cornerRadius(AppTheme.CornerRadius.control)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                .stroke(showsBorder ? AppTheme.border : Color.clear, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }

    private func bannerTitle(for result: ValueBetResult) -> String {
        if result.isPositiveValue {
            return "Positive Value Bet"
        }
        if result.isNegativeValue {
            return "Negative Value Bet"
        }
        return "Fair Odds"
    }

    private func bannerBackground(for result: ValueBetResult) -> Color {
        if result.isPositiveValue {
            return AppTheme.emerald
        }
        if result.isNegativeValue {
            return AppTheme.crimson
        }
        return AppTheme.elevatedSurface
    }

    private func bannerForeground(for result: ValueBetResult) -> Color {
        result.isPositiveValue ? AppTheme.canvas : AppTheme.textPrimary
    }

    private func summaryText(for result: ValueBetResult) -> String {
        let formattedStake = AppTheme.formatCurrency(result.stake)
        let formattedAbsEV = AppTheme.formatCurrency(abs(result.expectedValue))
        if result.isPositiveValue {
            return "For every \(formattedStake) bet, you can expect to gain \(formattedAbsEV) on average."
        }
        if result.isNegativeValue {
            return "For every \(formattedStake) bet, you can expect to lose \(formattedAbsEV) on average."
        }
        return "For every \(formattedStake) bet, you can expect to break even ($0.00) on average."
    }
}
