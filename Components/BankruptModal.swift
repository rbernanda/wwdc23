import SwiftUI

struct BankruptModal: View {
    @Environment(\.dismiss) private var dismiss
    let onRestart: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Text("Your balance reached $0")
                .font(.title.bold())
                .foregroundColor(AppTheme.textPrimary)
                .multilineTextAlignment(.center)

            Text("Restart the table to reset your balance to $100 and clear the history.")
                .font(.body)
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)

            Spacer()

            HStack(spacing: 12) {
                Button {
                    onRestart()
                    dismiss()
                } label: {
                    Text("Restart Game")
                        .font(.headline)
                        .foregroundColor(AppTheme.canvas)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(AppTheme.emerald)
                        .cornerRadius(AppTheme.CornerRadius.control)
                }
                .buttonStyle(.plain)

                Button {
                    dismiss()
                } label: {
                    Text("Close")
                        .font(.headline)
                        .foregroundColor(AppTheme.textPrimary)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(AppTheme.elevatedSurface)
                        .cornerRadius(AppTheme.CornerRadius.control)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                                .stroke(AppTheme.border, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.cancelAction)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.canvas.ignoresSafeArea())
    }
}
