import Foundation

/// The seven steps every device's lesson path follows. Each step points at
/// chapters or sections that already exist in the book. Nothing here adds
/// gestures or instructions; a step with no Apple-sourced chapter says so.
enum LessonStage: String, CaseIterable, Identifiable {
    case basics
    case controls
    case navigation
    case rotor
    case input
    case settings
    case troubleshooting

    var id: String { rawValue }

    var number: Int { (Self.allCases.firstIndex(of: self) ?? 0) + 1 }
}

/// One link in a lesson path: a chapter, or one section of a chapter.
struct LessonRef: Identifiable, Hashable {
    var chapterID: String
    var sectionID: String?

    init(_ chapterID: String, _ sectionID: String? = nil) {
        self.chapterID = chapterID
        self.sectionID = sectionID
    }

    var id: String { sectionID.map { "\(chapterID)#\($0)" } ?? chapterID }
}

struct LessonStep: Identifiable {
    var stage: LessonStage
    /// Step title for this device, for example "Remote controls" on Apple TV.
    var title: String
    var lessons: [LessonRef]
    /// Shown when a step is thin, shared with another device, or not covered yet.
    var note: String?

    var id: String { stage.rawValue }
}

struct DevicePath: Identifiable {
    /// The book part ID, for example "tv".
    var id: String
    var name: String
    /// One sentence shown in the picker.
    var summary: String
    /// True when the device has no Access Mastery app (HomePod).
    var lessonsOnly: Bool
    var steps: [LessonStep]
}

enum DevicePaths {
    /// Picker order: iPhone, iPad, Mac, Apple Vision Pro, Apple Watch, Apple TV, HomePod.
    static let all: [DevicePath] = [iPhone, iPad, mac, vision, watch, tv, homePod]

    static func path(_ id: String) -> DevicePath? { all.first { $0.id == id } }

    static let iPhone = DevicePath(
        id: "iphone",
        name: "iPhone",
        summary: "Touch gestures, the rotor, typing, braille, and everyday apps.",
        lessonsOnly: false,
        steps: [
            LessonStep(stage: .basics, title: "Basics", lessons: [LessonRef("1.1"), LessonRef("1.2")]),
            LessonStep(stage: .controls, title: "Gestures", lessons: [LessonRef("1.3"), LessonRef("1.4"), LessonRef("1.6")]),
            LessonStep(stage: .navigation, title: "Navigation", lessons: [LessonRef("1.5"), LessonRef("1.7"), LessonRef("1.14")]),
            LessonStep(stage: .rotor, title: "The rotor", lessons: [LessonRef("1.8"), LessonRef("1.9")]),
            LessonStep(stage: .input, title: "Typing and input", lessons: [LessonRef("1.10"), LessonRef("1.11"), LessonRef("1.12"), LessonRef("1.13"), LessonRef("1.23"), LessonRef("1.24")]),
            LessonStep(stage: .settings, title: "Settings", lessons: [LessonRef("1.15"), LessonRef("1.16"), LessonRef("1.17")]),
            LessonStep(stage: .troubleshooting, title: "Troubleshooting", lessons: [LessonRef("1.25")]),
        ]
    )

    static let iPad = DevicePath(
        id: "ipad",
        name: "iPad",
        summary: "What carries over from iPhone, plus the Dock, keyboards, and multitasking.",
        lessonsOnly: false,
        steps: [
            LessonStep(stage: .basics, title: "Basics", lessons: [LessonRef("2.1"), LessonRef("1.2")]),
            LessonStep(stage: .controls, title: "Gestures", lessons: [LessonRef("1.3"), LessonRef("1.4"), LessonRef("2.2")],
                       note: "Core gestures are taught in the iPhone chapters. Chapter 2.1 explains what carries over to iPad."),
            LessonStep(stage: .navigation, title: "Navigation", lessons: [LessonRef("1.5"), LessonRef("2.4")]),
            LessonStep(stage: .rotor, title: "The rotor", lessons: [LessonRef("1.8"), LessonRef("1.9")],
                       note: "The rotor is taught in the iPhone chapters. Chapter 2.1 explains what carries over to iPad."),
            LessonStep(stage: .input, title: "Typing and keyboards", lessons: [LessonRef("2.3"), LessonRef("1.10"), LessonRef("1.11")]),
            LessonStep(stage: .settings, title: "Settings", lessons: [LessonRef("1.15"), LessonRef("1.16")],
                       note: "VoiceOver settings are taught in the iPhone chapters."),
            LessonStep(stage: .troubleshooting, title: "Troubleshooting", lessons: [LessonRef("2.5")]),
        ]
    )

    static let mac = DevicePath(
        id: "mac",
        name: "Mac",
        summary: "The VO modifier, keyboard commands, trackpad gestures, and VoiceOver Utility.",
        lessonsOnly: false,
        steps: [
            LessonStep(stage: .basics, title: "Basics", lessons: [LessonRef("3.1"), LessonRef("3.2")]),
            LessonStep(stage: .controls, title: "Keys and trackpad gestures", lessons: [LessonRef("3.7"), LessonRef("3.6")]),
            LessonStep(stage: .navigation, title: "Navigation", lessons: [LessonRef("3.3"), LessonRef("3.8")]),
            LessonStep(stage: .rotor, title: "The rotor", lessons: [LessonRef("3.4")]),
            LessonStep(stage: .input, title: "Typing and text", lessons: [LessonRef("3.6", "text-gestures")],
                       note: "This guide does not have a separate Mac typing chapter yet. Apple's VoiceOver User Guide for Mac has the full list of text commands."),
            LessonStep(stage: .settings, title: "Settings", lessons: [LessonRef("3.5")]),
            LessonStep(stage: .troubleshooting, title: "Troubleshooting", lessons: [LessonRef("3.9")]),
        ]
    )

