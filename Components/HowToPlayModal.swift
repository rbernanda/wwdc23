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
            text: "Check your current balance and live Expected Value in the Table Stats panel.",
            previewKind: .stats,
            previewDescription: "Example Table Stats readout showing $100 balance and -$1.05 expected value on a $20 wager"
        ),
        InstructionStep(
            id: 2,
            text: "Use quick chips (+$5, +$10, +$25, Max) or type an amount in the Bet amount field.",
            previewKind: .betAmount,
            previewDescription: "Example Bet amount input with $20 entered beside the Spin button"
        ),
        InstructionStep(
            id: 3,
            text: "Tap Red, Black, or Green to place chips on one or more colors, switch wheel variants above the wheel if you want to compare house edges, then tap Spin.",
            previewKind: .colorButtons,
            previewDescription: "Example color bet tiles for Red 2x, Black 2x, and Green 18x"
        ),
        InstructionStep(
            id: 4,
            text: "After spinning, use Rebet or 2x to repeat a wager quickly, Clear to remove table bets, or Restart to reset your balance back to $100.",
            previewKind: .clearRestart,
            previewDescription: "Example Clear and Restart controls"
        ),
        InstructionStep(
            id: 5,
            text: "Track every landed pocket and net profit or loss in Bet History.",
            previewKind: .betHistory,
            previewDescription: "Example Bet History rows showing Red #7 win +$20 and Black #4 loss -$20"
        )
    ]

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("How to Play")
                    .font(.title2.bold())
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
                        .background(AppTheme.elevatedSurface)
                        .cornerRadius(AppTheme.CornerRadius.control)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close How to Play")
                .keyboardShortcut(.cancelAction)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    ForEach(steps) { step in
                        VStack(alignment: .leading, spacing: 10) {
                            Text("\(step.id). \(step.text)")
                                .font(.body)
                                .foregroundColor(AppTheme.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)

                            stepPreview(for: step.previewKind)
                                .frame(maxWidth: 320, alignment: .leading)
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
                Text("Start Playing")
                    .font(.headline)
                    .foregroundColor(AppTheme.canvas)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(AppTheme.emerald)
                    .cornerRadius(AppTheme.CornerRadius.control)
            }
            .buttonStyle(.plain)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.canvas.ignoresSafeArea())
    }

    @ViewBuilder
    private func stepPreview(for kind: PreviewKind) -> some View {
        switch kind {
        case .stats:
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Balance")
                        .foregroundColor(AppTheme.textSecondary)
                    Spacer()
                    Text("$100")
                        .bold()
                        .foregroundColor(AppTheme.textPrimary)
                }
                HStack {
                    Text("Expected Value")
                        .foregroundColor(AppTheme.textSecondary)
                    Spacer()
                    Text("-$1.05")
                        .bold()
                        .foregroundColor(AppTheme.lossText)
                }
            }
            .font(.subheadline.monospacedDigit())
            .padding(12)
            .background(AppTheme.surface)
            .cornerRadius(AppTheme.CornerRadius.control)

        case .betAmount:
            HStack(spacing: 8) {
                HStack(spacing: 6) {
                    Text("$")
                        .font(.subheadline.bold())
                        .foregroundColor(AppTheme.amber)
                    Text("20")
                        .font(.subheadline.monospacedDigit())
                        .foregroundColor(AppTheme.textPrimary)
                    Spacer()
                }
                .padding(.horizontal, 10)
                .frame(height: 38)
                .background(AppTheme.elevatedSurface)
                .cornerRadius(AppTheme.CornerRadius.control)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                        .stroke(AppTheme.amber, lineWidth: 1.5)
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

        case .colorButtons:
            HStack(spacing: 8) {
                miniColorTile(color: .red, amount: "$20")
                miniColorTile(color: .black, amount: "$0")
                miniColorTile(color: .green, amount: "$0")
            }
            .padding(12)
            .background(AppTheme.surface)
            .cornerRadius(AppTheme.CornerRadius.control)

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
                            .stroke(AppTheme.border, lineWidth: 1)
                    )

                Label("Restart", systemImage: "arrow.counterclockwise")
                    .font(.caption.weight(.medium))
                    .foregroundColor(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: 36)
                    .background(AppTheme.elevatedSurface)
                    .cornerRadius(AppTheme.CornerRadius.control)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                            .stroke(AppTheme.border, lineWidth: 1)
                    )
            }
            .padding(12)
            .background(AppTheme.surface)
            .cornerRadius(AppTheme.CornerRadius.control)

        case .betHistory:
            VStack(spacing: 6) {
                miniHistoryRow(dotColor: AppTheme.crimson, title: "Red #7", result: "Win +$20", resultColor: AppTheme.emerald)
                miniHistoryRow(dotColor: AppTheme.wheelBlack, title: "Black #4", result: "Loss -$20", resultColor: AppTheme.lossText)
            }
            .padding(12)
            .background(AppTheme.surface)
            .cornerRadius(AppTheme.CornerRadius.control)
        }
    }

    private func miniColorTile(color: RouletteColor, amount: String) -> some View {
        VStack(spacing: 4) {
            Text(amount)
                .font(.caption.bold().monospacedDigit())
                .foregroundColor(amount == "$0" ? AppTheme.textSecondary : AppTheme.textPrimary)

            VStack(spacing: 1) {
                Text(color.payoutLabel)
                    .font(.subheadline.bold().monospacedDigit())
                Text(color.displayName)
                    .font(.caption2.weight(.semibold))
            }
            .foregroundColor(color.buttonForegroundColor)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(color.buttonFillColor)
            .cornerRadius(AppTheme.CornerRadius.control)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                    .stroke(color == .black ? AppTheme.border : Color.clear, lineWidth: 1)
            )
        }
    }

    private func miniHistoryRow(dotColor: Color, title: String, result: String, resultColor: Color) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(dotColor)
                .frame(width: 10, height: 10)
                .overlay(Circle().stroke(AppTheme.border, lineWidth: 1))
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
        .background(AppTheme.elevatedSurface)
        .cornerRadius(AppTheme.CornerRadius.control)
    }
}
