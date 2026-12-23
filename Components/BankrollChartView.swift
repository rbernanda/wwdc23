import SwiftUI

struct BankrollChartView: View {
    let title: String
    let points: [SimulationPoint]
    let startingBankroll: Double
    let xAxisLabel: String
    let animationTrigger: Int
    var isInteractive: Bool = true
    var compactHeight: CGFloat = 220

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealProgress: CGFloat = 1.0
    @State private var scrubbedPoint: SimulationPoint? = nil

    var body: some View {
        let sampled = Self.downsample(points, maxBuckets: 120)
        let bounds = Self.valueBounds(for: sampled, startingBankroll: startingBankroll)
        let finalActual = points.last?.actualBankroll ?? startingBankroll
        let finalExpected = points.last?.expectedBankroll ?? startingBankroll
        let totalSteps = points.last?.step ?? 0
        let actualColor = finalActual >= startingBankroll ? AppTheme.emerald : AppTheme.lossText

        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(AppTheme.Typography.editorialHeadline(.headline))
                    .foregroundColor(AppTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                if let inspected = scrubbedPoint {
                    scrubReadoutBar(for: inspected, actualColor: actualColor)
                } else {
                    HStack(spacing: 16) {
                        legendItem(color: actualColor, isDashed: false, label: "Actual bankroll")
                        legendItem(color: AppTheme.brass, isDashed: true, label: "Expected value")
                        if isInteractive && sampled.count >= 2 {
                            Spacer()
                            Text("Drag chart to inspect")
                                .font(.caption2)
                                .foregroundColor(AppTheme.textSecondary)
                        }
                    }
                }
            }

            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .trailing) {
                    Text(Self.compactCurrency(bounds.max))
                    Spacer()
                    Text(Self.compactCurrency(startingBankroll))
                        .foregroundColor(AppTheme.brass)
                    Spacer()
                    Text(Self.compactCurrency(bounds.min))
                }
                .font(.caption2.monospacedDigit())
                .foregroundColor(AppTheme.textSecondary)
                .frame(width: 58, height: compactHeight, alignment: .trailing)

