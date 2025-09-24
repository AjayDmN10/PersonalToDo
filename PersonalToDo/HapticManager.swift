import SwiftUI

// A simple manager for triggering haptic feedback.
class HapticManager {
    
    // Static instance to be used across the app
    static let instance = HapticManager()
    
    private init() {} // Private initializer
    
    // Triggers a notification-style haptic feedback.
    // - .success: A gentle success vibration.
    // - .warning: A warning vibration.
    // - .error: A more prominent error vibration.
    func notification(type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
    
    // Triggers an impact-style haptic feedback.
    // - .light, .medium, .heavy: Different intensities of "tap" vibrations.
    // - .rigid, .soft: More distinct tap styles.
    func impact(style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
}
