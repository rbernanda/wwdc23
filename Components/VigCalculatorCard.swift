import SwiftUI

struct VigCalculatorCard: View {
    private enum VigField: Hashable {
        case sideA
        case sideB
        case sideC
    }

    @ObservedObject var viewModel: ValueBetViewModel
    @FocusState private var focusedField: VigField?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            marketTypeSelector
            oddsFormatSelector
            presetSection

            VStack(alignment: .leading, spacing: 12) {
                let labels = viewModel.vigMarketType.outcomeLabels
                oddsField(label: "\(labels[0]) odds", field: .sideA, text: $viewModel.vigSideAOdds)
                oddsField(label: "\(labels[1]) odds", field: .sideB, text: $viewModel.vigSideBOdds)
                if viewModel.vigMarketType == .threeWay {
                    oddsField(label: "\(labels[2]) odds", field: .sideC, text: $viewModel.vigSideCOdds)
                }
            }

            resultSection

            if viewModel.hasAnyVigInput {
                Button {
                    focusedField = nil
                    viewModel.resetVig()
                } label: {
                    Label("Clear odds", systemImage: "xmark.circle")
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

    private var marketTypeSelector: some View {
        HStack(spacing: 8) {
            ForEach(VigMarketType.allCases) { type in
                let isSelected = viewModel.vigMarketType == type
                Button {
                    focusedField = nil
                    viewModel.vigMarketType = type
                } label: {
                    HStack(spacing: 5) {
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.caption2.bold())
                                .accessibilityHidden(true)
                        }
                        Text(type.displayName)
                            .font(.caption.weight(.semibold))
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
                .accessibilityLabel(type.displayName)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }

    private var oddsFormatSelector: some View {
        HStack(spacing: 8) {
            ForEach(OddsFormat.allCases) { format in
                let isSelected = viewModel.oddsFormat == format
                Button {
                    focusedField = nil
                    viewModel.setOddsFormat(format)
                } label: {
                    HStack(spacing: 5) {
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.caption2.bold())
                                .accessibilityHidden(true)
                        }
                        Text(format.displayName)
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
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
                .accessibilityLabel("Odds format: \(format.displayName)")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }

    private var presetSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Try a market")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.vigPresets) { preset in
                        let isActive = viewModel.isVigPresetActive(preset)
                        Button {
                            focusedField = nil
                            viewModel.applyVigPreset(preset)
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
                        .accessibilityLabel("Load market preset: \(preset.title)")
                        .accessibilityAddTraits(isActive ? .isSelected : [])
                    }
                }
            }
        }
    }

    private func oddsField(label: String, field: VigField, text: Binding<String>) -> some View {
        let isFocused = focusedField == field

        return VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.subheadline.weight(.medium))
                .foregroundColor(AppTheme.textPrimary)

            HStack(spacing: 10) {
                Image(systemName: "arrow.up.right")
                    .foregroundColor(AppTheme.amber)
                    .frame(width: 20)
                    .accessibilityHidden(true)

                TextField(viewModel.oddsFormat.placeholder, text: text)
                    .keyboardType(viewModel.oddsFormat == .decimal ? .decimalPad : .numbersAndPunctuation)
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
        switch viewModel.vigEvaluation {
        case .incomplete:
            Text("Enter \(viewModel.oddsFormat.displayName.lowercased()) odds for every outcome to calculate bookmaker overround, hold, and fair no-vig odds.")
                .font(.footnote)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

        case .invalid(let message):
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(AppTheme.lossText)
                    .accessibilityHidden(true)
                Text(message)
                    .font(.footnote)
                    .foregroundColor(AppTheme.lossText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)

        case .calculated(let result):
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 12) {
                    summaryColumn(
                        label: "Total Implied",
                        value: AppTheme.formatPercent(result.totalImpliedPercent, decimals: 2),
                        valueColor: AppTheme.textPrimary
                    )
                    summaryColumn(
                        label: "Overround",
                        value: AppTheme.formatPercent(result.overroundPercent, decimals: 2, signed: true),
                        valueColor: marginColor(for: result)
                    )
                    summaryColumn(
                        label: "Book Hold",
                        value: AppTheme.formatPercent(result.bookmakerHoldPercent, decimals: 2),
                        valueColor: marginColor(for: result)
                    )
                }
                .padding(.vertical, 10)
                .overlay(
                    Rectangle().fill(AppTheme.border.opacity(0.4)).frame(height: 1),
                    alignment: .top
                )
                .overlay(
                    Rectangle().fill(AppTheme.border.opacity(0.4)).frame(height: 1),
                    alignment: .bottom
                )

                Text(marketNote(for: result))
                    .font(.footnote)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: 8) {
                    ForEach(result.outcomes) { outcome in
                        outcomeRow(outcome)
                    }
                }
            }
        }
    }

    private func summaryColumn(label: String, value: String, valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(value)
                .font(.subheadline.bold().monospacedDigit())
                .foregroundColor(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func outcomeRow(_ outcome: VigOutcomeResult) -> some View {
        let fairOddsFormatted = viewModel.oddsFormat.format(decimalOdds: outcome.fairDecimalOdds)
        let fairProbText = AppTheme.formatPercent(outcome.fairProbabilityPercent)
        let impliedText = AppTheme.formatPercent(outcome.impliedProbabilityPercent)

        return HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(outcome.label): Fair \(fairOddsFormatted)")
                    .font(.subheadline.bold().monospacedDigit())
                    .foregroundColor(AppTheme.textPrimary)
                Text("Fair prob \(fairProbText) (book implies \(impliedText))")
                    .font(.caption.monospacedDigit())
                    .foregroundColor(AppTheme.textSecondary)
            }

            Spacer(minLength: 8)

            Button {
                focusedField = nil
                viewModel.sendVigOutcomeToEVCalculator(outcome)
            } label: {
                Text("Test in EV")
                    .font(.caption.bold())
                    .foregroundColor(AppTheme.canvas)
                    .padding(.horizontal, 12)
                    .frame(minHeight: AppTheme.Layout.minimumTapTarget)
                    .background(AppTheme.emerald)
                    .cornerRadius(AppTheme.CornerRadius.control)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Send \(outcome.label) offered odds and \(fairProbText) fair probability to Value Bet calculator")
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(AppTheme.elevatedSurface)
        .cornerRadius(AppTheme.CornerRadius.control)
    }

    private func marginColor(for result: VigResult) -> Color {
        if result.isArbitrage {
            return AppTheme.emerald
        }
        if result.isFairMarket {
            return AppTheme.textPrimary
        }
        return AppTheme.lossText
    }

    private func marketNote(for result: VigResult) -> String {
        if result.isArbitrage {
            return "Total implied probability is below 100%, creating a positive arbitrage margin across outcomes."
        }
        if result.isFairMarket {
            return "Implied probabilities sum to 100% with zero bookmaker margin."
        }
        let holdPerHundred = AppTheme.formatCurrency(result.bookmakerHoldPercent)
        return "Across a balanced book, this margin builds in roughly \(holdPerHundred) of expected bookmaker hold per $100 wagered."
    }
}
