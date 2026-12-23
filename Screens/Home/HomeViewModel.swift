import Foundation

struct StorySlide: Identifiable, Equatable, Sendable {
    let id: Int
    let chapterLabel: String
    let headline: String
    let paragraphs: [String]
    let showsCalculator: Bool

    init(
        id: Int,
        chapterLabel: String = "",
        headline: String = "",
        paragraphs: [String],
        showsCalculator: Bool = false
    ) {
        self.id = id
        self.chapterLabel = chapterLabel
        self.headline = headline
        self.paragraphs = paragraphs
        self.showsCalculator = showsCalculator
    }
}

@MainActor
final class HomeViewModel: ObservableObject {
    nonisolated static let defaultSlides: [StorySlide] = [
        StorySlide(
            id: 0,
            chapterLabel: "The Business Model",
            headline: "How bookmakers guarantee a profit",
            paragraphs: [
                "To beat bookmakers, we need to understand their business model. Bookmakers make money by accepting bets on a market and pricing it in a way that gives them an edge over bettors.",
                "This edge is often referred to as the 'margin' or 'vig', which works like a built-in fee they charge for taking bets."
            ]
        ),
        StorySlide(
            id: 1,
            chapterLabel: "The 1.90 Price Cut",
            headline: "Where the 5% hold hides in plain sight",
            paragraphs: [
                "For example, if a bookmaker sets the decimal odds of a team winning a fair match at 2.00, that reflects a 50% implied win probability.",
                "In practice, they often price both sides at 1.90 instead. Each side carries a 52.6% implied probability (1 / 1.90), creating a 5.26% overround above 100%.",
                "At 1.90 odds on a true 50/50 outcome, every $100 wager returns $90 in profit when it wins and loses $100 when it misses, leaving the bookmaker with an expected $5 profit (5.0% hold) per $100 bet."
            ]
        ),
        StorySlide(
            id: 2,
            chapterLabel: "Beating the Price",
            headline: "Turning probability in your favor",
            paragraphs: [
                "Now that we know how bookmakers make money, how can bettors beat them?",
                "Bookmakers are not infallible and occasionally misprice a match, which means their advantage can be overcome.",
                "That is the idea behind value betting: placing bets only when your true chance of winning is higher than the probability implied by the bookmaker's odds."
            ]
        ),
        StorySlide(
            id: 3,
            chapterLabel: "The Cost of Variance",
            headline: "Why an edge still feels like losing",
            paragraphs: [
                "Do you see the pattern?",
                "You turn the math around. If you identify mispriced odds consistently and accurately, you can expect a profit over the long run.",
                "Doing this well takes deep knowledge of the teams, players, and match conditions, plus disciplined bankroll management to limit risk on every bet.",
                "Even with an edge, variance makes it a difficult and risky way to earn a living."
            ]
        ),
        StorySlide(
            id: 4,
            chapterLabel: "Interactive Check",
            headline: "Test expected value yourself",
            paragraphs: [
                "Try the value bet calculator below. To keep it simple, assume you already have an estimate of the true win probability from your research."
            ],
            showsCalculator: true
        ),
        StorySlide(
            id: 5,
            chapterLabel: "Fixed House Odds",
            headline: "Why casino wheels cannot be beaten",
            paragraphs: [
                "However, value betting does not work for casino games like roulette or slots, where the odds are mathematically fixed against you no matter what you do.",
                "Every payout is priced below its true probability, so players start at a disadvantage on every single spin.",
                "Oddsmakers can make mistakes, but fixed payout tables do not."
            ]
        ),
        StorySlide(
            id: 6,
            chapterLabel: "Put It to the Test",
            headline: "Two tables to explore the math",
            paragraphs: [
                "Put the math to the test in two ways: try the Spot the Value Bet Challenge to practice separating EV process from luck, or open the Roulette table and Fast-Forward Lab to see the house edge in action.",
                "Have fun, and gamble responsibly."
            ]
        )
    ]

    let slides: [StorySlide]
    let finalSubtitle: String = "... Can we?"

    @Published private(set) var step: Int = 0

    init(slides: [StorySlide] = HomeViewModel.defaultSlides) {
        precondition(!slides.isEmpty, "HomeViewModel requires at least one slide.")
        self.slides = slides
    }

    var currentSlide: StorySlide {
        slides[step]
    }

    var showsIntroHeader: Bool {
        step == 0
    }

    var canGoBack: Bool {
        step > 0
    }

    var isLastSlide: Bool {
        step == slides.count - 1
    }

    var progressText: String {
        "\(step + 1) of \(slides.count)"
    }

    func next() {
        guard step < slides.count - 1 else { return }
        step += 1
    }

    func prev() {
        guard step > 0 else { return }
        step -= 1
    }

    func goTo(step target: Int) {
        guard slides.indices.contains(target) else { return }
        step = target
    }
}
