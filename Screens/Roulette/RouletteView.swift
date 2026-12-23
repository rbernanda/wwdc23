import SwiftUI

struct RouletteView: View {
    @ObservedObject var viewModel: RouletteViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("hasSeenRouletteHowToPlay") private var hasSeenHowToPlay: Bool = false
    @FocusState private var isBetFieldFocused: Bool

    var body: some View {
        GeometryReader { geometry in
            let isWide = geometry.size.width >= AppTheme.Layout.wideBreakpoint

            Group {
                if isWide {
                    wideLayout(availableSize: geometry.size)
                } else {
                    compactLayout
                }
            }
        }
        .onAppear {
            if !hasSeenHowToPlay {
                viewModel.isHowToPlayPresented = true
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    isBetFieldFocused = false
                }
            }
        }
        .sheet(isPresented: $viewModel.isBankruptModalPresented) {
            BankruptModal(onRestart: viewModel.restart)
        }
        .sheet(
            isPresented: $viewModel.isHowToPlayPresented,
            onDismiss: {
                hasSeenHowToPlay = true
            }
        ) {
            HowToPlayModal()
        }
    }

    private func wideLayout(availableSize: CGSize) -> some View {
        let sidebarWidth = min(max(availableSize.width * 0.34, 300), 390)

        return HStack(spacing: 20) {
            VStack(spacing: 16) {
                statsCard
                controlsCard
                historyCard
                    .frame(maxHeight: .infinity)
            }
            .frame(width: sidebarWidth)

            wheelPanel
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(24)
    }

    private var compactLayout: some View {
        ScrollView {
            VStack(spacing: 16) {
                statsCard
                wheelPanel
                    .frame(minHeight: 320)
                controlsCard
                historyCard
                    .frame(minHeight: 180)
            }
            .padding(16)
        }
    }

    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Table Stats")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.textSecondary)

                Spacer()

                Button {
                    viewModel.isHowToPlayPresented = true
                } label: {
                    Image(systemName: "questionmark.circle")
                        .font(.title3)
                        .foregroundColor(AppTheme.textPrimary)
                        .frame(
                            width: AppTheme.Layout.minimumTapTarget,
                            height: AppTheme.Layout.minimumTapTarget
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("How to play roulette")
            }

            HStack {
                Text("Balance")
                    .font(.title3)
                    .foregroundColor(AppTheme.textSecondary)
                Spacer()
                Text(AppTheme.formatWholeCurrency(viewModel.balance))
                    .font(.title3.bold().monospacedDigit())
                    .foregroundColor(AppTheme.textPrimary)
            }

            HStack {
                Text("Expected Value")
                    .font(.title3)
                    .foregroundColor(AppTheme.textSecondary)
                Spacer()
                Text(AppTheme.formatCurrency(viewModel.expectedValue, signed: true))
                    .font(.title3.bold().monospacedDigit())
                    .foregroundColor(viewModel.expectedValue < 0 ? AppTheme.lossText : AppTheme.textPrimary)
            }

            if viewModel.totalBets > 0 {
                Text("House edge: -5.26% on \(AppTheme.formatWholeCurrency(viewModel.totalBets)) wagered")
                    .font(.caption.monospacedDigit())
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.CornerRadius.card)
    }

    private var controlsCard: some View {
        VStack(spacing: 14) {
            HStack(spacing: 10) {
                ForEach(RouletteColor.allCases) { color in
                    BetButton(
                        color: color,
                        betAmount: viewModel.bets.amount(for: color),
                        isDisabled: !viewModel.canPlaceBet,
                        action: {
                            isBetFieldFocused = false
                            viewModel.placeBet(on: color)
                        }
                    )
                }
            }

            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Text("$")
                        .font(.headline)
                        .foregroundColor(AppTheme.amber)
                        .accessibilityHidden(true)

                    TextField("Bet amount", text: $viewModel.betAmountText)
                        .keyboardType(.numberPad)
                        .foregroundColor(AppTheme.textPrimary)
                        .focused($isBetFieldFocused)
                        .disabled(viewModel.isBankrupt || viewModel.isSpinning)
                        .onChange(of: viewModel.betAmountText) { newValue in
                            viewModel.sanitizeBetAmountInput(newValue)
                        }
                        .accessibilityLabel("Bet amount in dollars")
                }
                .padding(.horizontal, 12)
                .frame(minHeight: 48)
                .background(AppTheme.elevatedSurface)
                .cornerRadius(AppTheme.CornerRadius.control)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                        .stroke(
                            isBetFieldFocused ? AppTheme.amber : AppTheme.border,
                            lineWidth: isBetFieldFocused ? 2 : 1
                        )
                )

                Button {
                    isBetFieldFocused = false
                    viewModel.spinWheel(reduceMotion: reduceMotion)
                } label: {
                    HStack(spacing: 6) {
                        if viewModel.isSpinning {
                            ProgressView()
                                .progressViewStyle(.circular)
                                .tint(AppTheme.textPrimary)
                        } else {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .accessibilityHidden(true)
                        }
                        Text(viewModel.isSpinning ? "Spinning" : "Spin")
                            .font(.headline)
                    }
                    .foregroundColor(AppTheme.textPrimary)
                    .padding(.horizontal, 18)
                    .frame(minWidth: 96, minHeight: 48)
                    .background(AppTheme.crimson)
                    .cornerRadius(AppTheme.CornerRadius.control)
                }
                .buttonStyle(.plain)
                .opacity(viewModel.canSpin ? 1.0 : 0.45)
                .disabled(!viewModel.canSpin)
                .accessibilityLabel("Spin the roulette wheel")
            }

            if let statusMessage = viewModel.spinStatusMessage {
                Text(statusMessage)
                    .font(.caption)
                    .foregroundColor(
                        viewModel.totalBets > viewModel.balance || viewModel.isBankrupt
                            ? AppTheme.lossText
                            : AppTheme.textSecondary
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 10) {
                Button {
                    isBetFieldFocused = false
                    viewModel.clearBets()
                } label: {
                    Label("Clear", systemImage: "xmark.circle")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(AppTheme.textPrimary)
                        .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                        .background(AppTheme.elevatedSurface)
                        .cornerRadius(AppTheme.CornerRadius.control)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                                .stroke(AppTheme.border, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .opacity(viewModel.canClearBets ? 1.0 : 0.45)
                .disabled(!viewModel.canClearBets)

                Button {
                    isBetFieldFocused = false
                    viewModel.restart()
                } label: {
                    Label("Restart", systemImage: "arrow.counterclockwise")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(AppTheme.textPrimary)
                        .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                        .background(AppTheme.elevatedSurface)
                        .cornerRadius(AppTheme.CornerRadius.control)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                                .stroke(AppTheme.border, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.CornerRadius.card)
    }

    private var historyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Bet History")
                .font(.headline)
                .foregroundColor(AppTheme.textPrimary)

            if viewModel.betHistory.isEmpty {
                Text("No spins yet. Enter a wager, tap a color, and spin the wheel.")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(viewModel.betHistory.reversed()) { record in
                            historyRow(record)
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.CornerRadius.card)
    }

    private func historyRow(_ record: BetRecord) -> some View {
        HStack(spacing: 10) {
            Circle()
                .fill(record.landedColor.wheelFillColor)
                .frame(width: 12, height: 12)
                .overlay(
                    Circle().stroke(AppTheme.border, lineWidth: 1)
                )
                .accessibilityHidden(true)

            Text("\(record.landedColor.displayName) #\(record.landedPocket)")
                .font(.subheadline.weight(.medium))
                .foregroundColor(AppTheme.textPrimary)

            Spacer()

            Text("\(record.outcome.label) \(AppTheme.formatWholeCurrency(record.netProfit, signed: true))")
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .foregroundColor(historyAmountColor(for: record))
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .background(AppTheme.elevatedSurface)
        .cornerRadius(AppTheme.CornerRadius.control)
        .accessibilityElement(children: .combine)
    }

    private func historyAmountColor(for record: BetRecord) -> Color {
        switch record.outcome {
        case .win:
            return AppTheme.emerald
        case .push:
            return AppTheme.textSecondary
        case .loss:
            return AppTheme.lossText
        }
    }

    private var wheelPanel: some View {
        VStack(spacing: 16) {
            wheelStatusHeader

            GeometryReader { wheelGeo in
                let diameter = max(min(wheelGeo.size.width, wheelGeo.size.height) - 24, 160)

                ZStack(alignment: .top) {
                    ZStack {
                        WheelView(colors: RouletteWheel.pocketColors)
                            .rotationEffect(.degrees(viewModel.wheelDegree))
                            .animation(viewModel.isSpinning ? wheelAnimation : nil, value: viewModel.wheelDegree)

                        WheelBolt()
                    }
                    .frame(width: diameter, height: diameter)
                    .padding(.top, 14)

                    WheelPointer(pointerColor: AppTheme.amber)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding(20)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.CornerRadius.card)
    }

    private var wheelStatusHeader: some View {
        HStack {
            if viewModel.isSpinning {
                Text("Spinning the wheel...")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(AppTheme.amber)
            } else if let lastSpin = viewModel.lastSpin {
                HStack(spacing: 8) {
                    Circle()
                        .fill(lastSpin.landedColor.wheelFillColor)
                        .frame(width: 12, height: 12)
                        .overlay(Circle().stroke(AppTheme.border, lineWidth: 1))
                        .accessibilityHidden(true)

                    Text("Landed on \(lastSpin.landedColor.displayName) #\(lastSpin.landedPocket)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(AppTheme.textPrimary)

                    Text(AppTheme.formatWholeCurrency(lastSpin.netProfit, signed: true))
                        .font(.subheadline.weight(.bold).monospacedDigit())
                        .foregroundColor(historyAmountColor(for: lastSpin))
                }
                .accessibilityElement(children: .combine)
            } else {
                Text("19 pockets: 9 Red (2x), 9 Black (2x), 1 Green (18x)")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
            }

            Spacer()
        }
    }

    private var wheelAnimation: Animation {
        let duration = viewModel.spinDuration(reduceMotion: reduceMotion)
        if reduceMotion {
            return .easeOut(duration: duration)
        }
        return .timingCurve(0.15, 0.85, 0.25, 1.0, duration: duration)
    }
}
