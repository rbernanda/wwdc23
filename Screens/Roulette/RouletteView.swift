import SwiftUI

struct RouletteView: View {
    @ObservedObject var viewModel: RouletteViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("hasSeenRouletteHowToPlay") private var hasSeenHowToPlay: Bool = false
    @FocusState private var isBetFieldFocused: Bool

    var body: some View {
        GeometryReader { geometry in
            let isWide = geometry.size.width >= AppTheme.Layout.wideBreakpoint

            VStack(spacing: 0) {
                modePicker
                    .frame(maxWidth: isWide ? 420 : .infinity)
                    .padding(.horizontal, isWide ? 24 : 16)
                    .padding(.top, isWide ? 16 : 12)
                    .padding(.bottom, 4)

                Group {
                    switch viewModel.screenMode {
                    case .playTable:
                        if isWide {
                            wideLayout(availableSize: geometry.size)
                        } else {
                            compactLayout
                        }
                    case .simulationLab:
                        RouletteSimulationLabView(viewModel: viewModel, isWide: isWide)
                    }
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
            BankruptModal(
                stats: viewModel.sessionStats,
                isBankrupt: true,
                onRestart: viewModel.restart
            )
        }
        .sheet(isPresented: $viewModel.isSessionDebriefPresented) {
            BankruptModal(
                stats: viewModel.sessionStats,
                isBankrupt: viewModel.isBankrupt,
                onRestart: viewModel.restart
            )
        }
        .sheet(isPresented: $viewModel.isResponsibleGamblingPresented) {
            ResponsibleGamblingModal()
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

    private var modePicker: some View {
        HStack(spacing: 8) {
            ForEach(RouletteScreenMode.allCases) { mode in
                let isSelected = viewModel.screenMode == mode
                Button {
                    isBetFieldFocused = false
                    viewModel.screenMode = mode
                } label: {
                    HStack(spacing: 6) {
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.caption.bold())
                                .accessibilityHidden(true)
                        }
                        Text(mode.title)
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
                .accessibilityLabel("Switch to \(mode.title)")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }

    private func wideLayout(availableSize: CGSize) -> some View {
        let sidebarWidth = min(max(availableSize.width * 0.36, 310), 400)

        return HStack(spacing: 20) {
            ScrollView {
                VStack(spacing: 14) {
                    statsCard
                    controlsCard
                    historyCard
                        .frame(minHeight: 160)
                }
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
                    .frame(minHeight: 340)
                controlsCard
                historyCard
                    .frame(minHeight: 180)
            }
            .padding(16)
        }
    }

    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 4) {
                Text("Table Stats")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.textSecondary)

                Spacer()

                headerIconButton(
                    systemName: "chart.bar",
                    label: "Open session summary",
                    action: { viewModel.isSessionDebriefPresented = true }
                )

                headerIconButton(
                    systemName: "info.circle",
                    label: "Responsible gambling information",
                    action: { viewModel.isResponsibleGamblingPresented = true }
                )

                headerIconButton(
                    systemName: "questionmark.circle",
                    label: "How to play roulette",
                    action: { viewModel.isHowToPlayPresented = true }
                )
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

            if viewModel.totalBets > 0 {
                HStack {
                    Text("On table: \(AppTheme.formatWholeCurrency(viewModel.totalBets))")
                    Spacer()
                    Text("Available: \(AppTheme.formatWholeCurrency(viewModel.remainingBettableBalance))")
                }
                .font(.caption.monospacedDigit())
                .foregroundColor(AppTheme.amber)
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

            Text(houseEdgeCaption)
                .font(.caption.monospacedDigit())
                .foregroundColor(AppTheme.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.CornerRadius.card)
    }

    private func headerIconButton(systemName: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.title3)
                .foregroundColor(AppTheme.textPrimary)
                .frame(
                    width: AppTheme.Layout.minimumTapTarget,
                    height: AppTheme.Layout.minimumTapTarget
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private var houseEdgeCaption: String {
        let edgeText = AppTheme.formatPercent(-viewModel.variant.houseEdgePercent, decimals: 2)
        if viewModel.totalBets > 0 {
            return "\(viewModel.variant.displayName) house edge: \(edgeText) on \(AppTheme.formatWholeCurrency(viewModel.totalBets)) wagered"
        }
        return "\(viewModel.variant.displayName) house edge: \(edgeText) per spin"
    }

    private var controlsCard: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                ForEach(RouletteColor.allCases) { color in
                    BetButton(
                        color: color,
                        variant: viewModel.variant,
                        betAmount: viewModel.bets.amount(for: color),
                        isDisabled: !viewModel.canPlaceBet,
                        action: {
                            isBetFieldFocused = false
                            viewModel.placeBet(on: color)
                        }
                    )
                }
            }

            quickChipRow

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

            if viewModel.lastWageredBets != nil || viewModel.totalBets > 0 {
                HStack(spacing: 10) {
                    secondaryControlButton(
                        title: rebetButtonTitle,
                        systemImage: "arrow.uturn.backward",
                        isDisabled: !viewModel.canRebet,
                        action: {
                            isBetFieldFocused = false
                            viewModel.rebet()
                        }
                    )

                    secondaryControlButton(
                        title: "2x Wager",
                        systemImage: "multiply.circle",
                        isDisabled: !viewModel.canDoubleBets,
                        action: {
                            isBetFieldFocused = false
                            viewModel.doubleBets()
                        }
                    )
                }
            }

            HStack(spacing: 10) {
                secondaryControlButton(
                    title: "Clear",
                    systemImage: "xmark.circle",
                    isDisabled: !viewModel.canClearBets,
                    action: {
                        isBetFieldFocused = false
                        viewModel.clearBets()
                    }
                )

                secondaryControlButton(
                    title: "Restart",
                    systemImage: "arrow.counterclockwise",
                    isDisabled: false,
                    action: {
                        isBetFieldFocused = false
                        viewModel.restart()
                    }
                )
            }
        }
        .padding(16)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.CornerRadius.card)
    }

    private var rebetButtonTitle: String {
        if let last = viewModel.lastWageredBets, last.total > 0 {
            return "Rebet \(AppTheme.formatWholeCurrency(last.total))"
        }
        return "Rebet"
    }

    private var quickChipRow: some View {
        HStack(spacing: 8) {
            ForEach(RouletteViewModel.quickChipValues, id: \.self) { chip in
                Button {
                    isBetFieldFocused = false
                    viewModel.addQuickChip(chip)
                } label: {
                    Text("+$\(chip)")
                        .font(.caption.bold().monospacedDigit())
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
                .opacity(viewModel.canUseQuickChips ? 1.0 : 0.45)
                .disabled(!viewModel.canUseQuickChips)
                .accessibilityLabel("Add $\(chip) to bet amount")
            }

            Button {
                isBetFieldFocused = false
                viewModel.setMaxBetAmount()
            } label: {
                Text("Max")
                    .font(.caption.bold())
                    .foregroundColor(AppTheme.amber)
                    .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                    .background(AppTheme.elevatedSurface)
                    .cornerRadius(AppTheme.CornerRadius.control)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                            .stroke(AppTheme.amber.opacity(0.8), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .opacity(viewModel.canUseQuickChips ? 1.0 : 0.45)
            .disabled(!viewModel.canUseQuickChips)
            .accessibilityLabel("Set bet amount to available balance")
        }
    }

    private func secondaryControlButton(
        title: String,
        systemImage: String,
        isDisabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.medium))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .foregroundColor(AppTheme.textPrimary)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                .background(AppTheme.elevatedSurface)
                .cornerRadius(AppTheme.CornerRadius.control)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                        .stroke(AppTheme.border, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .opacity(isDisabled ? 0.45 : 1.0)
        .disabled(isDisabled)
    }

    private var historyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Bet History")
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                if !viewModel.betHistory.isEmpty {
                    Text("\(viewModel.betHistory.count) \(viewModel.betHistory.count == 1 ? "spin" : "spins")")
                        .font(.caption.monospacedDigit())
                        .foregroundColor(AppTheme.textSecondary)
                }
            }

            if viewModel.betHistory.isEmpty {
                Text("No spins yet. Pick chips, tap a color, and spin the wheel.")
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
        let showVariantTag = Set(viewModel.betHistory.map(\.variant)).count > 1

        return HStack(spacing: 10) {
            Circle()
                .fill(record.landedColor.wheelFillColor)
                .frame(width: 12, height: 12)
                .overlay(
                    Circle().stroke(AppTheme.border, lineWidth: 1)
                )
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("\(record.landedColor.displayName) \(record.landedPocketLabel)")
                    .font(.subheadline.weight(.medium).monospacedDigit())
                    .foregroundColor(AppTheme.textPrimary)

                if showVariantTag {
                    Text(record.variant.shortName)
                        .font(.caption2)
                        .foregroundColor(AppTheme.textSecondary)
                }
            }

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
        VStack(spacing: 14) {
            variantPicker
            wheelStatusHeader

            if let fallacy = viewModel.gamblersFallacyNotice {
                gamblersFallacyBanner(fallacy)
            }

            GeometryReader { wheelGeo in
                let diameter = max(min(wheelGeo.size.width, wheelGeo.size.height) - 24, 180)

                ZStack(alignment: .top) {
                    ZStack {
                        WheelView(pockets: viewModel.variant.pockets)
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

    private func gamblersFallacyBanner(_ notice: GamblersFallacyNotice) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(AppTheme.amber)
                    .accessibilityHidden(true)
                Text(notice.headline)
                    .font(.caption.bold())
                    .foregroundColor(AppTheme.amber)
            }

            Text(notice.explanation)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.elevatedSurface)
        .cornerRadius(AppTheme.CornerRadius.control)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                .stroke(AppTheme.amber.opacity(0.65), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }

    private var variantPicker: some View {
        HStack(spacing: 8) {
            ForEach(RouletteVariant.allCases) { variant in
                let isSelected = viewModel.variant == variant
                Button {
                    isBetFieldFocused = false
                    viewModel.selectVariant(variant)
                } label: {
                    VStack(spacing: 2) {
                        HStack(spacing: 4) {
                            if isSelected {
                                Image(systemName: "checkmark")
                                    .font(.caption2.bold())
                                    .accessibilityHidden(true)
                            }
                            Text(variant.shortName)
                                .font(.caption.bold())
                                .lineLimit(1)
                        }
                        Text(AppTheme.formatPercent(-variant.houseEdgePercent, decimals: 2))
                            .font(.caption2.monospacedDigit())
                    }
                    .foregroundColor(isSelected ? AppTheme.canvas : AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                    .background(isSelected ? AppTheme.amber : AppTheme.elevatedSurface)
                    .cornerRadius(AppTheme.CornerRadius.control)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                            .stroke(isSelected ? AppTheme.amber : AppTheme.border, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .opacity(viewModel.isSpinning ? 0.5 : 1.0)
                .disabled(viewModel.isSpinning)
                .accessibilityLabel("\(variant.displayName) wheel, \(AppTheme.formatPercent(-variant.houseEdgePercent, decimals: 2)) house edge")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }

    private var wheelStatusHeader: some View {
        HStack {
            if viewModel.isSpinning {
                Text("Spinning \(viewModel.variant.displayName)...")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(AppTheme.amber)
            } else if let lastSpin = viewModel.lastSpin {
                HStack(spacing: 8) {
                    Circle()
                        .fill(lastSpin.landedColor.wheelFillColor)
                        .frame(width: 12, height: 12)
                        .overlay(Circle().stroke(AppTheme.border, lineWidth: 1))
                        .accessibilityHidden(true)

                    Text("Landed on \(lastSpin.landedColor.displayName) \(lastSpin.landedPocketLabel)")
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .foregroundColor(AppTheme.textPrimary)

                    Text(AppTheme.formatWholeCurrency(lastSpin.netProfit, signed: true))
                        .font(.subheadline.weight(.bold).monospacedDigit())
                        .foregroundColor(historyAmountColor(for: lastSpin))
                }
                .accessibilityElement(children: .combine)
            } else {
                Text(viewModel.variant.summaryLine)
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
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
