import SwiftUI

struct ResponsibleGamblingModal: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Responsible Gambling")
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
                .accessibilityLabel("Close Responsible Gambling")
                .keyboardShortcut(.cancelAction)
            }

            BrassLedgerRule(highlightWidth: 48)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    sectionBlock(
                        title: "Why casino odds stay negative",
                        lines: [
                            "Mini 19 and American 38 wheels hold a 5.26% house edge (1/19 and 2/38).",
                            "European 37 single-zero wheels cut that edge in half to 2.70% (1/37), yet every wager remains negative expected value.",
                            "No betting pattern can turn a fixed negative-EV game into a profitable long-term system."
                        ]
                    )

                    sectionBlock(
                        title: "Three myths to watch for",
                        lines: [
                            "Gambler's Fallacy: Five Reds in a row does not make Black more likely on the next spin. Each spin is mathematically independent.",
                            "Chasing losses: Raising your stake after losing does not recover past losses; it raises your risk of losing the entire bankroll.",
                            "Hot or cold streaks: A balanced wheel has no memory of previous pockets."
                        ]
                    )

                    sectionBlock(
                        title: "Practical guardrails",
                        lines: [
                            "Treat casino games strictly as paid entertainment with a budget you can afford to lose.",
                            "Set a time and spending limit before you start, and stop when either limit is reached."
                        ]
                    )

                    LedgerSurface(background: AppTheme.surface, borderColor: AppTheme.brass.opacity(0.45), padding: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Need support?")
                                .font(AppTheme.Typography.editorialHeadline(.headline))
                                .foregroundColor(AppTheme.brass)

                            Text("If gambling stops feeling like entertainment or causes financial stress, confidential help is available:")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)

                            Text("US Helpline (NCPG): 1-800-522-4700 or ncpgambling.org")
                                .font(.subheadline.monospacedDigit())
                                .foregroundColor(AppTheme.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)

                            Text("UK Support (GamCare): gamcare.org.uk")
                                .font(.subheadline.monospacedDigit())
                                .foregroundColor(AppTheme.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)

                            Text("Outside the US or UK, contact your local public health or gambling support helpline.")
                                .font(.footnote)
                                .foregroundColor(AppTheme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(.vertical, 4)
            }

            Button {
                dismiss()
            } label: {
                Text("Back to Table")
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

    private func sectionBlock(title: String, lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppTheme.Typography.editorialHeadline(.headline))
                .foregroundColor(AppTheme.textPrimary)

            ForEach(lines, id: \.self) { line in
                Text(line)
                    .font(.subheadline)
                    .lineSpacing(3)
                    .foregroundColor(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
