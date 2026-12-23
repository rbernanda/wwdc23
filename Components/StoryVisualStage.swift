import SwiftUI

/// Interactive mathematical visual proofs paired with each chapter of the Home story.
struct StoryVisualStage: View {
    let slideIndex: Int

    var body: some View {
        switch slideIndex {
        case 0:
            OverroundProofCard()
        case 1:
            PayoutScaleProofCard()
        case 2:
            EdgeSliderProofCard()
        case 3:
            VarianceSketchProofCard()
        case 5:
            CasinoPocketProofCard()
        default:
            EmptyView()
        }
    }
}

private struct OverroundProofCard: View {
    var body: some View {
        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 20) {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Why odds sum above 100%")
                        .font(AppTheme.Typography.editorialHeadline(.title3))
                        .foregroundColor(AppTheme.textPrimary)
                    Text("A fair coin sums to 100%. Standard 1.90 pricing adds 5.26% overround.")
                        .font(.footnote)
                        .foregroundColor(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                BrassLedgerRule(highlightWidth: 36)

                VStack(alignment: .leading, spacing: 14) {
                    probabilityStrip(
                        label: "Fair Market (2.00 / 2.00)",
                        totalText: "100.0%",
                        totalColor: AppTheme.emerald,
                        sideFraction: 0.50,
                        overroundFraction: 0.0,
                        sideLabelA: "Side A 50.0%",
                        sideLabelB: "Side B 50.0%"
                    )

                    probabilityStrip(
                        label: "Bookmaker Line (1.90 / 1.90)",
                        totalText: "105.26%",
                        totalColor: AppTheme.lossText,
                        sideFraction: 0.5263,
                        overroundFraction: 0.0526,
                        sideLabelA: "Side A 52.6%",
                        sideLabelB: "Side B 52.6%"
                    )
                }

                HStack(spacing: 12) {
                    statCallout(title: "Overround", value: "+5.26%", color: AppTheme.lossText)
                    statCallout(title: "Book Hold", value: "5.00%", color: AppTheme.brass)
                }
            }
        }
    }

    private func probabilityStrip(
        label: String,
        totalText: String,
        totalColor: Color,
        sideFraction: Double,
        overroundFraction: Double,
        sideLabelA: String,
        sideLabelB: String
    ) -> some View {
        let maxScale = 1.10

        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text(totalText)
                    .font(.caption.bold().monospacedDigit())
                    .foregroundColor(totalColor)
            }

            GeometryReader { geo in
                let width = max(geo.size.width, 1)
                let hundredX = width * CGFloat(1.0 / maxScale)
                let sideWidth = width * CGFloat(sideFraction / maxScale)
                let vigWidth = width * CGFloat(overroundFraction / maxScale)
                let baseWidth = min(sideWidth * 2, hundredX)

                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(AppTheme.canvas)
                        .frame(height: 28)

                    HStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 5)
                            .fill(AppTheme.elevatedSurface)
                            .frame(width: max(baseWidth / 2 - 1, 0), height: 24)
                            .overlay(
                                Text(sideLabelA)
                                    .font(.caption2.monospacedDigit())
                                    .foregroundColor(AppTheme.textPrimary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                                    .padding(.horizontal, 4)
                            )

                        RoundedRectangle(cornerRadius: 5)
                            .fill(AppTheme.elevatedSurface.opacity(0.85))
                            .frame(width: max(baseWidth / 2 - 1, 0), height: 24)
                            .overlay(
                                Text(sideLabelB)
                                    .font(.caption2.monospacedDigit())
                                    .foregroundColor(AppTheme.textPrimary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                                    .padding(.horizontal, 4)
                            )
                    }
                    .padding(.leading, 2)

                    if vigWidth > 1 {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(AppTheme.crimson)
                            .frame(width: vigWidth, height: 24)
                            .offset(x: hundredX + 1)
                    }

                    // 100% fair market vertical reference mark
                    Rectangle()
                        .fill(AppTheme.brass)
                        .frame(width: 2, height: 34)
                        .offset(x: hundredX)
                }
            }
            .frame(height: 34)
        }
    }

    private func statCallout(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundColor(AppTheme.textSecondary)
            Text(value)
                .font(.headline.monospacedDigit())
                .foregroundColor(color)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.elevatedSurface)
        .cornerRadius(AppTheme.CornerRadius.control)
        .accessibilityElement(children: .combine)
    }
}

private struct PayoutScaleProofCard: View {
    private enum PricingOption: String, CaseIterable, Identifiable {
        case fair
        case bookmaker

        var id: String { rawValue }
        var title: String {
            self == .fair ? "Fair 2.00" : "Bookmaker 1.90"
        }
    }