                GeometryReader { geo in
                    let size = geo.size
                    let startY = Self.yCoordinate(for: startingBankroll, bounds: bounds, height: size.height)
                    let maxStep = max(Double(sampled.last?.step ?? 1), 1.0)

                    ZStack {
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                            .fill(AppTheme.canvas)

                        // Subtle horizontal reference guides
                        Path { path in
                            path.move(to: CGPoint(x: 0, y: startY))
                            path.addLine(to: CGPoint(x: size.width, y: startY))
                        }
                        .stroke(
                            AppTheme.brass.opacity(0.45),
                            style: StrokeStyle(lineWidth: 1, dash: [3, 4])
                        )

                        if sampled.count >= 2 {
                            // Subtle directional area fill under actual bankroll path
                            areaPath(
                                for: sampled,
                                keyPath: \.actualBankroll,
                                bounds: bounds,
                                size: size
                            )
                            .fill(
                                LinearGradient(
                                    colors: [actualColor.opacity(0.22), actualColor.opacity(0.0)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .opacity(reduceMotion ? 1.0 : Double(revealProgress))

                            linePath(
                                for: sampled,
                                keyPath: \.expectedBankroll,
                                bounds: bounds,
                                size: size
                            )
                            .trim(from: 0, to: reduceMotion ? 1.0 : revealProgress)
                            .stroke(
                                AppTheme.brass,
                                style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round, dash: [6, 4])
                            )

                            linePath(
                                for: sampled,
                                keyPath: \.actualBankroll,
                                bounds: bounds,
                                size: size
                            )
                            .trim(from: 0, to: reduceMotion ? 1.0 : revealProgress)
                            .stroke(
                                actualColor,
                                style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round)
                            )

                            if let last = sampled.last, scrubbedPoint == nil {
                                let endX = (Double(last.step) / maxStep) * size.width
                                let endY = Self.yCoordinate(for: last.actualBankroll, bounds: bounds, height: size.height)
                                Circle()
                                    .fill(actualColor)
                                    .overlay(Circle().stroke(AppTheme.canvas, lineWidth: 2))
                                    .frame(width: 9, height: 9)
                                    .position(x: endX, y: endY)
                                    .opacity(reduceMotion || revealProgress >= 0.98 ? 1.0 : 0.0)
                            }

                            if let inspected = scrubbedPoint {
                                let xPos = (Double(inspected.step) / maxStep) * size.width
                                let actualY = Self.yCoordinate(for: inspected.actualBankroll, bounds: bounds, height: size.height)
                                let expectedY = Self.yCoordinate(for: inspected.expectedBankroll, bounds: bounds, height: size.height)

                                Path { path in
                                    path.move(to: CGPoint(x: xPos, y: 0))
                                    path.addLine(to: CGPoint(x: xPos, y: size.height))
                                }
                                .stroke(AppTheme.border.opacity(0.85), lineWidth: 1)

                                Circle()
                                    .fill(AppTheme.brass)
                                    .overlay(Circle().stroke(AppTheme.canvas, lineWidth: 1.5))
                                    .frame(width: 8, height: 8)
                                    .position(x: xPos, y: expectedY)

                                Circle()
                                    .fill(actualColor)
                                    .overlay(Circle().stroke(AppTheme.canvas, lineWidth: 2))
                                    .frame(width: 11, height: 11)
                                    .position(x: xPos, y: actualY)
                            }
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.control)
                            .stroke(AppTheme.hairline, lineWidth: 1)
                    )
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                guard isInteractive, !sampled.isEmpty, size.width > 0 else { return }
                                let ratio = min(max(value.location.x / size.width, 0), 1)
                                let targetStep = ratio * maxStep
                                if let nearest = sampled.min(by: { abs(Double($0.step) - targetStep) < abs(Double($1.step) - targetStep) }) {
                                    scrubbedPoint = nearest
                                }
                            }
                            .onEnded { _ in
                                scrubbedPoint = nil
                            }
                    )
                }
                .frame(height: compactHeight)
            }

            HStack {
                Spacer().frame(width: 66)
                Text("0")
                Spacer()
                Text("\(AppTheme.formatWholeNumber(totalSteps)) \(xAxisLabel)")
            }
            .font(.caption2.monospacedDigit())
            .foregroundColor(AppTheme.textSecondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(
            "Started at \(AppTheme.formatCurrency(startingBankroll)). After \(totalSteps) \(xAxisLabel.lowercased()), actual bankroll finished at \(AppTheme.formatCurrency(finalActual)) compared to \(AppTheme.formatCurrency(finalExpected)) expected."
        )
        .onAppear {
            triggerRevealAnimation()
        }
        .onChange(of: animationTrigger) { _ in
            scrubbedPoint = nil
            triggerRevealAnimation()
        }
    }

    private func scrubReadoutBar(for point: SimulationPoint, actualColor: Color) -> some View {
        let singular = xAxisLabel.hasSuffix("s") ? String(xAxisLabel.dropLast()) : xAxisLabel
        let delta = point.actualBankroll - point.expectedBankroll

        return HStack(spacing: 12) {
            Text("\(singular) \(AppTheme.formatWholeNumber(point.step))")
                .font(.caption.bold().monospacedDigit())
                .foregroundColor(AppTheme.textPrimary)

            Text("Actual \(AppTheme.formatCurrency(point.actualBankroll))")
                .font(.caption.weight(.semibold).monospacedDigit())
                .foregroundColor(actualColor)

            Text("EV \(AppTheme.formatCurrency(point.expectedBankroll))")
                .font(.caption.monospacedDigit())
                .foregroundColor(AppTheme.brass)

            Spacer(minLength: 0)

            Text("Diff \(AppTheme.formatCurrency(delta, signed: true))")
                .font(.caption.monospacedDigit())
                .foregroundColor(delta >= 0 ? AppTheme.emerald : AppTheme.lossText)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(AppTheme.elevatedSurface)
        .cornerRadius(AppTheme.CornerRadius.control - 2)
    }

    private func triggerRevealAnimation() {
        if reduceMotion {
            revealProgress = 1.0
            return
        }
        revealProgress = 0.0
        withAnimation(.easeOut(duration: 0.55)) {
            revealProgress = 1.0
        }
    }

    private func legendItem(color: Color, isDashed: Bool, label: String) -> some View {
        HStack(spacing: 6) {
            Path { path in
                path.move(to: CGPoint(x: 0, y: 4))
                path.addLine(to: CGPoint(x: 18, y: 4))
            }
            .stroke(
                color,
                style: isDashed
                    ? StrokeStyle(lineWidth: 1.8, dash: [4, 3])
                    : StrokeStyle(lineWidth: 2.4, lineCap: .round)
            )
            .frame(width: 18, height: 8)
            .accessibilityHidden(true)

            Text(label)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
        }
    }

    private func linePath(
        for points: [SimulationPoint],
        keyPath: KeyPath<SimulationPoint, Double>,
        bounds: (min: Double, max: Double),
        size: CGSize
    ) -> Path {
        let maxStep = max(Double(points.last?.step ?? 1), 1.0)
        return Path { path in
            for (offset, point) in points.enumerated() {
                let x = (Double(point.step) / maxStep) * size.width
                let y = Self.yCoordinate(for: point[keyPath: keyPath], bounds: bounds, height: size.height)
                if offset == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                } else {
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
        }
    }

    private func areaPath(
        for points: [SimulationPoint],
        keyPath: KeyPath<SimulationPoint, Double>,
        bounds: (min: Double, max: Double),
        size: CGSize
    ) -> Path {
        let maxStep = max(Double(points.last?.step ?? 1), 1.0)
        var path = linePath(for: points, keyPath: keyPath, bounds: bounds, size: size)
        if let last = points.last, let first = points.first {
            let lastX = (Double(last.step) / maxStep) * size.width
            let firstX = (Double(first.step) / maxStep) * size.width
            path.addLine(to: CGPoint(x: lastX, y: size.height))
            path.addLine(to: CGPoint(x: firstX, y: size.height))
            path.closeSubpath()
        }
        return path
    }

    private static func yCoordinate(for value: Double, bounds: (min: Double, max: Double), height: CGFloat) -> CGFloat {
        let padding: CGFloat = 14
        let usableHeight = max(height - (padding * 2), 1)
        let span = max(bounds.max - bounds.min, 1.0)
        let normalized = (value - bounds.min) / span
        return height - padding - (CGFloat(normalized) * usableHeight)
    }

    private static func valueBounds(
        for points: [SimulationPoint],
        startingBankroll: Double
    ) -> (min: Double, max: Double) {
        var minVal = min(startingBankroll, 0.0)
        var maxVal = startingBankroll
        for point in points {
            minVal = min(minVal, point.actualBankroll, point.expectedBankroll)
            maxVal = max(maxVal, point.actualBankroll, point.expectedBankroll)
        }
        if maxVal - minVal < 10.0 {
            maxVal = minVal + 10.0
        }
        return (min: minVal, max: maxVal)
    }

    /// Preserves first, last, and local min/max extrema per bucket so sharp drawdowns never smooth out.
    static func downsample(_ points: [SimulationPoint], maxBuckets: Int) -> [SimulationPoint] {
        guard points.count > maxBuckets * 2, maxBuckets > 2 else {
            return points
        }

        var result: [SimulationPoint] = [points[0]]
        let interior = points.dropFirst().dropLast()
        let bucketSize = max(1, interior.count / maxBuckets)
        var index = interior.startIndex

        while index < interior.endIndex {
            let end = interior.index(index, offsetBy: bucketSize, limitedBy: interior.endIndex) ?? interior.endIndex
            let slice = interior[index..<end]
            if let minPoint = slice.min(by: { $0.actualBankroll < $1.actualBankroll }),
               let maxPoint = slice.max(by: { $0.actualBankroll < $1.actualBankroll }) {
                if minPoint.step <= maxPoint.step {
                    result.append(minPoint)
                    if maxPoint.step != minPoint.step {
                        result.append(maxPoint)
                    }
                } else {
                    result.append(maxPoint)
                    result.append(minPoint)
                }
            }
            index = end
        }

        if let last = points.last {
            result.append(last)
        }
        return result
    }

    private static func compactCurrency(_ amount: Double) -> String {
        let absVal = abs(amount)
        let sign = amount < -0.5 ? "-" : ""
        if absVal >= 10_000 {
            return "\(sign)$\(String(format: "%.0fk", absVal / 1000.0))"
        }
        return "\(sign)$\(AppTheme.formatWholeNumber(Int(absVal.rounded())))"
    }
}
