import Foundation

enum OddsFormat: String, CaseIterable, Identifiable, Equatable, Sendable {
    case decimal
    case american
    case fractional

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .decimal:
            return "Decimal"
        case .american:
            return "American"
        case .fractional:
            return "Fractional"
        }
    }

    var inputLabel: String {
        switch self {
        case .decimal:
            return "Decimal odds offered by the bookmaker"
        case .american:
            return "American odds offered by the bookmaker"
        case .fractional:
            return "Fractional odds offered by the bookmaker"
        }
    }

    var placeholder: String {
        switch self {
        case .decimal:
            return "2.10"
        case .american:
            return "+110"
        case .fractional:
            return "11/10"
        }
    }

    var validationMessage: String {
        switch self {
        case .decimal:
            return "Enter decimal odds greater than 1.00 (for example, 1.90 or 2.10)."
        case .american:
            return "Enter American odds at or above +100, or at or below -100 (for example, -110 or +125)."
        case .fractional:
            return "Enter fractional odds as numerator/denominator above 0 (for example, 9/10 or 5/4)."
        }
    }

    /// Parses user text in this odds format and returns equivalent European decimal odds (> 1.0).
    func parseToDecimalOdds(_ raw: String) -> Double? {
        let trimmed = raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")
        guard !trimmed.isEmpty else { return nil }

        switch self {
        case .decimal:
            guard let value = Double(trimmed), value.isFinite, value > 1.0 else {
                return nil
            }
            return value

        case .american:
            guard let value = Double(trimmed), value.isFinite else {
                return nil
            }
            if value >= 100.0 {
                return 1.0 + (value / 100.0)
            }
            if value <= -100.0 {
                return 1.0 + (100.0 / abs(value))
            }
            return nil

        case .fractional:
            let parts = trimmed.split(separator: "/", omittingEmptySubsequences: false)
            guard parts.count == 2 else { return nil }
            let numeratorText = parts[0].trimmingCharacters(in: .whitespaces)
            let denominatorText = parts[1].trimmingCharacters(in: .whitespaces)
            guard let numerator = Double(numeratorText),
                  let denominator = Double(denominatorText),
                  numerator.isFinite,
                  denominator.isFinite,
                  numerator > 0,
                  denominator > 0 else {
                return nil
            }
            return 1.0 + (numerator / denominator)
        }
    }

    /// Formats European decimal odds (> 1.0) into this display format.
    func format(decimalOdds: Double) -> String {
        guard decimalOdds.isFinite, decimalOdds > 1.0 else { return "" }

        switch self {
        case .decimal:
            return String(format: "%.2f", decimalOdds)

        case .american:
            if decimalOdds >= 2.0 {
                let american = Int(((decimalOdds - 1.0) * 100.0).rounded())
                return "+\(max(american, 100))"
            } else {
                let american = Int((-100.0 / (decimalOdds - 1.0)).rounded())
                return "\(min(american, -100))"
            }

        case .fractional:
            let netRatio = decimalOdds - 1.0
            let (numerator, denominator) = Self.approximateFraction(for: netRatio)
            return "\(numerator)/\(denominator)"
        }
    }

    /// Returns a compact summary of the equivalent representations in the other two formats.
    func alternativeSummary(forDecimalOdds decimalOdds: Double) -> String {
        let others = OddsFormat.allCases.filter { $0 != self }
        return others
            .map { "\($0.displayName) \($0.format(decimalOdds: decimalOdds))" }
            .joined(separator: " · ")
    }

    private static func approximateFraction(for ratio: Double) -> (Int, Int) {
        for denominator in 1...20 {
            let numerator = max(1, Int((ratio * Double(denominator)).rounded()))
            let error = abs((Double(numerator) / Double(denominator)) - ratio)
            if error < 0.0025 {
                return reduce(numerator, denominator)
            }
        }
        let scaledNumerator = max(1, Int((ratio * 100.0).rounded()))
        return reduce(scaledNumerator, 100)
    }

    private static func reduce(_ a: Int, _ b: Int) -> (Int, Int) {
        let divisor = gcd(a, b)
        return (a / divisor, b / divisor)
    }

    private static func gcd(_ a: Int, _ b: Int) -> Int {
        var x = abs(a)
        var y = abs(b)
        while y != 0 {
            let remainder = x % y
            x = y
            y = remainder
        }
        return max(x, 1)
    }
}
