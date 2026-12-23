import SwiftUI

struct VigCalculatorCard: View {
    private enum VigField: Hashable {
        case sideA
        case sideB
        case sideC
    }

    @ObservedObject var viewModel: ValueBetViewModel
    var showOddsFormatPicker: Bool = false
    var useWideSplit: Bool = false

    @FocusState private var focusedField: VigField?
    @State private var isFormulaExpanded: Bool = false

    var body: some View {
        Group {
            if useWideSplit {
                HStack(alignment: .top, spacing: 24) {
                    marketInputsCard
                        .frame(maxWidth: 440)
                    vigAnalysisCard
                        .frame(maxWidth: .infinity)
                }
            } else {
                VStack(spacing: 18) {
                    marketInputsCard
                    vigAnalysisCard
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

    private var marketInputsCard: some View {
        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 20) {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text("Market Line")
                        .font(AppTheme.Typography.editorialHeadline(.title3))
                        .foregroundColor(AppTheme.textPrimary)

                    Spacer()

                    if viewModel.hasAnyVigInput {
                        Button {
                            focusedField = nil
                            viewModel.resetVig()
                        } label: {
                            Text("Clear")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(AppTheme.textSecondary)
                                .padding(.horizontal, 10)
                                .frame(minHeight: AppTheme.Layout.minimumTapTarget)
                        }
                        .buttonStyle(DeskPressButtonStyle())
                        .accessibilityLabel("Clear market odds")
                    }
                }

                DeskSegmentedControl(
                    options: VigMarketType.allCases,
                    selection: viewModel.vigMarketType,
                    title: \.displayName,
                    onSelect: { type in
                        focusedField = nil
                        viewModel.vigMarketType = type
                    }
                )

                if showOddsFormatPicker {
                    DeskSegmentedControl(
                        options: OddsFormat.allCases,
                        selection: viewModel.oddsFormat,
                        title: \.displayName,
                        onSelect: { format in
                            focusedField = nil
                            viewModel.setOddsFormat(format)
                        }
                    )
                }

                presetGridSection

                VStack(alignment: .leading, spacing: 12) {
                    let labels = viewModel.vigMarketType.outcomeLabels
                    oddsField(label: "\(labels[0]) odds", field: .sideA, text: $viewModel.vigSideAOdds)
                    oddsField(label: "\(labels[1]) odds", field: .sideB, text: $viewModel.vigSideBOdds)
                    if viewModel.vigMarketType == .threeWay {
                        oddsField(label: "\(labels[2]) odds", field: .sideC, text: $viewModel.vigSideCOdds)
                    }
                }
            }
        }
    }

    private var presetGridSection: some View {
        let columns = [
            GridItem(.flexible(), spacing: 8),
            GridItem(.flexible(), spacing: 8)
        ]

        return VStack(alignment: .leading, spacing: 8) {
            Text("Sample markets")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary)

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(viewModel.vigPresets) { preset in
                    let isActive = viewModel.isVigPresetActive(preset)
                    Button {
                        focusedField = nil
                        viewModel.applyVigPreset(preset)
                    } label: {
                        Text(preset.title)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(isActive ? AppTheme.brass : AppTheme.textPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .padding(.horizontal, 10)
                            .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                            .background(isActive ? AppTheme.elevatedSurface : AppTheme.canvas)
                            .cornerRadius(AppTheme.CornerRadius.control)
                            .overlay(
                                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                                    .stroke(isActive ? AppTheme.brass : AppTheme.hairline, lineWidth: isActive ? 1.5 : 1)
                            )
                    }
                    .buttonStyle(DeskPressButtonStyle())
                    .accessibilityLabel("Load market preset: \(preset.title)")
                    .accessibilityAddTraits(isActive ? .isSelected : [])
                }
            }
        }
    }

    private var vigAnalysisCard: some View {
        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 22) {
            VStack(alignment: .leading, spacing: 18) {
                switch viewModel.vigEvaluation {
                case .incomplete:
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Overround & No-Vig Fair Prices")
                            .font(AppTheme.Typography.editorialHeadline(.title3))
                            .foregroundColor(AppTheme.textPrimary)
                        BrassLedgerRule(highlightWidth: 40)
                        Text("Load a sample market or enter \(viewModel.oddsFormat.displayName.lowercased()) odds for every outcome to uncover the bookmaker's built-in hold and fair probabilities.")
                            .font(.subheadline)
                            .lineSpacing(4)
                            .foregroundColor(AppTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                case .invalid(let message):
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(AppTheme.lossText)
                            .accessibilityHidden(true)
                        Text(message)
                            .font(.subheadline)
                            .foregroundColor(AppTheme.lossText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)

                case .calculated(let result):
                    calculatedVigContent(result)
                }

                DisclosureGroup(isExpanded: $isFormulaExpanded) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Overround = (Sum of 1 / Odds) - 1")
                            .font(.footnote.monospacedDigit())
                            .foregroundColor(AppTheme.textPrimary)
                        Text("Fair Prob = Implied Prob / Total Implied")
                            .font(.footnote.monospacedDigit())
                            .foregroundColor(AppTheme.textPrimary)
                        Text("Bookmaker hold equals 1 - (1 / Total Implied). Proportional vig removal reveals each side's no-vig fair price.")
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

    private func calculatedVigContent(_ result: VigResult) -> some View {
        let marginColor = marginColor(for: result)

        return VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(result.isArbitrage ? "Arbitrage Margin" : "Bookmaker Hold")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(marginColor)
                    Text(AppTheme.formatPercent(result.bookmakerHoldPercent, decimals: 2))
                        .font(.system(size: 36, weight: .bold, design: .serif).monospacedDigit())
                        .foregroundColor(AppTheme.textPrimary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("Total Implied")
                        .font(.caption2)
                        .foregroundColor(AppTheme.textSecondary)
                    Text(AppTheme.formatPercent(result.totalImpliedPercent, decimals: 2))
                        .font(.title3.bold().monospacedDigit())
                        .foregroundColor(AppTheme.textPrimary)
                    Text("Overround \(AppTheme.formatPercent(result.overroundPercent, decimals: 2, signed: true))")
                        .font(.caption.bold().monospacedDigit())
                        .foregroundColor(marginColor)
                }
            }

            overroundVisualBar(result)

            Text(marketNote(for: result))
                .font(.footnote)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 10) {
                ForEach(result.outcomes) { outcome in
                    outcomeRow(outcome)
                }
            }
        }
    }