    @State private var selectedPricing: PricingOption = .bookmaker

    var body: some View {
        let isFair = selectedPricing == .fair
        let winProfit = isFair ? 100.0 : 90.0
        let ev = isFair ? 0.0 : -5.0
        let evColor: Color = isFair ? AppTheme.emerald : AppTheme.lossText

        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 20) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("$100 on a 50/50 outcome")
                        .font(AppTheme.Typography.editorialHeadline(.title3))
                        .foregroundColor(AppTheme.textPrimary)
                    Text("Toggle the price to see how dropping 0.10 from the odds creates a 5% hold.")
                        .font(.footnote)
                        .foregroundColor(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                DeskSegmentedControl(
                    options: PricingOption.allCases,
                    selection: selectedPricing,
                    title: \.title,
                    onSelect: { selectedPricing = $0 }
                )

                HStack(spacing: 12) {
                    outcomeTile(
                        heading: "If it wins (50%)",
                        amount: AppTheme.formatCurrency(winProfit, signed: true),
                        accent: AppTheme.emerald
                    )
                    outcomeTile(
                        heading: "If it misses (50%)",
                        amount: "-$100.00",
                        accent: AppTheme.lossText
                    )
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Expected return per $100")
                            .font(.subheadline)
                            .foregroundColor(AppTheme.textSecondary)
                        Spacer()
                        Text(AppTheme.formatCurrency(ev, signed: true))
                            .font(.title3.bold().monospacedDigit())
                            .foregroundColor(evColor)
                    }
                    Text(
                        isFair
                            ? "Win (+$100) and loss (-$100) balance evenly over repeated trials."
                            : "Every winning ticket pays $10 less than true odds, giving the house $5 per $100."
                    )
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .background(AppTheme.elevatedSurface)
                .cornerRadius(AppTheme.CornerRadius.control)
            }
        }
    }

    private func outcomeTile(heading: String, amount: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(heading)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
            Text(amount)
                .font(.title3.bold().monospacedDigit())
                .foregroundColor(accent)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.elevatedSurface)
        .cornerRadius(AppTheme.CornerRadius.control)
        .accessibilityElement(children: .combine)
    }
}

private struct EdgeSliderProofCard: View {
    @State private var estimatedWinPercent: Double = 50.0
    private let offeredOdds: Double = 2.25
    private let stake: Double = 100.0

    var body: some View {
        let implied = (1.0 / offeredOdds) * 100.0
        let winProb = estimatedWinPercent / 100.0
        let ev = (winProb * (offeredOdds - 1.0) * stake) - ((1.0 - winProb) * stake)
        let edge = estimatedWinPercent - implied
        let isPositive = ev > 0.05
        let isNegative = ev < -0.05
        let statusColor: Color = isPositive ? AppTheme.emerald : (isNegative ? AppTheme.lossText : AppTheme.textPrimary)

        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 20) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Drag true probability")
                            .font(AppTheme.Typography.editorialHeadline(.title3))
                            .foregroundColor(AppTheme.textPrimary)
                        Text("Bookmaker offers 2.25 odds ($100 stake)")
                            .font(.footnote.monospacedDigit())
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    Spacer()
                    Text(AppTheme.formatCurrency(ev, signed: true))
                        .font(.title2.bold().monospacedDigit())
                        .foregroundColor(statusColor)
                }

                ProbabilityEdgeGauge(impliedPercent: implied, truePercent: estimatedWinPercent)

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Your estimate")
                            .font(.caption)
                            .foregroundColor(AppTheme.textSecondary)
                        Spacer()
                        Text("\(AppTheme.formatPercent(estimatedWinPercent, decimals: 0)) (\(AppTheme.formatPercent(edge, signed: true)) edge)")
                            .font(.caption.bold().monospacedDigit())
                            .foregroundColor(statusColor)
                    }

                    Slider(value: $estimatedWinPercent, in: 25...65, step: 1)
                        .tint(statusColor)
                        .accessibilityLabel("Estimated true win probability")
                        .accessibilityValue("\(Int(estimatedWinPercent)) percent")
                }

                Text(
                    isPositive
                        ? "Above 44.4% break-even: the bookmaker underpriced this outcome."
                        : (isNegative
                           ? "Below 44.4% break-even: the price does not compensate for the risk."
                           : "Right on break-even: zero statistical edge.")
                )
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

private struct VarianceSketchProofCard: View {
    // Illustrative deterministic +EV sample path showing a realistic drawdown along a rising EV slope.
    private let sampleActual: [Double] = [
        1000, 1060, 1010, 960, 1020, 970, 920, 870, 825, 885,
        835, 790, 745, 805, 865, 815, 880, 945, 895, 965,
        1030, 980, 1050, 1120, 1070, 1140, 1210, 1160, 1235, 1310
    ]

