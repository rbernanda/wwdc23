import Foundation

#if canImport(UIKit)
import UIKit
#endif

@MainActor
enum HapticFeedback {
    static func chipPlaced() {
        #if canImport(UIKit)
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        #endif
    }

    static func spinStarted() {
        #if canImport(UIKit)
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        #endif
    }

    static func outcome(_ outcome: BetRecord.Outcome, isBankrupt: Bool) {
        #if canImport(UIKit)
        if isBankrupt {
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            return
        }
        switch outcome {
        case .win:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .push:
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        case .loss:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        }
        #endif
    }
}
