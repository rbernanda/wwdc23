import Foundation

enum AppTab: String, CaseIterable, Hashable {
    case home
    case valueBet
    case roulette

    var title: String {
        switch self {
        case .home:
            return "Home"
        case .valueBet:
            return "Value Bet"
        case .roulette:
            return "Roulette"
        }
    }

    var systemImage: String {
        switch self {
        case .home:
            return "house"
        case .valueBet:
            return "chart.line.uptrend.xyaxis"
        case .roulette:
            return "gamecontroller"
        }
    }
}
