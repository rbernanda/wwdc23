import SwiftUI

struct BetButton: View {
    let color: RouletteColor
    let betAmount: Int
    let isDisabled: Bool
    let action: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Text(AppTheme.formatWholeCurrency(betAmount))
                .font(.headline.monospacedDigit())
                .foregroundColor(betAmount > 0 ? AppTheme.textPrimary : AppTheme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Button(action: action) {
                VStack(spacing: 2) {
                    Text(color.payoutLabel)
                        .font(.title3.bold().monospacedDigit())
                    Text(color.displayName)
                        .font(.caption.weight(.semibold))
                }
                .foregroundColor(color.buttonForegroundColor)
                .frame(maxWidth: .infinity, minHeight: 68)
                .background(color.buttonFillColor)
                .cornerRadius(AppTheme.CornerRadius.control)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                        .stroke(
                            color == .black ? AppTheme.border : Color.clear,
                            lineWidth: 1.5
                        )
                )
            }
            .buttonStyle(.plain)
            .opacity(isDisabled ? 0.45 : 1.0)
            .disabled(isDisabled)
            .accessibilityLabel("Bet on \(color.displayName), \(color.payoutLabel) payout")
            .accessibilityValue("Current bet \(AppTheme.formatWholeCurrency(betAmount))")
            .accessibilityHint("Adds the entered bet amount to \(color.displayName).")
        }
    }
}
