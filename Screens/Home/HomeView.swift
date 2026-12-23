import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: HomeViewModel
    @ObservedObject var calculatorViewModel: ValueBetViewModel
    let onStartChallenge: () -> Void
    let onStartRoulette: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var typedSubtitle: String = ""
    @State private var slideOpacity: Double = 1.0

    var body: some View {
        GeometryReader { geometry in
            let isWide = geometry.size.width >= AppTheme.Layout.wideBreakpoint

            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 28) {
                        if viewModel.currentSlide.showsCalculator {
                            calculatorChapterLayout(isWide: isWide)
                        } else if viewModel.isLastSlide {
                            finalChapterLayout(isWide: isWide)
                        } else {
                            editorialSplitLayout(isWide: isWide)
                        }
                    }
                    .frame(maxWidth: AppTheme.Layout.maxWorkbenchWidth, alignment: .leading)
                    .padding(.horizontal, isWide ? 36 : 20)
                    .padding(.vertical, isWide ? 36 : 24)
                    .frame(maxWidth: .infinity, minHeight: max(geometry.size.height - 92, 0), alignment: .center)
                    .opacity(reduceMotion ? 1.0 : slideOpacity)
                }

                chapterFooterBar(isWide: isWide)
            }
        }
        .onAppear {
            animateSlideEntrance()
        }
        .onChange(of: viewModel.step) { _ in
            animateSlideEntrance()
        }
        .task(id: viewModel.showsIntroHeader) {
            await runSubtitleTypewriter()
        }
    }

    @ViewBuilder
    private func editorialSplitLayout(isWide: Bool) -> some View {
        if isWide {
            HStack(alignment: .center, spacing: 44) {
                editorialProseColumn
                    .frame(maxWidth: .infinity, alignment: .leading)

                StoryVisualStage(slideIndex: viewModel.step)
                    .frame(maxWidth: 460)
            }
        } else {
            VStack(alignment: .leading, spacing: 24) {
                editorialProseColumn
                StoryVisualStage(slideIndex: viewModel.step)
            }
            .frame(maxWidth: AppTheme.Layout.readableMaxWidth, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
    }

    private func calculatorChapterLayout(isWide: Bool) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            chapterMetaHeader
            editorialHeadlineBlock
            paragraphsBlock

            ValueBetCalculatorCard(
                viewModel: calculatorViewModel,
                showResetButton: true,
                showKellySection: false,
                useWideSplit: isWide
            )
            .padding(.top, 4)
        }
        .frame(maxWidth: isWide ? 940 : AppTheme.Layout.readableMaxWidth, alignment: .leading)
        .frame(maxWidth: .infinity)
    }

    private func finalChapterLayout(isWide: Bool) -> some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 14) {
                chapterMetaHeader
                editorialHeadlineBlock
                paragraphsBlock
            }
            .frame(maxWidth: AppTheme.Layout.readableMaxWidth, alignment: .leading)

            let cardSpacing: CGFloat = 18
            if isWide {
                HStack(alignment: .top, spacing: cardSpacing) {
                    challengeDestinationCard
                    rouletteDestinationCard
                }
            } else {
                VStack(spacing: cardSpacing) {
                    challengeDestinationCard
                    rouletteDestinationCard
                }
            }
        }
        .frame(maxWidth: isWide ? 940 : AppTheme.Layout.readableMaxWidth, alignment: .leading)
        .frame(maxWidth: .infinity)
    }

    private var editorialProseColumn: some View {
        VStack(alignment: .leading, spacing: 18) {
            if viewModel.showsIntroHeader {
                introBrandOpening
            } else {
                chapterMetaHeader
                editorialHeadlineBlock
            }

            BrassLedgerRule(highlightWidth: 48)

            paragraphsBlock
        }
    }

    private var introBrandOpening: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Text("Chapter \(viewModel.progressText)")
                    .font(.caption.weight(.semibold).monospacedDigit())
                    .foregroundColor(AppTheme.brass)
                Text("·")
                    .foregroundColor(AppTheme.textSecondary)
                    .accessibilityHidden(true)
                Text(viewModel.currentSlide.chapterLabel)
                    .font(.caption.weight(.medium))
                    .foregroundColor(AppTheme.textSecondary)
            }

            Image("logo")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 230, alignment: .leading)
                .accessibilityLabel("Gambling for Living?")

            Text(typedSubtitle.isEmpty ? " " : typedSubtitle)
                .font(AppTheme.Typography.editorialHeadline(.title2))
                .foregroundColor(AppTheme.textPrimary)
                .accessibilityLabel(viewModel.finalSubtitle)
        }
    }

    private var chapterMetaHeader: some View {
        HStack(spacing: 8) {
            Text("Chapter \(viewModel.progressText)")
                .font(.caption.weight(.semibold).monospacedDigit())
                .foregroundColor(AppTheme.brass)

            if !viewModel.currentSlide.chapterLabel.isEmpty {
                Text("·")
                    .foregroundColor(AppTheme.textSecondary)
                    .accessibilityHidden(true)

                Text(viewModel.currentSlide.chapterLabel)
                    .font(.caption.weight(.medium))
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
    }

    private var editorialHeadlineBlock: some View {
        Group {
            if !viewModel.currentSlide.headline.isEmpty {
                Text(viewModel.currentSlide.headline)
                    .font(AppTheme.Typography.editorialTitle(.largeTitle))
                    .foregroundColor(AppTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var paragraphsBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(viewModel.currentSlide.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph)
                    .font(.body)
                    .lineSpacing(5)
                    .foregroundColor(AppTheme.textSecondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var challengeDestinationCard: some View {
        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 22) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Image(systemName: "checkmark.seal")
                        .font(.title3)
                        .foregroundColor(AppTheme.emerald)
                        .accessibilityHidden(true)
                    Text("8-Round Decision Audit")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppTheme.emerald)
                }

                Text("Spot the Value Bet")
                    .font(AppTheme.Typography.editorialHeadline(.title2))
                    .foregroundColor(AppTheme.textPrimary)

                Text("Evaluate mispriced underdogs, heavy favorite traps, and vig lines. Graded on expected value process separately from short-term match luck.")
                    .font(.subheadline)
                    .lineSpacing(3)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                Button(action: onStartChallenge) {
                    Text("Start 8-Round Challenge")
                        .font(.subheadline.bold())
                        .foregroundColor(AppTheme.canvas)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(AppTheme.emerald)
                        .cornerRadius(AppTheme.CornerRadius.control)
                }
                .buttonStyle(DeskPressButtonStyle())
                .accessibilityLabel("Open Spot the Value Bet Challenge")
            }
        }
    }

    private var rouletteDestinationCard: some View {
        LedgerSurface(background: AppTheme.feltSurface, borderColor: AppTheme.brass.opacity(0.5), padding: 22) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Image(systemName: "circle.grid.cross")
                        .font(.title3)
                        .foregroundColor(AppTheme.brass)
                        .accessibilityHidden(true)
                    Text("Fixed House Edge Lab")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppTheme.brass)
                }

                Text("Roulette & Fast-Forward Lab")
                    .font(AppTheme.Typography.editorialHeadline(.title2))
                    .foregroundColor(AppTheme.textPrimary)

                Text("Spin Mini 19, European 37, and American 38 wheels or run 1,000-spin Monte Carlo and Martingale simulations against table limits.")
                    .font(.subheadline)
                    .lineSpacing(3)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                Button(action: onStartRoulette) {
                    Text("Open Roulette Table")
                        .font(.subheadline.bold())
                        .foregroundColor(AppTheme.textPrimary)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(AppTheme.crimson)
                        .cornerRadius(AppTheme.CornerRadius.control)
                }
                .buttonStyle(DeskPressButtonStyle())
                .accessibilityLabel("Open Roulette game")
            }
        }
    }

    private func chapterFooterBar(isWide: Bool) -> some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(AppTheme.hairline)
                .frame(height: 1)

            HStack(spacing: 10) {
                chapterProgressRail(showCounter: isWide)

                Spacer(minLength: 8)

                if viewModel.canGoBack {
                    Button(action: viewModel.prev) {
                        HStack(spacing: 5) {
                            Image(systemName: "chevron.left")
                                .font(.caption.bold())
                                .accessibilityHidden(true)
                            Text("Back")
                                .lineLimit(1)
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(AppTheme.textPrimary)
                        .padding(.horizontal, 14)
                        .frame(minWidth: AppTheme.Layout.minimumTapTarget, minHeight: AppTheme.Layout.minimumTapTarget)
                        .background(AppTheme.elevatedSurface)
                        .cornerRadius(AppTheme.CornerRadius.control)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                                .stroke(AppTheme.border.opacity(0.8), lineWidth: 1)
                        )
                    }
                    .buttonStyle(DeskPressButtonStyle())
                    .fixedSize(horizontal: true, vertical: false)
                    .accessibilityLabel("Previous chapter")
                    .keyboardShortcut(.leftArrow, modifiers: [])
                }

                if viewModel.isLastSlide {
                    Button(action: onStartRoulette) {
                        Text("Open Roulette")
                            .lineLimit(1)
                            .font(.subheadline.bold())
                            .foregroundColor(AppTheme.textPrimary)
                            .padding(.horizontal, 16)
                            .frame(minWidth: AppTheme.Layout.minimumTapTarget, minHeight: AppTheme.Layout.minimumTapTarget)
                            .background(AppTheme.crimson)
                            .cornerRadius(AppTheme.CornerRadius.control)
                    }
                    .buttonStyle(DeskPressButtonStyle())
                    .fixedSize(horizontal: true, vertical: false)
                    .accessibilityLabel("Open Roulette game")
                    .keyboardShortcut(.rightArrow, modifiers: [])
                } else {
                    Button(action: viewModel.next) {
                        HStack(spacing: 5) {
                            Text(isWide ? "Next Chapter" : "Next")
                                .lineLimit(1)
                            Image(systemName: "chevron.right")
                                .font(.caption.bold())
                                .accessibilityHidden(true)
                        }
                        .font(.subheadline.bold())
                        .foregroundColor(AppTheme.textPrimary)
                        .padding(.horizontal, 16)
                        .frame(minWidth: AppTheme.Layout.minimumTapTarget, minHeight: AppTheme.Layout.minimumTapTarget)
                        .background(AppTheme.crimson)
                        .cornerRadius(AppTheme.CornerRadius.control)
                    }
                    .buttonStyle(DeskPressButtonStyle())
                    .fixedSize(horizontal: true, vertical: false)
                    .accessibilityLabel("Next chapter")
                    .keyboardShortcut(.rightArrow, modifiers: [])
                }
            }
            .frame(maxWidth: AppTheme.Layout.maxWorkbenchWidth)
            .padding(.horizontal, isWide ? 36 : 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(AppTheme.canvas)
        }
    }

    private func chapterProgressRail(showCounter: Bool) -> some View {
        HStack(spacing: showCounter ? 6 : 5) {
            ForEach(viewModel.slides) { slide in
                let isCurrent = slide.id == viewModel.step
                let isVisited = slide.id <= viewModel.step
                Button {
                    viewModel.goTo(step: slide.id)
                } label: {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(isCurrent ? AppTheme.brass : (isVisited ? AppTheme.border : AppTheme.hairline))
                        .frame(width: isCurrent ? (showCounter ? 26 : 20) : (showCounter ? 12 : 9), height: 4)
                        .padding(.vertical, 20)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Chapter \(slide.id + 1): \(slide.chapterLabel)")
                .accessibilityAddTraits(isCurrent ? .isSelected : [])
            }

            if showCounter {
                Text(viewModel.progressText)
                    .font(.caption.monospacedDigit())
                    .foregroundColor(AppTheme.textSecondary)
                    .padding(.leading, 6)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.22), value: viewModel.step)
    }

    private func animateSlideEntrance() {
        if reduceMotion {
            slideOpacity = 1.0
            return
        }
        slideOpacity = 0.0
        withAnimation(.easeOut(duration: 0.3)) {
            slideOpacity = 1.0
        }
    }

    private func runSubtitleTypewriter() async {
        guard viewModel.showsIntroHeader else { return }
        if reduceMotion {
            typedSubtitle = viewModel.finalSubtitle
            return
        }

        typedSubtitle = ""
        for character in viewModel.finalSubtitle {
            do {
                try await Task.sleep(nanoseconds: 45_000_000)
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            typedSubtitle.append(character)
        }
    }
}
