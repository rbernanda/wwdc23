import SwiftUI

struct HowToPlayModal: View {
    @Environment(\.dismiss) private var dismiss

    private enum PreviewKind {
        case stats
        case betAmount
        case colorButtons
        case clearRestart
        case betHistory
    }

    private struct InstructionStep: Identifiable {
        let id: Int
        let text: String
        let previewKind: PreviewKind
        let previewDescription: String
    }

    private let steps: [InstructionStep] = [
        InstructionStep(
            id: 1,
            text: "Check your current Table Bankroll and live Expected Value before spinning.",
            previewKind: .stats,
            previewDescription: "Example Table Bankroll readout showing $100 balance and -$1.05 expected value on a $20 wager"
        ),
        InstructionStep(
            id: 2,
            text: "Tap the circular casino chips (+$5, +$10, +$25, Max) or type an amount in the Bet amount field.",
            previewKind: .betAmount,
            previewDescription: "Example Bet amount input with $20 entered beside the Spin button"
        ),
        InstructionStep(
            id: 3,
            text: "Tap Red, Black, or Green to stack chips on the table felt, switch wheel variants above the wheel to compare house edges, then tap Spin.",
            previewKind: .colorButtons,
            previewDescription: "Example color bet pads for Red 2x, Black 2x, and Green 18x"
        ),
        InstructionStep(
            id: 4,
            text: "After spinning, use Rebet or 2x Wager to repeat a bet quickly, Clear to pull chips off the felt, or Restart to reset your bankroll to $100.",
            previewKind: .clearRestart,
            previewDescription: "Example Clear and Restart controls"
        ),
        InstructionStep(
            id: 5,
            text: "Follow recent landed pockets on the bead road marquee and inspect every spin in the Spin Ledger.",
            previewKind: .betHistory,
            previewDescription: "Example Spin Ledger rows showing Red 7 win +$20 and Black 4 loss -$20"
        )
    ]

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("How to Play")
                    .font(AppTheme.Typography.editorialTitle(.title2))
                    .foregroundColor(AppTheme.textPrimary)

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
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
                }
                .buttonStyle(DeskPressButtonStyle())
                .accessibilityLabel("Close How to Play")
                .keyboardShortcut(.cancelAction)
            }

            BrassLedgerRule(highlightWidth: 48)

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    ForEach(steps) { step in
                        VStack(alignment: .leading, spacing: 10) {
                            Text("\(step.id). \(step.text)")
                                .font(.body)
                                .foregroundColor(AppTheme.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)

                            stepPreview(for: step.previewKind)
                                .frame(maxWidth: 340, alignment: .leading)
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel(step.previewDescription)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(.vertical, 4)
            }

            Button {
                dismiss()
            } label: {
                Text("Enter the Table")
                    .font(.headline)
                    .foregroundColor(AppTheme.canvas)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(AppTheme.emerald)
                    .cornerRadius(AppTheme.CornerRadius.control)
            }
            .buttonStyle(DeskPressButtonStyle())
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.canvas.ignoresSafeArea())
    }

    @ViewBuilder
    private func stepPreview(for kind: PreviewKind) -> some View {
        switch kind {
        case .stats:
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Table Bankroll")
                        .font(.caption2)
                        .foregroundColor(AppTheme.textSecondary)
                    Text("$100")
                        .font(AppTheme.Typography.display(22, weight: .bold).monospacedDigit())
                        .foregroundColor(AppTheme.textPrimary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Expected Value")
                        .font(.caption2)
                        .foregroundColor(AppTheme.textSecondary)
                    Text("-$1.05")
                        .font(.headline.monospacedDigit())
                        .foregroundColor(AppTheme.lossText)
                }
            }
            .padding(12)
            .background(AppTheme.surface)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control).stroke(AppTheme.hairline, lineWidth: 1))

        case .betAmount:
            HStack(spacing: 8) {
                HStack(spacing: 6) {
                    Text("$")
                        .font(.subheadline.bold())
                        .foregroundColor(AppTheme.brass)
                    Text("20")
                        .font(.subheadline.monospacedDigit())
                        .foregroundColor(AppTheme.textPrimary)
                    Spacer()
                }
                .padding(.horizontal, 10)
                .frame(height: 38)
                .background(AppTheme.canvas)
                .cornerRadius(AppTheme.CornerRadius.control)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                        .stroke(AppTheme.brass, lineWidth: 1.5)
                )

                Text("Spin")
                    .font(.subheadline.bold())
                    .foregroundColor(AppTheme.textPrimary)
                    .padding(.horizontal, 16)
                    .frame(height: 38)
                    .background(AppTheme.crimson)
                    .cornerRadius(AppTheme.CornerRadius.control)
            }
            .padding(12)
            .background(AppTheme.surface)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control).stroke(AppTheme.hairline, lineWidth: 1))

        case .colorButtons:
            HStack(spacing: 8) {
                miniColorTile(color: .red, amount: "$20")
                miniColorTile(color: .black, amount: "$0")
                miniColorTile(color: .green, amount: "$0")
            }
            .padding(12)
            .background(AppTheme.surface)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control).stroke(AppTheme.hairline, lineWidth: 1))

        case .clearRestart:
            HStack(spacing: 8) {
                Label("Clear", systemImage: "xmark.circle")
                    .font(.caption.weight(.medium))
                    .foregroundColor(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: 36)
                    .background(AppTheme.elevatedSurface)
                    .cornerRadius(AppTheme.CornerRadius.control)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                            .stroke(AppTheme.hairline, lineWidth: 1)
                    )

                Label("Restart", systemImage: "arrow.counterclockwise")
                    .font(.caption.weight(.medium))
                    .foregroundColor(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: 36)
                    .background(AppTheme.elevatedSurface)
                    .cornerRadius(AppTheme.CornerRadius.control)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                            .stroke(AppTheme.hairline, lineWidth: 1)
                    )
            }
            .padding(12)
            .background(AppTheme.surface)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control).stroke(AppTheme.hairline, lineWidth: 1))

        case .betHistory:
            VStack(spacing: 6) {
                miniHistoryRow(dotColor: AppTheme.crimson, pocket: "7", title: "Red 7", result: "Win +$20", resultColor: AppTheme.emerald)
                miniHistoryRow(dotColor: AppTheme.wheelBlack, pocket: "4", title: "Black 4", result: "Loss -$20", resultColor: AppTheme.lossText)
            }
            .padding(12)
            .background(AppTheme.surface)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control).stroke(AppTheme.hairline, lineWidth: 1))
        }
    }

    private func miniColorTile(color: RouletteColor, amount: String) -> some View {
        let hasWager = amount != "$0"
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(color.payoutLabel)
                    .font(.caption.bold().monospacedDigit())
                Spacer()
                Text(amount)
                    .font(.caption2.bold().monospacedDigit())
                    .foregroundColor(hasWager ? AppTheme.canvas : color.buttonForegroundColor)
                    .padding(.horizontal, hasWager ? 5 : 0)
                    .padding(.vertical, hasWager ? 1 : 0)
                    .background(hasWager ? AppTheme.brass : Color.clear)
                    .cornerRadius(6)
            }
            Text(color.displayName)
                .font(.caption2.weight(.semibold))
        }
        .foregroundColor(color.buttonForegroundColor)
        .padding(8)
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(color.buttonFillColor)
        .cornerRadius(AppTheme.CornerRadius.control)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                .stroke(hasWager ? AppTheme.brass : (color == .black ? AppTheme.border : Color.clear), lineWidth: 1)
        )
    }

    private func miniHistoryRow(dotColor: Color, pocket: String, title: String, result: String, resultColor: Color) -> some View {
        HStack(spacing: 8) {
            Text(pocket)
                .font(.caption2.bold().monospacedDigit())
                .foregroundColor(AppTheme.textPrimary)
                .frame(width: 22, height: 18)
                .background(dotColor)
                .cornerRadius(4)
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundColor(AppTheme.textPrimary)
            Spacer()
            Text(result)
                .font(.caption.weight(.semibold).monospacedDigit())
                .foregroundColor(resultColor)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .background(AppTheme.canvas)
        .cornerRadius(AppTheme.CornerRadius.control)
    }
}