    var body: some View {
        let count = sampleActual.count - 1
        let points: [SimulationPoint] = sampleActual.enumerated().map { index, value in
            let expected = 1000.0 + (Double(index) * 12.5)
            return SimulationPoint(step: index, actualBankroll: value, expectedBankroll: expected)
        }

        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("A positive edge is never a straight line")
                        .font(AppTheme.Typography.editorialHeadline(.title3))
                        .foregroundColor(AppTheme.textPrimary)
                    Text("Illustrative 30-bet sample on a +EV line: even profitable models absorb steep drawdowns.")
                        .font(.footnote)
                        .foregroundColor(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                BankrollChartView(
                    title: "Illustrative +EV path vs. theoretical expectation",
                    points: points,
                    startingBankroll: 1000,
                    xAxisLabel: "Bets",
                    animationTrigger: 0,
                    isInteractive: false,
                    compactHeight: 155
                )

                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Peak-to-trough dip")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textSecondary)
                        Text("-29.7% ($745 low)")
                            .font(.subheadline.bold().monospacedDigit())
                            .foregroundColor(AppTheme.lossText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("After \(count) bets")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textSecondary)
                        Text("$1,310 (+$310)")
                            .font(.subheadline.bold().monospacedDigit())
                            .foregroundColor(AppTheme.emerald)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(12)
                .background(AppTheme.elevatedSurface)
                .cornerRadius(AppTheme.CornerRadius.control)
            }
        }
    }
}

private struct CasinoPocketProofCard: View {
    @State private var selectedVariant: RouletteVariant = .european37

    var body: some View {
        let total = selectedVariant.pocketCount
        let rb = selectedVariant.redBlackPocketCountEach
        let green = selectedVariant.greenPocketCount
        let redFraction = Double(rb) / Double(total)
        let greenFraction = Double(green) / Double(total)

        LedgerSurface(background: AppTheme.feltSurface, borderColor: AppTheme.brass.opacity(0.45), padding: 20) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Where the green pockets lock the edge")
                        .font(AppTheme.Typography.editorialHeadline(.title3))
                        .foregroundColor(AppTheme.textPrimary)
                    Text("Red and Black pay 2x as if there were no zeros. The green pockets tip every spin to the house.")
                        .font(.footnote)
                        .foregroundColor(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                DeskSegmentedControl(
                    options: [RouletteVariant.european37, RouletteVariant.american38],
                    selection: selectedVariant == .mini19 ? .european37 : selectedVariant,
                    title: \.displayName,
                    onSelect: { selectedVariant = $0 }
                )

                GeometryReader { geo in
                    let width = max(geo.size.width, 1)
                    HStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 5)
                            .fill(AppTheme.crimson)
                            .frame(width: width * CGFloat(redFraction) - 2)
                            .overlay(
                                Text("\(rb) Red")
                                    .font(.caption2.bold().monospacedDigit())
                                    .foregroundColor(AppTheme.textPrimary)
                            )

                        RoundedRectangle(cornerRadius: 5)
                            .fill(AppTheme.wheelBlack)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5)
                                    .stroke(AppTheme.border.opacity(0.6), lineWidth: 1)
                            )
                            .frame(width: width * CGFloat(redFraction) - 2)
                            .overlay(
                                Text("\(rb) Black")
                                    .font(.caption2.bold().monospacedDigit())
                                    .foregroundColor(AppTheme.textPrimary)
                            )

                        RoundedRectangle(cornerRadius: 5)
                            .fill(AppTheme.emerald)
                            .frame(width: max(width * CGFloat(greenFraction), 32))
                            .overlay(
                                Text(green == 1 ? "0" : "0/00")
                                    .font(.caption2.bold().monospacedDigit())
                                    .foregroundColor(AppTheme.canvas)
                            )
                    }
                }
                .frame(height: 36)

                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Red / Black win rate")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textSecondary)
                        Text(AppTheme.formatPercent(redFraction * 100.0, decimals: 2))
                            .font(.headline.monospacedDigit())
                            .foregroundColor(AppTheme.textPrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Fixed house edge")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textSecondary)
                        Text(AppTheme.formatPercent(-selectedVariant.houseEdgePercent, decimals: 2))
                            .font(.headline.monospacedDigit())
                            .foregroundColor(AppTheme.lossText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(12)
                .background(AppTheme.surface.opacity(0.85))
                .cornerRadius(AppTheme.CornerRadius.control)
            }
        }
    }
}
