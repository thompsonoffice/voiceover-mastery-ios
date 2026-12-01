import SwiftUI

/// Access Mastery for Apple TV. The book, lesson paths, and progress model are shared
/// with the iPhone, iPad, Mac, and Vision Pro app. The views here are focus-based so
/// every paragraph can be reached with the Siri Remote and read by VoiceOver.
@main
struct AccessMasteryTVApp: App {
    @StateObject private var progress: ProgressStore
    private let loaded: Result<Library, Error>

    init() {
        let store = ProgressStore(defaults: SharedLaunch.makeDefaults())
        if let scene = SharedLaunch.screenshotScene {
            store.applyScreenshotLaunch(scene)
        } else if store.deviceID == nil {
            store.chooseDevice("tv")
        }
        _progress = StateObject(wrappedValue: store)
        loaded = Result { try Library(book: BookLoader.loadBundled()) }
    }

    var body: some Scene {
        WindowGroup {
            switch loaded {
            case .success(let library):
                TVRootView(initialTab: SharedLaunch.screenshotScene ?? "lessons")
                    .environmentObject(library)
                    .environmentObject(progress)
            case .failure(let error):
                Text("Access Mastery could not load its guide. \(error.localizedDescription)")
                    .padding()
            }
        }
    }
}
