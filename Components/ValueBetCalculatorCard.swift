import SwiftUI

struct ValueBetCalculatorCard: View {
    private enum InputField: Hashable {
        case stake
        case odds
        case probability
    }

    @ObservedObject var viewModel: ValueBetViewModel
    var showResetButton: Bool = true
    @FocusState private var focusedField: InputField?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !viewModel.presets.isEmpty {
                presetSection
            }

            VStack(alignment: .leading, spacing: 12) {
                inputField(
                    label: "Stake ($)",
                    iconName: "dollarsign",
                    placeholder: "100",
                    field: .stake,
                    text: $viewModel.stake
                )

                inputField(
                    label: "Decimal odds offered by the bookmaker",
                    iconName: "arrow.up.right",
                    placeholder: "2.10",
                    field: .odds,
                    text: $viewModel.odds
                )

                inputField(
                    label: "Your estimated true probability (%)",
                    iconName: "percent",
                    placeholder: "50",
                    field: .probability,
                    text: $viewModel.probability
                )
            }

            resultSection

            if showResetButton && viewModel.hasAnyInput {
                Button {
                    focusedField = nil
                    viewModel.reset()
                } label: {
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
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    focusedField = nil
                }
            }
        }
    }

    private var presetSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Try a scenario")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.presets) { preset in
                        let isActive = viewModel.isPresetActive(preset)
                        Button {
                            focusedField = nil
                            viewModel.applyPreset(preset)
                        } label: {
                            HStack(spacing: 6) {
                                if isActive {
                                    Image(systemName: "checkmark")
                                        .font(.caption2.bold())
                                        .accessibilityHidden(true)
                                }
                                Text(preset.title)
                                    .font(.caption.weight(.semibold))
                                    .lineLimit(1)
                            }
                            .foregroundColor(isActive ? AppTheme.canvas : AppTheme.textPrimary)
                            .padding(.horizontal, 12)
                            .frame(minHeight: AppTheme.Layout.minimumTapTarget)
                            .background(isActive ? AppTheme.amber : AppTheme.elevatedSurface)
                            .cornerRadius(AppTheme.CornerRadius.control)
                            .overlay(
                                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                                    .stroke(isActive ? AppTheme.amber : AppTheme.border, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Load scenario: \(preset.title)")
                        .accessibilityValue("Stake $\(preset.stake), odds \(preset.odds), probability \(preset.probability)%")
                        .accessibilityAddTraits(isActive ? .isSelected : [])
                    }
                }
            }
        }
    }

    private func inputField(
        label: String,
        iconName: String,
        placeholder: String,
        field: InputField,
        text: Binding<String>
    ) -> some View {
        let isFocused = focusedField == field

        return VStack(alignment: .leading, spacing: 6) {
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
                    .focused($focusedField, equals: field)
                    .accessibilityLabel(label)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: AppTheme.Layout.minimumTapTarget)
            .background(AppTheme.elevatedSurface)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                    .stroke(isFocused ? AppTheme.amber : AppTheme.border, lineWidth: isFocused ? 2 : 1)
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
            VStack(alignment: .leading, spacing: 12) {
                Text(summaryText(for: result))
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                metricsRow(for: result)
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

    private func metricsRow(for result: ValueBetResult) -> some View {
        HStack(alignment: .top, spacing: 12) {
            metricColumn(
                label: "Break-even",
                value: AppTheme.formatPercent(result.impliedProbabilityPercent),
                valueColor: AppTheme.textPrimary
            )

            metricColumn(
                label: "Your Edge",
                value: AppTheme.formatPercent(result.edgePercent, signed: true),
                valueColor: signedMetricColor(result.edgePercent)
            )

            metricColumn(
                label: "EV ROI",
                value: AppTheme.formatPercent(result.roiPercent, signed: true),
                valueColor: signedMetricColor(result.roiPercent)
            )
        }
        .padding(.vertical, 10)
        .overlay(
            Rectangle()
                .fill(AppTheme.border.opacity(0.4))
                .frame(height: 1),
            alignment: .top
        )
        .overlay(
            Rectangle()
                .fill(AppTheme.border.opacity(0.4))
                .frame(height: 1),
            alignment: .bottom
        )
    }

    private func metricColumn(label: String, value: String, valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
            Text(value)
                .font(.subheadline.bold().monospacedDigit())
                .foregroundColor(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func signedMetricColor(_ value: Double) -> Color {
        if value > 0.05 {
            return AppTheme.emerald
        }
        if value < -0.05 {
            return AppTheme.lossText
        }
        return AppTheme.textPrimary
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
