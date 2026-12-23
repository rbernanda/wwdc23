import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: HomeViewModel
    @ObservedObject var calculatorViewModel: ValueBetViewModel
    let onStartChallenge: () -> Void
    let onStartRoulette: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var typedSubtitle: String = ""
    @State private var textOpacity: Double = 0

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geometry in
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        if viewModel.showsIntroHeader {
                            introHeader
                        }

                        VStack(alignment: .leading, spacing: 14) {
                            ForEach(Array(viewModel.currentSlide.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                                Text(paragraph)
                                    .font(.title3)
                                    .foregroundColor(AppTheme.textSecondary)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .opacity(reduceMotion ? 1.0 : textOpacity)

                        if viewModel.currentSlide.showsCalculator {
                            ValueBetCalculatorCard(
                                viewModel: calculatorViewModel,
                                showResetButton: true
                            )
                            .padding(.top, 8)
                        }
                    }
                    .frame(maxWidth: AppTheme.Layout.readableMaxWidth, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 32)
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height, alignment: .center)
                }
            }

            navigationBar
                .frame(maxWidth: AppTheme.Layout.readableMaxWidth)
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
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

    private var introHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image("logo")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 220, alignment: .leading)
                .accessibilityLabel("Gambling for Living?")

            Text(typedSubtitle.isEmpty ? " " : typedSubtitle)
                .font(.headline)
                .foregroundColor(AppTheme.textPrimary)
                .accessibilityLabel(viewModel.finalSubtitle)
        }
    }

    private var navigationBar: some View {
        HStack(spacing: 10) {
            Text(viewModel.progressText)
                .font(.footnote.monospacedDigit())
                .foregroundColor(AppTheme.textSecondary)

            Spacer()

            Button(action: viewModel.prev) {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.left")
                        .accessibilityHidden(true)
                    Text("Back")
                }
                .font(.subheadline.bold())
                .foregroundColor(AppTheme.textPrimary)
                .padding(.horizontal, 14)
                .frame(minWidth: AppTheme.Layout.minimumTapTarget, minHeight: AppTheme.Layout.minimumTapTarget)
                .background(AppTheme.elevatedSurface)
                .cornerRadius(AppTheme.CornerRadius.control)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                        .stroke(AppTheme.border, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .opacity(viewModel.canGoBack ? 1 : 0)
            .disabled(!viewModel.canGoBack)
            .accessibilityLabel("Previous slide")
            .keyboardShortcut(.leftArrow, modifiers: [])

            if viewModel.isLastSlide {
                Button(action: onStartChallenge) {
                    Text("Challenge")
                        .font(.subheadline.bold())
                        .foregroundColor(AppTheme.canvas)
                        .padding(.horizontal, 14)
                        .frame(minWidth: AppTheme.Layout.minimumTapTarget, minHeight: AppTheme.Layout.minimumTapTarget)
                        .background(AppTheme.emerald)
                        .cornerRadius(AppTheme.CornerRadius.control)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open Spot the Value Bet Challenge")
            }

            Button {
                if viewModel.isLastSlide {
                    onStartRoulette()
                } else {
                    viewModel.next()
                }
            } label: {
                HStack(spacing: 6) {
                    Text(viewModel.isLastSlide ? "Roulette" : "Next")
                    if !viewModel.isLastSlide {
                        Image(systemName: "arrow.right")
                            .accessibilityHidden(true)
                    }
                }
                .font(.subheadline.bold())
                .foregroundColor(AppTheme.textPrimary)
                .padding(.horizontal, 16)
                .frame(minWidth: AppTheme.Layout.minimumTapTarget, minHeight: AppTheme.Layout.minimumTapTarget)
                .background(AppTheme.crimson)
                .cornerRadius(AppTheme.CornerRadius.control)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(viewModel.isLastSlide ? "Open Roulette game" : "Next slide")
            .keyboardShortcut(.rightArrow, modifiers: [])
        }
    }

    private func animateSlideEntrance() {
        if reduceMotion {
            textOpacity = 1.0
            return
        }
        textOpacity = 0
        withAnimation(.easeOut(duration: 0.45)) {
            textOpacity = 1.0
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
                try await Task.sleep(nanoseconds: 85_000_000)
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            typedSubtitle.append(character)
        }
    }
}
