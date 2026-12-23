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
            TabView(selection: $selectedTab) {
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
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(AppTheme.canvas.ignoresSafeArea())
                .tabItem {
                    Label(AppTab.home.title, systemImage: AppTab.home.systemImage)
                }
                .tag(AppTab.home)

                ValueBetView(viewModel: valueBetViewModel)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppTheme.canvas.ignoresSafeArea())
                    .tabItem {
                        Label(AppTab.valueBet.title, systemImage: AppTab.valueBet.systemImage)
                    }
                    .tag(AppTab.valueBet)

                ChallengeView(viewModel: challengeViewModel)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppTheme.canvas.ignoresSafeArea())
                    .tabItem {
                        Label(AppTab.challenge.title, systemImage: AppTab.challenge.systemImage)
                    }
                    .tag(AppTab.challenge)

                RouletteView(viewModel: rouletteViewModel)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppTheme.canvas.ignoresSafeArea())
                    .tabItem {
                        Label(AppTab.roulette.title, systemImage: AppTab.roulette.systemImage)
                    }
                    .tag(AppTab.roulette)
            }
            .tint(AppTheme.amber)
            .preferredColorScheme(.dark)
        }
    }
}
