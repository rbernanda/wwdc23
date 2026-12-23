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

    var body: some View {
        GeometryReader { geometry in
            let isWide = geometry.size.width >= AppTheme.Layout.wideBreakpoint

            ScrollView {
                VStack(spacing: 24) {
                    toolModePicker
                        .frame(maxWidth: isWide ? 420 : AppTheme.Layout.readableMaxWidth)

                    if isWide {
                        HStack(alignment: .top, spacing: 40) {
                            activeCalculatorCard
                                .frame(maxWidth: 460)

                            guideSection
                                .frame(maxWidth: 460, alignment: .leading)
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
                    HStack(spacing: 6) {
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.caption.bold())
                                .accessibilityHidden(true)
                        }
                        Text(tool.title)
                            .font(.subheadline.bold())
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
                .accessibilityLabel("Switch to \(tool.title) calculator")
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
        }
    }

    private var guideHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(
                viewModel.activeTool == .evAndKelly
                    ? "Value Bet & Bankroll Sizing"
                    : "Bookmaker Vig & No-Vig Odds"
            )
            .font(.largeTitle.bold())
            .foregroundColor(AppTheme.textPrimary)

            Text(
                viewModel.activeTool == .evAndKelly
                    ? "Measure expected value across odds formats and check whether your stake fits disciplined Kelly bankroll limits."
                    : "Strip out a bookmaker's built-in margin to uncover the fair market probabilities behind any 2-way or 3-way line."
            )
            .font(.body)
            .foregroundColor(AppTheme.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var stepsSection: some View {
        let activeSteps = viewModel.activeTool == .evAndKelly ? evSteps : vigSteps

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
            Text("Formulas")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.amber)

            if viewModel.activeTool == .evAndKelly {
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
            } else {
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