    private func overroundVisualBar(_ result: VigResult) -> some View {
        let maxScale = max(result.totalImpliedPercent + 4.0, 112.0)

        return VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                let width = max(geo.size.width, 1)
                let hundredX = width * CGFloat(100.0 / maxScale)
                let totalWidth = width * CGFloat(min(result.totalImpliedPercent / maxScale, 1.0))

                VStack(alignment: .leading, spacing: 6) {
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(AppTheme.canvas)
                            .frame(height: 24)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(AppTheme.hairline, lineWidth: 1)
                            )

                        // Base 100% fair market share
                        RoundedRectangle(cornerRadius: 5)
                            .fill(AppTheme.elevatedSurface)
                            .frame(width: min(totalWidth, hundredX), height: 20)
                            .padding(.leading, 2)

                        // Overround slice extending past 100%
                        if totalWidth > hundredX + 1 {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(AppTheme.crimson)
                                .frame(width: max(totalWidth - hundredX - 2, 2), height: 20)
                                .offset(x: hundredX + 1)
                        }

                        // 100% fair market brass rule
                        Rectangle()
                            .fill(AppTheme.brass)
                            .frame(width: 2, height: 30)
                            .offset(x: hundredX)
                    }
                    .frame(height: 30)

                    ZStack(alignment: .leading) {
                        HStack {
                            Text("0%")
                            Spacer()
                            Text(AppTheme.formatPercent(maxScale, decimals: 0))
                        }

                        Text("100% Fair")
                            .foregroundColor(AppTheme.brass)
                            .position(
                                x: min(max(hundredX, 42), width - 58),
                                y: 7
                            )
                    }
                    .frame(height: 14)
                    .font(.caption2.monospacedDigit())
                    .foregroundColor(AppTheme.textSecondary)
                }
            }
            .frame(height: 50)
        }
        .accessibilityHidden(true)
    }

    private func outcomeRow(_ outcome: VigOutcomeResult) -> some View {
        let offeredFormatted = viewModel.oddsFormat.format(decimalOdds: outcome.offeredDecimalOdds)
        let fairOddsFormatted = viewModel.oddsFormat.format(decimalOdds: outcome.fairDecimalOdds)
        let fairProbText = AppTheme.formatPercent(outcome.fairProbabilityPercent)
        let impliedText = AppTheme.formatPercent(outcome.impliedProbabilityPercent)

        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(outcome.label)
                        .font(.subheadline.bold())
                        .foregroundColor(AppTheme.textPrimary)
                    Text("Offered \(offeredFormatted)")
                        .font(.caption.monospacedDigit())
                        .foregroundColor(AppTheme.textSecondary)
                }

                HStack(spacing: 8) {
                    Text("Fair \(fairOddsFormatted)")
                        .font(.subheadline.bold().monospacedDigit())
                        .foregroundColor(AppTheme.brass)
                    Text("·")
                        .foregroundColor(AppTheme.textSecondary)
                        .accessibilityHidden(true)
                    Text("Fair \(fairProbText) vs. Implied \(impliedText)")
                        .font(.caption.monospacedDigit())
                        .foregroundColor(AppTheme.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }

            Spacer(minLength: 8)

            Button {
                focusedField = nil
                viewModel.sendVigOutcomeToEVCalculator(outcome)
            } label: {
                Text("Test in EV")
                    .font(.caption.bold())
                    .foregroundColor(AppTheme.canvas)
                    .padding(.horizontal, 14)
                    .frame(minHeight: AppTheme.Layout.minimumTapTarget)
                    .background(AppTheme.emerald)
                    .cornerRadius(AppTheme.CornerRadius.control)
            }
            .buttonStyle(DeskPressButtonStyle())
            .accessibilityLabel("Send \(outcome.label) offered odds and \(fairProbText) fair probability to Value Bet calculator")
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(AppTheme.elevatedSurface)
        .cornerRadius(AppTheme.CornerRadius.control)
    }

    private func oddsField(label: String, field: VigField, text: Binding<String>) -> some View {
        let isFocused = focusedField == field

        return VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary)

            HStack(spacing: 10) {
                Text("@")
                    .font(.subheadline.bold().monospacedDigit())
                    .foregroundColor(isFocused ? AppTheme.brass : AppTheme.textSecondary)
                    .frame(width: 18)
                    .accessibilityHidden(true)

                TextField(viewModel.oddsFormat.placeholder, text: text)
                    .font(.body.monospacedDigit())
                    .keyboardType(viewModel.oddsFormat == .decimal ? .decimalPad : .numbersAndPunctuation)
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

    private func marginColor(for result: VigResult) -> Color {
        if result.isArbitrage { return AppTheme.emerald }
        if result.isFairMarket { return AppTheme.textPrimary }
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
        return "Across a balanced book, this margin builds roughly \(holdPerHundred) of expected bookmaker hold per $100 wagered."
    }
}
