import Foundation

/// Launch arguments shared by the Apple TV and Apple Watch apps.
/// `-VoiceOverMasteryScreenshot <scene>` starts on a fixed screen for App Store screenshots.
enum SharedLaunch {
    static var screenshotScene: String? {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-VoiceOverMasteryScreenshot") else { return nil }
        if args.indices.contains(index + 1), !args[index + 1].hasPrefix("-") {
            return args[index + 1]
        }
        return "lessons"
    }

    static func makeDefaults() -> UserDefaults {
        let args = ProcessInfo.processInfo.arguments
        let suiteName: String?
        if args.contains("-VoiceOverMasteryUITesting") {
            suiteName = "VoiceOverMasteryUITesting"
        } else if screenshotScene != nil {
            suiteName = "VoiceOverMasteryScreenshot"
        } else {
            suiteName = nil
        }
        guard let suiteName, let suite = UserDefaults(suiteName: suiteName) else { return .standard }
        suite.removePersistentDomain(forName: suiteName)
        return suite
    }
}
