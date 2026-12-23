import SwiftUI

struct ValueBetView: View {
    @ObservedObject var viewModel: ValueBetViewModel

    var body: some View {
        GeometryReader { geometry in
            let isWide = geometry.size.width >= AppTheme.Layout.wideBreakpoint

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    workbenchHeader(isWide: isWide)

                    Group {
                        switch viewModel.activeTool {
                        case .evAndKelly:
                            ValueBetCalculatorCard(
                                viewModel: viewModel,
                                showResetButton: true,
                                showKellySection: true,
                                showOddsFormatPicker: false,
                                useWideSplit: isWide
                            )
                        case .bookmakerVig:
                            VigCalculatorCard(
                                viewModel: viewModel,
                                showOddsFormatPicker: false,
                                useWideSplit: isWide
                            )
                        case .varianceLab:
                            ValueBetVarianceView(
                                viewModel: viewModel,
                                useWideSplit: isWide
                            )
                        }
                    }
                }
                .frame(maxWidth: AppTheme.Layout.maxWorkbenchWidth, alignment: .leading)
                .padding(.horizontal, isWide ? 32 : 18)
                .padding(.vertical, isWide ? 28 : 20)
                .frame(maxWidth: .infinity)
            }
        }
    }

    @ViewBuilder
    private func workbenchHeader(isWide: Bool) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            if isWide {
                HStack(alignment: .bottom, spacing: 24) {
                    titleAndSubtitle
                    Spacer(minLength: 16)
                    oddsFormatSelector
                        .frame(width: 280)
                }
            } else {
                titleAndSubtitle
                oddsFormatSelector
            }

            DeskSegmentedControl(
                options: ValueBetTool.allCases,
                selection: viewModel.activeTool,
                title: \.title,
                accessibilityLabelForOption: { "Switch to \($0.title)" },
                onSelect: { viewModel.activeTool = $0 }
            )
            .frame(maxWidth: isWide ? 520 : .infinity)
        }
    }

    private var titleAndSubtitle: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(toolTitle)
                .font(AppTheme.Typography.editorialTitle(.largeTitle))
                .foregroundColor(AppTheme.textPrimary)

            Text(toolSubtitle)
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var oddsFormatSelector: some View {
        DeskSegmentedControl(
            options: OddsFormat.allCases,
            selection: viewModel.oddsFormat,
            title: \.displayName,
            accessibilityLabelForOption: { "Odds format: \($0.displayName)" },
            onSelect: { viewModel.setOddsFormat($0) }
        )
    }

    private var toolTitle: String {
        switch viewModel.activeTool {
        case .evAndKelly:
            return "Value Bet & Kelly Sizing"
        case .bookmakerVig:
            return "Bookmaker Vig & Fair Odds"
        case .varianceLab:
            return "Long-Run Variance Lab"
        }
    }

    private var toolSubtitle: String {
        switch viewModel.activeTool {
        case .evAndKelly:
            return "Measure expected value against bookmaker lines and check Kelly bankroll limits."
        case .bookmakerVig:
            return "Strip out overround on 2-way and 3-way markets to uncover true no-vig probabilities."
        case .varianceLab:
            return "Simulate 200 or 500 repeated bets to compare Fixed Stake, Half Kelly, and Full Kelly drawdowns."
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
