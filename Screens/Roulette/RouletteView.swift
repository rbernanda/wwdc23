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
                topModeBar(isWide: isWide)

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

    @ViewBuilder
    private func topModeBar(isWide: Bool) -> some View {
        Group {
            if isWide {
                HStack(spacing: 12) {
                    modeSegmentedControl
                        .frame(maxWidth: 420)
                    Spacer(minLength: 12)
                    utilityButtonRow
                }
            } else {
                VStack(spacing: 10) {
                    HStack {
                        Text("Roulette")
                            .font(AppTheme.Typography.editorialTitle(.title2))
                            .foregroundColor(AppTheme.textPrimary)
                        Spacer()
                        utilityButtonRow
                    }
                    modeSegmentedControl
                }
            }
        }
        .frame(maxWidth: AppTheme.Layout.maxWorkbenchWidth)
        .padding(.horizontal, isWide ? 28 : 16)
        .padding(.top, isWide ? 18 : 12)
        .padding(.bottom, 6)
        .frame(maxWidth: .infinity)
    }

    private var modeSegmentedControl: some View {
        DeskSegmentedControl(
            options: RouletteScreenMode.allCases,
            selection: viewModel.screenMode,
            title: \.title,
            accessibilityLabelForOption: { "Switch to \($0.title)" },
            onSelect: { mode in
                isBetFieldFocused = false
                viewModel.screenMode = mode
            }
        )
    }

    private var utilityButtonRow: some View {
        HStack(spacing: 6) {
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
    }

    private func wideLayout(availableSize: CGSize) -> some View {
        let sidebarWidth = min(max(availableSize.width * 0.36, 330), 410)

        return HStack(spacing: 22) {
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
        .frame(maxWidth: AppTheme.Layout.maxWorkbenchWidth)
        .padding(.horizontal, 28)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var compactLayout: some View {
        ScrollView {
            VStack(spacing: 16) {
                statsCard
                wheelPanel
                    .frame(minHeight: 360)
                controlsCard
                historyCard
                    .frame(minHeight: 180)
            }
            .padding(16)
        }
    }

    private var statsCard: some View {
        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 18) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Table Bankroll")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppTheme.textSecondary)
                        Text(AppTheme.formatWholeCurrency(viewModel.balance))
                            .font(.system(size: 32, weight: .bold, design: .serif).monospacedDigit())
                            .foregroundColor(AppTheme.textPrimary)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Expected Value")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppTheme.textSecondary)
                        Text(AppTheme.formatCurrency(viewModel.expectedValue, signed: true))
                            .font(.title3.bold().monospacedDigit())
                            .foregroundColor(viewModel.expectedValue < 0 ? AppTheme.lossText : AppTheme.textPrimary)
                    }
                }

                if viewModel.totalBets > 0 {
                    HStack {
                        Text("On table: \(AppTheme.formatWholeCurrency(viewModel.totalBets))")
                            .foregroundColor(AppTheme.brass)
                        Spacer()
                        Text("Available: \(AppTheme.formatWholeCurrency(viewModel.remainingBettableBalance))")
                            .foregroundColor(AppTheme.textPrimary)
                    }
                    .font(.caption.weight(.semibold).monospacedDigit())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(AppTheme.canvas)
                    .cornerRadius(AppTheme.CornerRadius.control - 2)
                }

                Text(houseEdgeCaption)
                    .font(.caption.monospacedDigit())
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
    }

    private func headerIconButton(systemName: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.body.weight(.medium))
                .foregroundColor(AppTheme.textPrimary)
                .frame(
                    width: AppTheme.Layout.minimumTapTarget,
                    height: AppTheme.Layout.minimumTapTarget
                )
                .background(AppTheme.surface)
                .cornerRadius(AppTheme.CornerRadius.control)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                        .stroke(AppTheme.hairline, lineWidth: 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(DeskPressButtonStyle())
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
        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 16) {
            VStack(spacing: 14) {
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

                quickChipRack

                HStack(spacing: 10) {
                    HStack(spacing: 8) {
                        Text("$")
                            .font(.headline.monospacedDigit())
                            .foregroundColor(isBetFieldFocused ? AppTheme.brass : AppTheme.textSecondary)
                            .accessibilityHidden(true)

                        TextField("Bet amount", text: $viewModel.betAmountText)
                            .font(.body.monospacedDigit())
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
                    .background(AppTheme.canvas)
                    .cornerRadius(AppTheme.CornerRadius.control)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                            .stroke(
                                isBetFieldFocused ? AppTheme.brass : AppTheme.hairline,
                                lineWidth: isBetFieldFocused ? 1.5 : 1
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
                        .padding(.horizontal, 20)
                        .frame(minWidth: 102, minHeight: 48)
                        .background(AppTheme.crimson)
                        .cornerRadius(AppTheme.CornerRadius.control)
                    }
                    .buttonStyle(DeskPressButtonStyle())
                    .opacity(viewModel.canSpin ? 1.0 : 0.42)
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
        }
    }

    private var rebetButtonTitle: String {
        if let last = viewModel.lastWageredBets, last.total > 0 {
            return "Rebet \(AppTheme.formatWholeCurrency(last.total))"
        }
        return "Rebet"
    }

    private var quickChipRack: some View {
        HStack(spacing: 8) {
            ForEach(RouletteViewModel.quickChipValues, id: \.self) { chip in
                CasinoChipButton(
                    label: "+$\(chip)",
                    rimColor: chipRimColor(for: chip),
                    textColor: AppTheme.textPrimary,
                    isDisabled: !viewModel.canUseQuickChips,
                    accessibilityLabelText: "Add $\(chip) to bet amount",
                    action: {
                        isBetFieldFocused = false
                        viewModel.addQuickChip(chip)
                    }
                )
            }

            CasinoChipButton(
                label: "Max",
                rimColor: AppTheme.brass,
                textColor: AppTheme.brass,
                isDisabled: !viewModel.canUseQuickChips,
                accessibilityLabelText: "Set bet amount to available balance",
                action: {
                    isBetFieldFocused = false
                    viewModel.setMaxBetAmount()
                }
            )
        }
    }

    private func chipRimColor(for value: Int) -> Color {
        switch value {
        case 5:
            return AppTheme.crimson
        case 10:
            return AppTheme.border
        default:
            return AppTheme.emerald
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
                .font(.caption.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .foregroundColor(AppTheme.textPrimary)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                .background(AppTheme.elevatedSurface)
                .cornerRadius(AppTheme.CornerRadius.control)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                        .stroke(AppTheme.hairline, lineWidth: 1)
                )
        }
        .buttonStyle(DeskPressButtonStyle())
        .opacity(isDisabled ? 0.42 : 1.0)
        .disabled(isDisabled)
    }

    private var historyCard: some View {
        LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.hairline, padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Spin Ledger")
                        .font(AppTheme.Typography.editorialHeadline(.headline))
                        .foregroundColor(AppTheme.textPrimary)
                    Spacer()
                    if !viewModel.betHistory.isEmpty {
                        Text("\(viewModel.betHistory.count) \(viewModel.betHistory.count == 1 ? "spin" : "spins")")
                            .font(.caption.monospacedDigit())
                            .foregroundColor(AppTheme.textSecondary)
                    }
                }

                if viewModel.betHistory.isEmpty {
                    Text("No spins yet. Pick a chip, tap Red, Black, or Green, and spin the wheel.")
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 6) {
                            ForEach(viewModel.betHistory.reversed()) { record in
                                historyRow(record)
                            }
                        }
                    }
                }
            }
        }
    }

    private func historyRow(_ record: BetRecord) -> some View {
        let showVariantTag = Set(viewModel.betHistory.map(\.variant)).count > 1

        return HStack(spacing: 10) {
            Text(record.landedPocketLabel)
                .font(.caption2.bold().monospacedDigit())
                .foregroundColor(record.landedColor.wheelTextColor)
                .frame(width: 26, height: 22)
                .background(record.landedColor.wheelFillColor)
                .cornerRadius(5)
                .overlay(
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(AppTheme.border.opacity(record.landedColor == .black ? 0.8 : 0.0), lineWidth: 1)
                )
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 1) {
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
        .background(AppTheme.canvas)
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
        LedgerSurface(background: AppTheme.feltSurface, borderColor: AppTheme.brass.opacity(0.45), padding: 20) {
            VStack(spacing: 14) {
                variantPicker
                wheelStatusHeader

                if !viewModel.betHistory.isEmpty {
                    recentBeadRoad
                }

                if let fallacy = viewModel.gamblersFallacyNotice {
                    gamblersFallacyBanner(fallacy)
                }

                GeometryReader { wheelGeo in
                    let diameter = max(min(wheelGeo.size.width, wheelGeo.size.height) - 20, 210)
                    let bowlThickness = max(diameter * 0.085, 16)
                    let boltScale = max(min(diameter / 360.0, 1.2), 0.72)

                    ZStack(alignment: .top) {
                        RouletteBowlFrame(diameter: diameter) {
                            ZStack {
                                WheelView(pockets: viewModel.variant.pockets)
                                    .rotationEffect(.degrees(viewModel.wheelDegree))
                                    .animation(viewModel.isSpinning ? wheelAnimation : nil, value: viewModel.wheelDegree)

                                WheelBolt(scale: boltScale)
                            }
                        }

                        WheelPointer(pointerColor: AppTheme.brass, scale: boltScale)
                            .offset(y: max(bowlThickness - (15 * boltScale), 0))
                    }
                    .frame(width: diameter, height: diameter)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
    }

    private var recentBeadRoad: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(Array(viewModel.betHistory.suffix(16).reversed().enumerated()), id: \.element.id) { index, record in
                    Text(record.landedPocketLabel)
                        .font(.caption2.bold().monospacedDigit())
                        .foregroundColor(record.landedColor.wheelTextColor)
                        .frame(width: 28, height: 24)
                        .background(record.landedColor.wheelFillColor)
                        .cornerRadius(5)
                        .overlay(
                            RoundedRectangle(cornerRadius: 5)
                                .stroke(
                                    index == 0 ? AppTheme.brass : (record.landedColor == .black ? AppTheme.border.opacity(0.7) : Color.clear),
                                    lineWidth: index == 0 ? 1.5 : 1
                                )
                        )
                        .accessibilityLabel("\(record.landedColor.displayName) \(record.landedPocketLabel)")
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func gamblersFallacyBanner(_ notice: GamblersFallacyNotice) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(AppTheme.brass)
                    .accessibilityHidden(true)
                Text(notice.headline)
                    .font(.caption.bold())
                    .foregroundColor(AppTheme.brass)
            }

            Text(notice.explanation)
                .font(.caption)
                .foregroundColor(AppTheme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.surface.opacity(0.92))
        .cornerRadius(AppTheme.CornerRadius.control)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                .stroke(AppTheme.brass.opacity(0.7), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }

    private var variantPicker: some View {
        DeskSegmentedControl(
            options: RouletteVariant.allCases,
            selection: viewModel.variant,
            title: \.shortName,
            subtitle: { AppTheme.formatPercent(-$0.houseEdgePercent, decimals: 2) },
            accessibilityLabelForOption: {
                "\($0.displayName) wheel, \(AppTheme.formatPercent(-$0.houseEdgePercent, decimals: 2)) house edge"
            },
            isDisabled: viewModel.isSpinning,
            onSelect: { variant in
                isBetFieldFocused = false
                viewModel.selectVariant(variant)
            }
        )
    }

    private var wheelStatusHeader: some View {
        HStack {
            if viewModel.isSpinning {
                Text("Spinning \(viewModel.variant.displayName)...")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.brass)
            } else if let lastSpin = viewModel.lastSpin {
                HStack(spacing: 8) {
                    Text(lastSpin.landedPocketLabel)
                        .font(.caption.bold().monospacedDigit())
                        .foregroundColor(lastSpin.landedColor.wheelTextColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(lastSpin.landedColor.wheelFillColor)
                        .cornerRadius(5)
                        .overlay(
                            RoundedRectangle(cornerRadius: 5)
                                .stroke(lastSpin.landedColor == .black ? AppTheme.border : Color.clear, lineWidth: 1)
                        )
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
                    .font(.footnote.monospacedDigit())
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
