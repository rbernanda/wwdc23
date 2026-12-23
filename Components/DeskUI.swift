import SwiftUI

/// Recessed segmented control using a raised slate plate and brass accent bar instead of solid amber fills.
struct DeskSegmentedControl<Option: Identifiable & Hashable>: View {
    let options: [Option]
    let selection: Option
    let title: (Option) -> String
    var subtitle: ((Option) -> String?)? = nil
    var accessibilityLabelForOption: ((Option) -> String)? = nil
    var isDisabled: Bool = false
    let onSelect: (Option) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var selectionNamespace

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options) { option in
                let isSelected = option == selection
                Button {
                    onSelect(option)
                } label: {
                    VStack(spacing: 2) {
                        Text(title(option))
                            .font(.subheadline.weight(isSelected ? .semibold : .medium).monospacedDigit())
                            .lineLimit(1)
                            .minimumScaleFactor(0.78)

                        if let sub = subtitle?(option) {
                            Text(sub)
                                .font(.caption2.monospacedDigit())
                                .foregroundColor(isSelected ? AppTheme.brass : AppTheme.textSecondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                    }
                    .foregroundColor(isSelected ? AppTheme.textPrimary : AppTheme.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, subtitle == nil ? 8 : 6)
                    .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTapTarget)
                    .background(
                        ZStack(alignment: .bottom) {
                            if isSelected {
                                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control - 2)
                                    .fill(AppTheme.elevatedSurface)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control - 2)
                                            .stroke(AppTheme.border.opacity(0.65), lineWidth: 1)
                                    )
                                    .matchedGeometryEffect(id: "segmentHighlight", in: selectionNamespace)

                                Rectangle()
                                    .fill(AppTheme.brass)
                                    .frame(height: 2)
                                    .padding(.horizontal, 12)
                                    .matchedGeometryEffect(id: "segmentBrassRule", in: selectionNamespace)
                            }
                        }
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(isDisabled)
                .accessibilityLabel(accessibilityLabelForOption?(option) ?? title(option))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(4)
        .background(AppTheme.canvas)
        .cornerRadius(AppTheme.CornerRadius.control + 2)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control + 2)
                .stroke(AppTheme.hairline, lineWidth: 1)
        )
        .opacity(isDisabled ? 0.55 : 1.0)
        .animation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.85), value: selection)
    }
}

/// Hairline brass-accented section rule used as the repeating identity motif across views.
struct BrassLedgerRule: View {
    var highlightWidth: CGFloat = 44

    var body: some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(AppTheme.brass)
                .frame(width: highlightWidth, height: 2)
            Rectangle()
                .fill(AppTheme.hairline)
                .frame(height: 1)
        }
        .accessibilityHidden(true)
    }
}

/// Editorial surface container with subtle hairline framing and no heavy nested chrome.
struct LedgerSurface<Content: View>: View {
    var background: Color = AppTheme.surface
    var borderColor: Color = AppTheme.hairline
    var padding: CGFloat = 20
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(background)
            .cornerRadius(AppTheme.CornerRadius.card)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.card)
                    .stroke(borderColor, lineWidth: 1)
            )
    }
}

/// Subtle tactile press feedback for interactive controls so touch/click states are unmistakable.
struct DeskPressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Visual comparison gauge placing true probability against bookmaker break-even threshold (0-100%).
struct ProbabilityEdgeGauge: View {
    let impliedPercent: Double
    let truePercent: Double
    var showLabels: Bool = true

    var body: some View {
        let clampedImplied = min(max(impliedPercent, 0), 100)
        let clampedTrue = min(max(truePercent, 0), 100)
        let edge = clampedTrue - clampedImplied
        let isPositive = edge > 0.05
        let isNegative = edge < -0.05
        let edgeColor: Color = isPositive ? AppTheme.emerald : (isNegative ? AppTheme.lossText : AppTheme.textSecondary)

        VStack(alignment: .leading, spacing: 8) {
            if showLabels {
                HStack {
                    Text("Break-even \(AppTheme.formatPercent(clampedImplied))")
                        .font(.caption.monospacedDigit())
                        .foregroundColor(AppTheme.brass)
                    Spacer()
                    Text("True win \(AppTheme.formatPercent(clampedTrue))")
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .foregroundColor(edgeColor)
                }
            }

            GeometryReader { geo in
                let width = max(geo.size.width, 1)
                let impliedX = width * CGFloat(clampedImplied / 100.0)
                let trueX = width * CGFloat(clampedTrue / 100.0)
                let minX = min(impliedX, trueX)
                let spanWidth = max(abs(trueX - impliedX), 2)

                ZStack(alignment: .leading) {
                    // Track
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppTheme.canvas)
                        .frame(height: 12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(AppTheme.hairline, lineWidth: 1)
                        )

                    // Base probability fill up to lower bound
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppTheme.elevatedSurface)
                        .frame(width: minX, height: 12)

                    // Edge gap highlight between break-even and true probability
                    Rectangle()
                        .fill(edgeColor.opacity(0.85))
                        .frame(width: spanWidth, height: 12)
                        .offset(x: minX)

                    // Break-even brass tick marker
                    Rectangle()
                        .fill(AppTheme.brass)
                        .frame(width: 2.5, height: 22)
                        .offset(x: min(max(impliedX - 1.25, 0), width - 2.5))

                    // True probability ivory pin
                    Circle()
                        .fill(edgeColor)
                        .overlay(Circle().stroke(AppTheme.canvas, lineWidth: 2))
                        .frame(width: 14, height: 14)
                        .offset(x: min(max(trueX - 7, 0), width - 14))
                }
                .frame(height: 22)
            }
            .frame(height: 22)

            HStack {
                Text("0%")
                Spacer()
                Text("50%")
                Spacer()
                Text("100%")
            }
            .font(.caption2.monospacedDigit())
            .foregroundColor(AppTheme.textSecondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Probability comparison")
        .accessibilityValue("Break-even is \(AppTheme.formatPercent(clampedImplied)) and estimated true win chance is \(AppTheme.formatPercent(clampedTrue)), an edge of \(AppTheme.formatPercent(edge, signed: true)).")
    }
}
