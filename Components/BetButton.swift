import SwiftUI

struct BetButton: View {
    let color: RouletteColor
    let variant: RouletteVariant
    let betAmount: Int
    let isDisabled: Bool
    let action: () -> Void

    init(
        color: RouletteColor,
        variant: RouletteVariant = .mini19,
        betAmount: Int,
        isDisabled: Bool,
        action: @escaping () -> Void
    ) {
        self.color = color
        self.variant = variant
        self.betAmount = betAmount
        self.isDisabled = isDisabled
        self.action = action
    }

    var body: some View {
        let payoutText = color.payoutLabel(for: variant)
        let hasWager = betAmount > 0

        Button(action: action) {
            VStack(spacing: 6) {
                HStack(spacing: 4) {
                    Text(payoutText)
                        .font(.headline.bold().monospacedDigit())
                    Spacer(minLength: 2)
                    if hasWager {
                        Text(AppTheme.formatWholeCurrency(betAmount))
                            .font(.caption.bold().monospacedDigit())
                            .foregroundColor(AppTheme.canvas)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(AppTheme.brass)
                            .cornerRadius(10)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                }

                HStack {
                    Text(color.displayName)
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                }
            }
            .foregroundColor(color.buttonForegroundColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 74)
            .background(color.buttonFillColor)
            .cornerRadius(AppTheme.CornerRadius.control + 2)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control - 1)
                    .stroke(
                        hasWager ? AppTheme.brass : color.buttonForegroundColor.opacity(0.25),
                        lineWidth: hasWager ? 1.5 : 1
                    )
                    .padding(3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control + 2)
                    .stroke(
                        hasWager ? AppTheme.brass : (color == .black ? AppTheme.border : Color.clear),
                        lineWidth: hasWager ? 1.5 : 1
                    )
            )
        }
        .buttonStyle(DeskPressButtonStyle())
        .opacity(hasWager ? 0.96 : (isDisabled ? 0.52 : 1.0))
        .disabled(isDisabled)
        .accessibilityLabel("Bet on \(color.displayName), \(payoutText) payout")
        .accessibilityValue("Current bet \(AppTheme.formatWholeCurrency(betAmount))")
        .accessibilityHint("Adds the entered bet amount to \(color.displayName).")
    }
}

/// Tactile circular casino chip button with dashed edge inlays and recessed denomination medallion.
struct CasinoChipButton: View {
    let label: String
    let rimColor: Color
    let textColor: Color
    let isDisabled: Bool
    let accessibilityLabelText: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(rimColor)
                    .frame(width: 52, height: 52)

                Circle()
                    .stroke(
                        AppTheme.textPrimary.opacity(0.75),
                        style: StrokeStyle(lineWidth: 3.5, dash: [5, 7])
                    )
                    .frame(width: 46, height: 46)

                Circle()
                    .fill(AppTheme.canvas)
                    .overlay(
                        Circle()
                            .stroke(rimColor.opacity(0.85), lineWidth: 1.5)
                    )
                    .frame(width: 36, height: 36)

                Text(label)
                    .font(.caption2.bold().monospacedDigit())
                    .foregroundColor(textColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(DeskPressButtonStyle())
        .opacity(isDisabled ? 0.4 : 1.0)
        .disabled(isDisabled)
        .accessibilityLabel(accessibilityLabelText)
    }
}
