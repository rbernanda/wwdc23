import SwiftUI

struct ValueBetCalculatorCard: View {
    private enum InputField: Hashable {
        case stake
        case odds
        case probability
        case bankroll
    }

    @ObservedObject var viewModel: ValueBetViewModel
    var showResetButton: Bool = true
    var showKellySection: Bool = false
    var showOddsFormatPicker: Bool = true
    var useWideSplit: Bool = false

    @FocusState private var focusedField: InputField?
    @State private var isFormulaExpanded: Bool = false

    var body: some View {
        Group {
            if useWideSplit {
                HStack(alignment: .top, spacing: 24) {
                    inputsLedgerCard
                        .frame(maxWidth: 440)
                    analysisLedgerCard
                        .frame(maxWidth: .infinity)
                }
            } else {
                VStack(spacing: 18) {
                    inputsLedgerCard
                    analysisLedgerCard
                }
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    focusedField = nil
                }
            }
        }
    }

    private var inputsLedgerCard: some View {
        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 20) {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text("Wager Inputs")
                        .font(AppTheme.Typography.editorialHeadline(.title3))
                        .foregroundColor(AppTheme.textPrimary)

                    Spacer()

                    if showResetButton && viewModel.hasAnyInput {
                        Button {
                            focusedField = nil
                            viewModel.reset()
                        } label: {
                            Text("Clear")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(AppTheme.textSecondary)
                                .padding(.horizontal, 10)
                                .frame(minHeight: AppTheme.Layout.minimumTapTarget)
                        }
                        .buttonStyle(DeskPressButtonStyle())
                        .accessibilityLabel("Clear all calculator fields")
                    }
                }

                if showOddsFormatPicker {
                    DeskSegmentedControl(
                        options: OddsFormat.allCases,
                        selection: viewModel.oddsFormat,
                        title: \.displayName,
                        accessibilityLabelForOption: { "Odds format: \($0.displayName)" },
                        onSelect: { format in
                            focusedField = nil
                            viewModel.setOddsFormat(format)
                        }
                    )
                }

                if !viewModel.presets.isEmpty {
                    presetGridSection
                }

                VStack(alignment: .leading, spacing: 14) {
                    inputField(
                        label: "Stake ($)",
                        symbolText: "$",
                        placeholder: "100",
                        field: .stake,
                        keyboardType: .decimalPad,
                        text: $viewModel.stake
                    )

                    VStack(alignment: .leading, spacing: 6) {
                        inputField(
                            label: viewModel.oddsFormat.inputLabel,
                            symbolText: "@",
                            placeholder: viewModel.oddsFormat.placeholder,
                            field: .odds,
                            keyboardType: viewModel.oddsFormat == .decimal ? .decimalPad : .numbersAndPunctuation,
                            text: $viewModel.odds
                        )

                        if let decimalOdds = viewModel.parsedDecimalOdds {
                            Text(viewModel.oddsFormat.alternativeSummary(forDecimalOdds: decimalOdds))
                                .font(.caption.monospacedDigit())
                                .foregroundColor(AppTheme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        inputField(
                            label: "Estimated true win probability (%)",
                            symbolText: "%",
                            placeholder: "50",
                            field: .probability,
                            keyboardType: .decimalPad,
                            text: $viewModel.probability
                        )

                        probabilityQuickSlider
                    }
                }

                if showKellySection {
                    VStack(alignment: .leading, spacing: 10) {
                        Rectangle()
                            .fill(AppTheme.hairline)
                            .frame(height: 1)
                            .padding(.vertical, 2)

                        inputField(
                            label: "Total bankroll for Kelly sizing (optional)",
                            symbolText: "$",
                            placeholder: "1000",
                            field: .bankroll,
                            keyboardType: .decimalPad,
                            text: $viewModel.bankroll
                        )

                        HStack(spacing: 8) {
                            ForEach([500, 1000, 5000], id: \.self) { amount in
                                let isMatch = Int(ValueBetCalculator.parseNumber(viewModel.bankroll) ?? -1) == amount
                                Button {
                                    focusedField = nil
                                    viewModel.bankroll = "\(amount)"
                                } label: {
                                    Text(AppTheme.formatWholeCurrency(amount))
                                        .font(.caption.weight(.semibold).monospacedDigit())
                                        .foregroundColor(isMatch ? AppTheme.brass : AppTheme.textSecondary)
                                        .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                                        .background(AppTheme.elevatedSurface)
                                        .cornerRadius(AppTheme.CornerRadius.control)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                                                .stroke(isMatch ? AppTheme.brass : AppTheme.hairline, lineWidth: 1)
                                        )
                                }
                                .buttonStyle(DeskPressButtonStyle())
                                .accessibilityLabel("Set bankroll to \(AppTheme.formatWholeCurrency(amount))")
                            }
                        }
                    }
                }
            }
        }
    }

    private var probabilityQuickSlider: some View {
        let currentValue = min(max(ValueBetCalculator.parseNumber(viewModel.probability) ?? 50.0, 1.0), 99.0)
        let binding = Binding<Double>(
            get: { currentValue },
            set: { newValue in
                focusedField = nil
                viewModel.probability = String(format: "%.0f", newValue)
            }
        )

        return HStack(spacing: 10) {
            Text("Adjust")
                .font(.caption2)
                .foregroundColor(AppTheme.textSecondary)
            Slider(value: binding, in: 1...99, step: 1)
                .tint(AppTheme.brass)
                .accessibilityLabel("Adjust estimated win probability slider")
                .accessibilityValue("\(Int(currentValue)) percent")
            Text("\(Int(currentValue))%")
                .font(.caption2.monospacedDigit())
                .foregroundColor(AppTheme.textSecondary)
                .frame(width: 34, alignment: .trailing)
        }
    }

    private var presetGridSection: some View {
        let columns = [
            GridItem(.flexible(), spacing: 8),
            GridItem(.flexible(), spacing: 8)
        ]

        return VStack(alignment: .leading, spacing: 8) {
            Text("Scenarios")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary)

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(viewModel.presets) { preset in
                    let isActive = viewModel.isPresetActive(preset)
                    Button {
                        focusedField = nil
                        viewModel.applyPreset(preset)
                    } label: {
                        HStack(spacing: 6) {
                            Text(preset.title)
                                .font(.caption.weight(.semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                            Spacer(minLength: 4)
                            Text(preset.formattedOdds(in: viewModel.oddsFormat))
                                .font(.caption2.monospacedDigit())
                                .foregroundColor(isActive ? AppTheme.brass : AppTheme.textSecondary)
                                .lineLimit(1)
                        }
                        .foregroundColor(AppTheme.textPrimary)
                        .padding(.horizontal, 12)
                        .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                        .background(isActive ? AppTheme.elevatedSurface : AppTheme.canvas)
                        .cornerRadius(AppTheme.CornerRadius.control)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                                .stroke(isActive ? AppTheme.brass : AppTheme.hairline, lineWidth: isActive ? 1.5 : 1)
                        )
                    }
                    .buttonStyle(DeskPressButtonStyle())
                    .accessibilityLabel("Load scenario: \(preset.title)")
                    .accessibilityValue("Stake $\(preset.stake), odds \(preset.formattedOdds(in: viewModel.oddsFormat)), probability \(preset.probability)%")
                    .accessibilityAddTraits(isActive ? .isSelected : [])
                }
            }
        }
    }

    private var analysisLedgerCard: some View {
        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 22) {
            VStack(alignment: .leading, spacing: 20) {
                switch viewModel.evaluation {
                case .incomplete:
                    incompleteAnalysisState

                case .invalid(let errors):
                    invalidAnalysisState(errors)

                case .calculated(let result):
                    calculatedAnalysisState(result)
                }

                if showKellySection {
                    kellyReadoutSection
                }

                formulaReferenceDisclosure
            }
        }
    }

    private var incompleteAnalysisState: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Expected Value Readout")
                .font(AppTheme.Typography.editorialHeadline(.title3))
                .foregroundColor(AppTheme.textPrimary)

            BrassLedgerRule(highlightWidth: 40)

            Text("Select a scenario preset or enter a stake, \(viewModel.oddsFormat.displayName.lowercased()) odds, and your estimated win probability to inspect edge and expected value.")
                .font(.subheadline)
                .lineSpacing(4)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                Text("Expected Value")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                Spacer()
                Text("$0.00")
                    .font(.title2.bold().monospacedDigit())
                    .foregroundColor(AppTheme.textSecondary)
            }
            .padding(16)
            .background(AppTheme.canvas)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                    .stroke(AppTheme.hairline, lineWidth: 1)
            )
        }
    }

    private func invalidAnalysisState(_ errors: [ValueBetValidationError]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(AppTheme.lossText)
                    .accessibilityHidden(true)
                Text("Check your inputs")
                    .font(AppTheme.Typography.editorialHeadline(.title3))
                    .foregroundColor(AppTheme.lossText)
            }

            VStack(alignment: .leading, spacing: 8) {
                ForEach(errors) { error in
                    Text(error.message)
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.elevatedSurface)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                    .stroke(AppTheme.lossText.opacity(0.6), lineWidth: 1)
            )
        }
        .accessibilityElement(children: .combine)
    }

    private func calculatedAnalysisState(_ result: ValueBetResult) -> some View {
        let accentColor = resultAccentColor(for: result)

        return VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: resultIconName(for: result))
                            .font(.caption.bold())
                            .foregroundColor(accentColor)
                            .accessibilityHidden(true)
                        Text(bannerTitle(for: result))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(accentColor)
                    }

                    Text(AppTheme.formatCurrency(result.expectedValue, signed: true))
                        .font(.system(size: 38, weight: .bold, design: .serif).monospacedDigit())
                        .foregroundColor(AppTheme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }

                Spacer(minLength: 12)

                VStack(alignment: .trailing, spacing: 2) {
                    Text("EV ROI")
                        .font(.caption2)
                        .foregroundColor(AppTheme.textSecondary)
                    Text(AppTheme.formatPercent(result.roiPercent, signed: true))
                        .font(.title3.bold().monospacedDigit())
                        .foregroundColor(accentColor)
                }
            }
            .accessibilityElement(children: .combine)

            Text(summaryText(for: result))
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            ProbabilityEdgeGauge(
                impliedPercent: result.impliedProbabilityPercent,
                truePercent: result.winProbabilityPercent
            )
            .padding(14)
            .background(AppTheme.canvas)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                    .stroke(AppTheme.hairline, lineWidth: 1)
            )

            HStack(spacing: 12) {
                metricTile(
                    label: "Break-even",
                    value: AppTheme.formatPercent(result.impliedProbabilityPercent),
                    valueColor: AppTheme.brass
                )
                metricTile(
                    label: "Your Edge",
                    value: AppTheme.formatPercent(result.edgePercent, signed: true),
                    valueColor: signedMetricColor(result.edgePercent)
                )
                metricTile(
                    label: "Win Payout",
                    value: AppTheme.formatCurrency((result.decimalOdds - 1.0) * result.stake, signed: true),
                    valueColor: AppTheme.textPrimary
                )
            }
        }
    }

    private var kellyReadoutSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Rectangle()
                .fill(AppTheme.hairline)
                .frame(height: 1)

            Text("Kelly Bankroll Sizing")
                .font(AppTheme.Typography.editorialHeadline(.headline))
                .foregroundColor(AppTheme.textPrimary)

            switch viewModel.kellyEvaluation {
            case .empty:
                Text("Add a total bankroll on the left to compute Quarter, Half, and Full Kelly limits and check for over-betting risk.")
                    .font(.footnote)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

            case .invalidBankroll:
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(AppTheme.lossText)
                        .accessibilityHidden(true)
                    Text("Enter a bankroll greater than $0.")
                        .font(.footnote)
                        .foregroundColor(AppTheme.lossText)
                }

            case .waitingForBet:
                Text("Complete Stake, Odds, and Probability to calculate Kelly sizing.")
                    .font(.footnote)
                    .foregroundColor(AppTheme.textSecondary)

            case .calculated(let kelly):
                VStack(alignment: .leading, spacing: 14) {
                    if kelly.hasPositiveEdge {
                        kellyRiskMeter(kelly)
                    }

                    HStack(spacing: 8) {
                        kellyTierButton(
                            title: "1/4 Kelly",
                            stake: kelly.quarterKellyStake,
                            fraction: kelly.quarterKellyFraction,
                            enabled: kelly.hasPositiveEdge
                        )
                        kellyTierButton(
                            title: "1/2 Kelly",
                            stake: kelly.halfKellyStake,
                            fraction: kelly.halfKellyFraction,
                            enabled: kelly.hasPositiveEdge
                        )
                        kellyTierButton(
                            title: "Full Kelly",
                            stake: kelly.fullKellyStake,
                            fraction: kelly.fullKellyFraction,
                            enabled: kelly.hasPositiveEdge
                        )
                    }

                    kellyRiskCallout(kelly)
                }
            }
        }
    }

    private func kellyRiskMeter(_ kelly: KellyResult) -> some View {
        let ratioToFull = kelly.fullKellyFraction > 0
            ? (kelly.currentStakePercentOfBankroll / 100.0) / kelly.fullKellyFraction
            : 0.0
        let normalizedPosition = min(max(ratioToFull / 2.0, 0.0), 1.0)
        let pinColor = riskAccentColor(for: kelly.riskLevel)

        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Current stake vs. Full Kelly")
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
                Spacer()
                Text(String(format: "%.2fx Full Kelly", ratioToFull))
                    .font(.caption.bold().monospacedDigit())
                    .foregroundColor(pinColor)
            }

            GeometryReader { geo in
                let width = max(geo.size.width, 1)
                let pinX = width * CGFloat(normalizedPosition)

                ZStack(alignment: .leading) {
                    HStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(AppTheme.emerald.opacity(0.7))
                            .frame(maxWidth: .infinity)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(AppTheme.brass.opacity(0.7))
                            .frame(maxWidth: .infinity)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(AppTheme.lossText.opacity(0.65))
                            .frame(maxWidth: .infinity)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(AppTheme.crimson.opacity(0.9))
                            .frame(maxWidth: .infinity)
                    }
                    .frame(height: 8)

                    Circle()
                        .fill(AppTheme.textPrimary)
                        .overlay(Circle().stroke(AppTheme.canvas, lineWidth: 2))
                        .frame(width: 14, height: 14)
                        .offset(x: min(max(pinX - 7, 0), width - 14))
                }
                .frame(height: 16)
            }
            .frame(height: 16)

            HStack {
                Text("0")
                Spacer()
                Text("1/2x")
                Spacer()
                Text("1x Full")
                    .foregroundColor(AppTheme.brass)
                Spacer()
                Text("1.5x")
                Spacer()
                Text("2x+")
            }
            .font(.caption2.monospacedDigit())
            .foregroundColor(AppTheme.textSecondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Kelly stake risk meter")
        .accessibilityValue("\(kelly.riskLevel.title), stake is \(String(format: "%.2f", ratioToFull)) times Full Kelly")
    }

    private func kellyTierButton(
        title: String,
        stake: Double,
        fraction: Double,
        enabled: Bool
    ) -> some View {
        let currentStake = ValueBetCalculator.parseNumber(viewModel.stake) ?? -1
        let isApplied = enabled && abs(currentStake - stake) < 0.05

        return Button {
            focusedField = nil
            viewModel.applyKellyStake(stake)
        } label: {
            VStack(spacing: 3) {
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(isApplied ? AppTheme.brass : AppTheme.textSecondary)
                Text(AppTheme.formatCurrency(stake))
                    .font(.subheadline.bold().monospacedDigit())
                    .foregroundColor(AppTheme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                Text(AppTheme.formatPercent(fraction * 100.0))
                    .font(.caption2.monospacedDigit())
                    .foregroundColor(enabled ? AppTheme.emerald : AppTheme.textSecondary)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity, minHeight: 62)
            .background(isApplied ? AppTheme.elevatedSurface : AppTheme.canvas)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                    .stroke(isApplied ? AppTheme.brass : AppTheme.hairline, lineWidth: isApplied ? 1.5 : 1)
            )
        }
        .buttonStyle(DeskPressButtonStyle())
        .opacity(enabled ? 1.0 : 0.45)
        .disabled(!enabled)
        .accessibilityLabel("Apply \(title) stake: \(AppTheme.formatCurrency(stake)), \(AppTheme.formatPercent(fraction * 100.0)) of bankroll")
    }

    private func kellyRiskCallout(_ kelly: KellyResult) -> some View {
        let color = riskAccentColor(for: kelly.riskLevel)
        let icon = riskIconName(for: kelly.riskLevel)

        return VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .accessibilityHidden(true)
                Text("\(kelly.riskLevel.title) · \(AppTheme.formatPercent(kelly.currentStakePercentOfBankroll)) of bankroll")
                    .font(.caption.bold().monospacedDigit())
                    .foregroundColor(color)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text(kelly.riskLevel.explanation)
                .font(.footnote)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.elevatedSurface)
        .cornerRadius(AppTheme.CornerRadius.control)
        .accessibilityElement(children: .combine)
    }

    private var formulaReferenceDisclosure: some View {
        DisclosureGroup(isExpanded: $isFormulaExpanded) {
            VStack(alignment: .leading, spacing: 6) {
                Text("EV = (Win % x Profit) - (Loss % x Stake)")
                    .font(.footnote.monospacedDigit())
                    .foregroundColor(AppTheme.textPrimary)
                if showKellySection {
                    Text("Kelly f* = (b x p - q) / b, where b = Decimal Odds - 1")
                        .font(.footnote.monospacedDigit())
                        .foregroundColor(AppTheme.textPrimary)
                }
                Text("Many disciplined bettors cap stakes at Half Kelly to capture roughly 75% of compound growth with far smaller drawdowns.")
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

    private func inputField(
        label: String,
        symbolText: String,
        placeholder: String,
        field: InputField,
        keyboardType: UIKeyboardType,
        text: Binding<String>
    ) -> some View {
        let isFocused = focusedField == field

        return VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary)

            HStack(spacing: 10) {
                Text(symbolText)
                    .font(.subheadline.bold().monospacedDigit())
                    .foregroundColor(isFocused ? AppTheme.brass : AppTheme.textSecondary)
                    .frame(width: 18)
                    .accessibilityHidden(true)

                TextField(placeholder, text: text)
                    .font(.body.monospacedDigit())
                    .keyboardType(keyboardType)
                    .foregroundColor(AppTheme.textPrimary)
                    .focused($focusedField, equals: field)
                    .accessibilityLabel(label)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: AppTheme.Layout.minimumTapTarget)
            .background(AppTheme.canvas)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                    .stroke(isFocused ? AppTheme.brass : AppTheme.hairline, lineWidth: isFocused ? 1.5 : 1)
            )
        }
    }

    private func metricTile(label: String, value: String, valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.caption2)
                .foregroundColor(AppTheme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(value)
                .font(.subheadline.bold().monospacedDigit())
                .foregroundColor(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.elevatedSurface)
        .cornerRadius(AppTheme.CornerRadius.control)
        .accessibilityElement(children: .combine)
    }

    private func riskAccentColor(for level: KellyRiskLevel) -> Color {
        switch level {
        case .conservative:
            return AppTheme.emerald
        case .optimalToAggressive:
            return AppTheme.brass
        case .noEdge, .overBetting, .severeRuinRisk:
            return AppTheme.lossText
        }
    }

    private func riskIconName(for level: KellyRiskLevel) -> String {
        switch level {
        case .conservative:
            return "checkmark.shield.fill"
        case .optimalToAggressive:
            return "gauge.medium"
        case .noEdge, .overBetting, .severeRuinRisk:
            return "exclamationmark.triangle.fill"
        }
    }

    private func signedMetricColor(_ value: Double) -> Color {
        if value > 0.05 { return AppTheme.emerald }
        if value < -0.05 { return AppTheme.lossText }
        return AppTheme.textPrimary
    }

    private func resultAccentColor(for result: ValueBetResult) -> Color {
        if result.isPositiveValue { return AppTheme.emerald }
        if result.isNegativeValue { return AppTheme.lossText }
        return AppTheme.brass
    }

    private func resultIconName(for result: ValueBetResult) -> String {
        if result.isPositiveValue { return "arrow.up.right.circle.fill" }
        if result.isNegativeValue { return "arrow.down.right.circle.fill" }
        return "equal.circle.fill"
    }

    private func bannerTitle(for result: ValueBetResult) -> String {
        if result.isPositiveValue { return "Positive Value Bet" }
        if result.isNegativeValue { return "Negative Value Bet" }
        return "Fair Odds"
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
