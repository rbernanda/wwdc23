import Foundation

enum AppTab: String, CaseIterable, Hashable, Identifiable {
    case home
    case valueBet
    case challenge
    case roulette

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home:
            return "Home"
        case .valueBet:
            return "Value Bet"
        case .challenge:
            return "Challenge"
        case .roulette:
            return "Roulette"
        }
    }

    var systemImage: String {
        switch self {
        case .home:
            return "book"
        case .valueBet:
            return "chart.line.uptrend.xyaxis"
        case .challenge:
            return "checkmark.seal"
        case .roulette:
            return "circle.grid.cross"
        }
    }

    var shortcutDigit: Character {
        switch self {
        case .home:
            return "1"
        case .valueBet:
            return "2"
        case .challenge:
            return "3"
        case .roulette:
            return "4"
        }
    }
}
