import SwiftUI

struct ValueBetView: View {
    @ObservedObject var viewModel: ValueBetViewModel

    private let steps: [(number: String, title: String, detail: String)] = [
        ("1", "Enter your stake", "How much money you plan to risk on the bet."),
        ("2", "Enter decimal odds", "The payout multiplier offered by the bookmaker (for example, 1.90 or 2.10)."),
        ("3", "Enter your true probability", "Your estimated chance of winning, from 0% to 100%.")
    ]

    var body: some View {
        GeometryReader { geometry in
            let isWide = geometry.size.width >= AppTheme.Layout.wideBreakpoint

            ScrollView {
                Group {
                    if isWide {
                        HStack(alignment: .center, spacing: 40) {
                            ValueBetCalculatorCard(viewModel: viewModel)
                                .frame(maxWidth: 440)

                            guideSection
                                .frame(maxWidth: 460, alignment: .leading)
                        }
                        .frame(maxWidth: .infinity, minHeight: max(geometry.size.height - 64, 0))
                    } else {
                        VStack(alignment: .leading, spacing: 24) {
                            guideHeader
                            ValueBetCalculatorCard(viewModel: viewModel)
                            stepsSection
                            formulaCallout
                        }
                        .frame(maxWidth: AppTheme.Layout.readableMaxWidth, alignment: .leading)
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 32)
            }
        }
    }

    private var guideHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("How to calculate a value bet")
                .font(.largeTitle.bold())
                .foregroundColor(AppTheme.textPrimary)

            Text("Compare a bookmaker's decimal odds against your own win probability to see whether a bet has positive expected value.")
                .font(.body)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(steps, id: \.number) { step in
                HStack(alignment: .top, spacing: 12) {
                    Text(step.number)
                        .font(.subheadline.bold().monospacedDigit())
                        .foregroundColor(AppTheme.canvas)
                        .frame(width: 26, height: 26)
                        .background(AppTheme.amber)
                        .cornerRadius(6)
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(step.title)
                            .font(.headline)
                            .foregroundColor(AppTheme.textPrimary)
                        Text(step.detail)
                            .font(.subheadline)
                            .foregroundColor(AppTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    private var formulaCallout: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Formula")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.amber)

            Text("EV = (Win % × Profit) - (Loss % × Stake)")
                .font(.subheadline.monospacedDigit())
                .foregroundColor(AppTheme.textPrimary)

            Text("Where Profit = (Decimal Odds - 1) × Stake. A positive EV means the odds beat your true probability.")
                .font(.footnote)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.CornerRadius.control)
    }

    private var guideSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            guideHeader
            stepsSection
            formulaCallout
        }
    }
}

struct ValueBetView_Previews: PreviewProvider {
    static var previews: some View {
        ValueBetView(viewModel: ValueBetViewModel())
            .background(AppTheme.canvas)
            .preferredColorScheme(.dark)
    }
}
