import SwiftUI

@main
struct MyApp: App {
    @State private var selectedTab: AppTab = .home
    @StateObject private var homeViewModel = HomeViewModel()
    @StateObject private var homeCalculatorViewModel = ValueBetViewModel()
    @StateObject private var valueBetViewModel = ValueBetViewModel()
    @StateObject private var challengeViewModel = ChallengeViewModel()
    @StateObject private var rouletteViewModel = RouletteViewModel()

    var body: some Scene {
        WindowGroup {
            EditorialAppShell(
                selectedTab: $selectedTab,
                homeViewModel: homeViewModel,
                homeCalculatorViewModel: homeCalculatorViewModel,
                valueBetViewModel: valueBetViewModel,
                challengeViewModel: challengeViewModel,
                rouletteViewModel: rouletteViewModel
            )
            .tint(AppTheme.brass)
            .preferredColorScheme(.dark)
        }
    }
}

private struct EditorialAppShell: View {
    @Binding var selectedTab: AppTab
    @ObservedObject var homeViewModel: HomeViewModel
    @ObservedObject var homeCalculatorViewModel: ValueBetViewModel
    @ObservedObject var valueBetViewModel: ValueBetViewModel
    @ObservedObject var challengeViewModel: ChallengeViewModel
    @ObservedObject var rouletteViewModel: RouletteViewModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var navIndicatorNamespace

    var body: some View {
        GeometryReader { geometry in
            let isWideShell = geometry.size.width >= AppTheme.Layout.wideBreakpoint

            ZStack {
                AppTheme.canvas.ignoresSafeArea()

                if isWideShell {
                    VStack(spacing: 0) {
                        wideMastheadBar
                        activeScreenContent
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                } else {
                    activeScreenContent
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .safeAreaInset(edge: .bottom, spacing: 0) {
                            compactBottomDock
                        }
                }
            }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: selectedTab)
        }
    }

    @ViewBuilder
    private var activeScreenContent: some View {
        switch selectedTab {
        case .home:
            HomeView(
                viewModel: homeViewModel,
                calculatorViewModel: homeCalculatorViewModel,
                onStartChallenge: {
                    selectedTab = .challenge
                },
                onStartRoulette: {
                    selectedTab = .roulette
                }
            )
        case .valueBet:
            ValueBetView(viewModel: valueBetViewModel)
        case .challenge:
            ChallengeView(viewModel: challengeViewModel)
        case .roulette:
            RouletteView(viewModel: rouletteViewModel)
        }
    }

    private var wideMastheadBar: some View {
        HStack(spacing: 20) {
            Button {
                selectedTab = .home
            } label: {
                HStack(spacing: 10) {
                    Rectangle()
                        .fill(AppTheme.brass)
                        .frame(width: 3, height: 22)
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 1) {
                        Text("Gambling For Living?")
                            .font(AppTheme.Typography.display(17, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)
                        Text("Probability & House Edge Desk")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textSecondary)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Gambling For Living?, return to Home")

            Spacer(minLength: 16)

            HStack(spacing: 6) {
                ForEach(AppTab.allCases) { tab in
                    let isSelected = selectedTab == tab
                    Button {
                        selectedTab = tab
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: tab.systemImage)
                                .font(.subheadline.weight(isSelected ? .semibold : .regular))
                                .foregroundColor(isSelected ? AppTheme.brass : AppTheme.textSecondary)
                                .accessibilityHidden(true)

                            Text(tab.title)
                                .font(.subheadline.weight(isSelected ? .semibold : .medium))
                                .foregroundColor(isSelected ? AppTheme.textPrimary : AppTheme.textSecondary)
                        }
                        .padding(.horizontal, 14)
                        .frame(minHeight: AppTheme.Layout.minimumTapTarget)
                        .background(
                            ZStack(alignment: .bottom) {
                                if isSelected {
                                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                                        .fill(AppTheme.elevatedSurface)
                                        .matchedGeometryEffect(id: "wideNavBg", in: navIndicatorNamespace)

                                    Rectangle()
                                        .fill(AppTheme.brass)
                                        .frame(height: 2)
                                        .padding(.horizontal, 12)
                                        .matchedGeometryEffect(id: "wideNavRule", in: navIndicatorNamespace)
                                }
                            }
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(DeskPressButtonStyle())
                    .keyboardShortcut(KeyEquivalent(tab.shortcutDigit), modifiers: .command)
                    .accessibilityLabel(tab.title)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 10)
        .background(AppTheme.surface)
        .overlay(
            Rectangle()
                .fill(AppTheme.hairline)
                .frame(height: 1),
            alignment: .bottom
        )
    }

    private var compactBottomDock: some View {
        HStack(spacing: 4) {
            ForEach(AppTab.allCases) { tab in
                let isSelected = selectedTab == tab
                Button {
                    selectedTab = tab
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            if isSelected {
                                Rectangle()
                                    .fill(AppTheme.brass)
                                    .frame(width: 28, height: 2)
                                    .matchedGeometryEffect(id: "compactNavRule", in: navIndicatorNamespace)
                            } else {
                                Color.clear.frame(width: 28, height: 2)
                            }
                        }

                        Image(systemName: tab.systemImage)
                            .font(.system(size: 18, weight: isSelected ? .semibold : .regular))
                            .foregroundColor(isSelected ? AppTheme.brass : AppTheme.textSecondary)
                            .accessibilityHidden(true)

                        Text(tab.title)
                            .font(.caption2.weight(isSelected ? .semibold : .medium))
                            .foregroundColor(isSelected ? AppTheme.textPrimary : AppTheme.textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .contentShape(Rectangle())
                }
                .buttonStyle(DeskPressButtonStyle())
                .keyboardShortcut(KeyEquivalent(tab.shortcutDigit), modifiers: .command)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 4)
        .padding(.bottom, 6)
        .background(
            AppTheme.surface
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(
            Rectangle()
                .fill(AppTheme.hairline)
                .frame(height: 1),
            alignment: .top
        )
    }
}
