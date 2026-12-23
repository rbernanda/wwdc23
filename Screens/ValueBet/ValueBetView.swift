import SwiftUI

struct ValueBetView: View {
    @ObservedObject var viewModel: ValueBetViewModel

    private let evSteps: [(number: String, title: String, detail: String)] = [
        ("1", "Pick an odds format and stake", "Switch between Decimal, American, or Fractional odds and enter the amount you plan to risk."),
        ("2", "Enter odds and true probability", "Compare the bookmaker's line against your own estimated chance of winning."),
        ("3", "Size your wager with Kelly", "Optionally add your total bankroll to see Quarter, Half, and Full Kelly limits before risking too much.")
    ]

    private let vigSteps: [(number: String, title: String, detail: String)] = [
        ("1", "Choose 2-way or 3-way", "Use 2-way for moneylines and spreads, or 3-way for soccer 1X2 markets with a draw."),
        ("2", "Enter every outcome's odds", "The calculator sums implied probabilities to reveal the bookmaker's overround and hold."),
        ("3", "Send fair odds to EV", "Tap Test in EV on any outcome to see how much negative EV the bookmaker's vig introduces.")
    ]

    private let varianceSteps: [(number: String, title: String, detail: String)] = [
        ("1", "Use your current bet or a preset", "Simulates repeated bets using the odds, probability, and bankroll from your EV calculator."),
        ("2", "Compare Fixed Stake vs. Kelly", "See how Half Kelly protects against ruin while oversized fixed stakes can wipe out even a +EV bet."),
        ("3", "Run multiple times", "Notice how identical probabilities produce very different paths and drawdowns over 200 to 500 bets.")
    ]

    var body: some View {
        GeometryReader { geometry in
            let isWide = geometry.size.width >= AppTheme.Layout.wideBreakpoint

            ScrollView {
                VStack(spacing: 24) {
                    toolModePicker
                        .frame(maxWidth: isWide ? 540 : AppTheme.Layout.readableMaxWidth)

                    if isWide {
                        HStack(alignment: .top, spacing: 40) {
                            activeCalculatorCard
                                .frame(maxWidth: 480)

                            guideSection
                                .frame(maxWidth: 440, alignment: .leading)
                        }
                        .frame(maxWidth: .infinity)
                    } else {
                        VStack(alignment: .leading, spacing: 24) {
                            guideHeader
                            activeCalculatorCard
                            stepsSection
                            formulaCallout
                        }
                        .frame(maxWidth: AppTheme.Layout.readableMaxWidth, alignment: .leading)
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 28)
            }
        }
    }

    private var toolModePicker: some View {
        HStack(spacing: 8) {
            ForEach(ValueBetTool.allCases) { tool in
                let isSelected = viewModel.activeTool == tool
                Button {
                    viewModel.activeTool = tool
                } label: {
                    HStack(spacing: 5) {
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.caption2.bold())
                                .accessibilityHidden(true)
                        }
                        Text(tool.title)
                            .font(.caption.bold())
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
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
                .accessibilityLabel("Switch to \(tool.title)")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }

    @ViewBuilder
    private var activeCalculatorCard: some View {
        switch viewModel.activeTool {
        case .evAndKelly:
            ValueBetCalculatorCard(viewModel: viewModel, showKellySection: true)
        case .bookmakerVig:
            VigCalculatorCard(viewModel: viewModel)
        case .varianceLab:
            ValueBetVarianceView(viewModel: viewModel)
        }
    }

    private var guideHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(guideTitle)
                .font(.largeTitle.bold())
                .foregroundColor(AppTheme.textPrimary)

            Text(guideSubtitle)
                .font(.body)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var guideTitle: String {
        switch viewModel.activeTool {
        case .evAndKelly:
            return "Value Bet & Bankroll Sizing"
        case .bookmakerVig:
            return "Bookmaker Vig & No-Vig Odds"
        case .varianceLab:
            return "Long-Run Variance & Drawdowns"
        }
    }

    private var guideSubtitle: String {
        switch viewModel.activeTool {
        case .evAndKelly:
            return "Measure expected value across odds formats and check whether your stake fits disciplined Kelly bankroll limits."
        case .bookmakerVig:
            return "Strip out a bookmaker's built-in margin to uncover the fair market probabilities behind any 2-way or 3-way line."
        case .varianceLab:
            return "Even with a real statistical edge, random losing streaks create painful bankroll swings. Simulate 200 or 500 bets to see why sizing matters."
        }
    }

    private var stepsSection: some View {
        let activeSteps: [(number: String, title: String, detail: String)]
        switch viewModel.activeTool {
        case .evAndKelly:
            activeSteps = evSteps
        case .bookmakerVig:
            activeSteps = vigSteps
        case .varianceLab:
            activeSteps = varianceSteps
        }

        return VStack(alignment: .leading, spacing: 14) {
            ForEach(activeSteps, id: \.number) { step in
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
            Text("Key Math")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.amber)

            switch viewModel.activeTool {
            case .evAndKelly:
                Text("EV = (Win % x Profit) - (Loss % x Stake)")
                    .font(.subheadline.monospacedDigit())
                    .foregroundColor(AppTheme.textPrimary)

                Text("Kelly f* = (b x p - q) / b")
                    .font(.subheadline.monospacedDigit())
                    .foregroundColor(AppTheme.textPrimary)

                Text("Where b = Decimal Odds - 1, p = win probability, and q = 1 - p. Many disciplined bettors cap stakes at Half Kelly to limit drawdowns.")
                    .font(.footnote)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

            case .bookmakerVig:
                Text("Overround = (Sum of 1 / Odds) - 1")
                    .font(.subheadline.monospacedDigit())
                    .foregroundColor(AppTheme.textPrimary)

                Text("Fair Prob = Implied Prob / Total Implied")
                    .font(.subheadline.monospacedDigit())
                    .foregroundColor(AppTheme.textPrimary)

                Text("Bookmaker hold equals 1 - (1 / Total Implied). Removing overround proportionally reveals the no-vig fair price.")
                    .font(.footnote)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

            case .varianceLab:
                Text("Max Drawdown = Peak Bankroll - Subsequent Low")
                    .font(.subheadline.monospacedDigit())
                    .foregroundColor(AppTheme.textPrimary)

                Text("Expected value describes the long-run average, not a smooth straight line. Over-betting magnifies drawdowns faster than it grows returns.")
                    .font(.footnote)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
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