    static let vision = DevicePath(
        id: "vision",
        name: "Apple Vision Pro",
        summary: "Pinch gestures with your hands, the rotor, and typing in visionOS.",
        lessonsOnly: false,
        steps: [
            LessonStep(stage: .basics, title: "Basics", lessons: [LessonRef("6.1")]),
            LessonStep(stage: .controls, title: "Pinch gestures", lessons: [LessonRef("6.1", "how-pinch-gestures-are-named"), LessonRef("6.2", "gestures-that-control-voiceover")]),
            LessonStep(stage: .navigation, title: "Navigation", lessons: [LessonRef("6.2", "basic-navigation-gestures"), LessonRef("6.2", "reading-gestures"), LessonRef("6.2", "scrolling"), LessonRef("6.2", "flat-or-grouped-navigation")]),
            LessonStep(stage: .rotor, title: "The rotor", lessons: [LessonRef("6.2", "use-the-rotor")]),
            LessonStep(stage: .input, title: "Typing and input", lessons: [LessonRef("6.3", "enter-text"), LessonRef("6.3", "typing-feedback-settings")]),
            LessonStep(stage: .settings, title: "Settings", lessons: [LessonRef("6.3", "volume-voice-verbosity-and-activities"), LessonRef("6.1", "see-or-change-all-commands")]),
            LessonStep(stage: .troubleshooting, title: "Troubleshooting", lessons: [LessonRef("6.3", "troubleshooting"), LessonRef("6.3", "uncertainty-you-should-expect")]),
        ]
    )

    static let watch = DevicePath(
        id: "watch",
        name: "Apple Watch",
        summary: "Touch gestures, the Digital Crown, the rotor, and watch faces.",
        lessonsOnly: false,
        steps: [
            LessonStep(stage: .basics, title: "Basics", lessons: [LessonRef("4.1")]),
            LessonStep(stage: .controls, title: "Gestures and hand gestures", lessons: [LessonRef("4.2", "touch-gestures"), LessonRef("4.2", "hand-gestures")]),
            LessonStep(stage: .navigation, title: "Navigation and the Digital Crown", lessons: [LessonRef("4.2", "digital-crown-navigation"), LessonRef("4.3")]),
            LessonStep(stage: .rotor, title: "The rotor", lessons: [LessonRef("4.2", "the-rotor")]),
            LessonStep(stage: .input, title: "Typing and input", lessons: [],
                       note: "Not in this guide yet. Typing and dictation with VoiceOver on Apple Watch will be added only from Apple's Apple Watch User Guide."),
            LessonStep(stage: .settings, title: "Settings", lessons: [LessonRef("4.4", "voiceover-settings-apple-lists"), LessonRef("4.4", "screen-curtain")]),
            LessonStep(stage: .troubleshooting, title: "Troubleshooting", lessons: [LessonRef("4.4", "troubleshooting")]),
        ]
    )

    static let tv = DevicePath(
        id: "tv",
        name: "Apple TV",
        summary: "The Siri Remote clickpad, navigation and exploration modes, and the rotor.",
        lessonsOnly: false,
        steps: [
            LessonStep(stage: .basics, title: "Basics", lessons: [LessonRef("5.1")]),
            LessonStep(stage: .controls, title: "Remote controls", lessons: [LessonRef("5.1", "move-and-select-in-brief"), LessonRef("5.2", "switch-modes")]),
            LessonStep(stage: .navigation, title: "Navigation", lessons: [LessonRef("5.2", "navigation-mode"), LessonRef("5.2", "exploration-mode")]),
            LessonStep(stage: .rotor, title: "The rotor", lessons: [LessonRef("5.2", "use-the-rotor")]),
            LessonStep(stage: .input, title: "Keyboards", lessons: [LessonRef("5.3", "bluetooth-keyboard-commands")]),
            LessonStep(stage: .settings, title: "Settings and audio descriptions", lessons: [LessonRef("5.3", "voiceover-settings"), LessonRef("5.3", "audio-descriptions")]),
            LessonStep(stage: .troubleshooting, title: "Troubleshooting", lessons: [LessonRef("5.3", "troubleshooting")]),
        ]
    )

    static let homePod = DevicePath(
        id: "homepod",
        name: "HomePod",
        summary: "Lessons only. HomePod does not run apps, so learn its VoiceOver touch controls here.",
        lessonsOnly: true,
        steps: [
            LessonStep(stage: .basics, title: "Basics", lessons: [LessonRef("8.1")]),
            LessonStep(stage: .controls, title: "Touch controls", lessons: [LessonRef("8.2", "find-and-select-a-control"), LessonRef("8.2", "voiceover-gestures-apple-documents")]),
            LessonStep(stage: .navigation, title: "Navigation", lessons: [LessonRef("8.2", "the-same-actions-with-voiceover-off")],
                       note: "HomePod has no screen. Finding a control on top of the speaker by touch is how you move around."),
            LessonStep(stage: .rotor, title: "The rotor", lessons: [],
                       note: "Apple's HomePod VoiceOver pages do not list a rotor, so this guide does not describe one."),
            LessonStep(stage: .input, title: "Siri instead of typing", lessons: [LessonRef("8.2", "voiceover-gestures-apple-documents")],
                       note: "HomePod has no keyboard. Apple documents Siri by voice, or double-tap and hold when Play/Pause is selected."),
            LessonStep(stage: .settings, title: "Settings", lessons: [LessonRef("8.1", "voiceover-settings-for-homepod")]),
            LessonStep(stage: .troubleshooting, title: "Troubleshooting", lessons: [LessonRef("8.2", "troubleshooting")]),
        ]
    )
}
