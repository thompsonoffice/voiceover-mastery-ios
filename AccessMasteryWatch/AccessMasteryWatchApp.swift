import SwiftUI

/// Access Mastery for Apple Watch: the same book and lesson paths, in short screens
/// that scroll with the Digital Crown. It runs without the iPhone app.
@main
struct AccessMasteryWatchApp: App {
    @StateObject private var progress: ProgressStore
    private let loaded: Result<Library, Error>

    init() {
        let store = ProgressStore(defaults: SharedLaunch.makeDefaults())
        if let scene = SharedLaunch.screenshotScene {
            store.applyScreenshotLaunch(scene)
        } else if store.deviceID == nil {
            store.chooseDevice("watch")
        }
        _progress = StateObject(wrappedValue: store)
        loaded = Result { try Library(book: BookLoader.loadBundled()) }
    }

    var body: some Scene {
        WindowGroup {
            switch loaded {
            case .success(let library):
                WatchRootView(scene: SharedLaunch.screenshotScene)
                    .environmentObject(library)
                    .environmentObject(progress)
            case .failure(let error):
                Text("Access Mastery could not load its guide. \(error.localizedDescription)")
            }
        }
    }
}
