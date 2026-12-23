import SwiftUI

struct HowToPlayModal: View {
    @Environment(\.dismiss) private var dismiss

    private struct InstructionStep: Identifiable {
        let id: Int
        let text: String
        let imageName: String
        let imageDescription: String
    }

    private let steps: [InstructionStep] = [
        InstructionStep(
            id: 1,
            text: "Check your current balance and live expected value (Value Bet) in the top panel.",
            imageName: "betting-area-view",
            imageDescription: "Balance and Value Bet readout panel"
        ),
        InstructionStep(
            id: 2,
            text: "Enter the amount you want to wager in the Bet Amount field.",
            imageName: "bet-amount-view",
            imageDescription: "Bet Amount input field"
        ),
        InstructionStep(
            id: 3,
            text: "Tap Red (2x), Black (2x), or Green (18x) to place chips on one or more colors, then tap Spin. Your combined bets cannot exceed your available balance.",
            imageName: "bet-buttons-view",
            imageDescription: "Red, Black, and Green bet buttons"
        ),
        InstructionStep(
            id: 4,
            text: "Use Clear to reset your current wagers, or Restart to reset your balance back to $100.",
            imageName: "clear-restart-view",
            imageDescription: "Clear and Restart buttons"
        ),
        InstructionStep(
            id: 5,
            text: "Track each spin outcome and net profit or loss in Bet History.",
            imageName: "bet-history",
            imageDescription: "Bet History list"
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
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(steps) { step in
                        VStack(alignment: .leading, spacing: 10) {
                            Text("\(step.id). \(step.text)")
                                .font(.body)
                                .foregroundColor(AppTheme.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)

                            Image(step.imageName)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: 240, alignment: .leading)
                                .cornerRadius(AppTheme.CornerRadius.control)
                                .accessibilityLabel(step.imageDescription)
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
}
