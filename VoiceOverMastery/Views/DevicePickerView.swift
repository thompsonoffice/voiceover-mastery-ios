import SwiftUI

/// Routes for the device picker and the lesson paths inside Browse.
enum LessonRoute: Hashable {
    case picker
    case path(String)
    case lesson(chapterID: String, sectionID: String?)
}

/// "Choose your device". Shown once after the welcome choice, and again from Browse.
struct DevicePickerView: View {
    var isGate: Bool
    @EnvironmentObject private var progress: ProgressStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if isGate {
            NavigationStack { content }
        } else {
            content
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Choose your device")
                    .font(.largeTitle.weight(.bold))
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityHeading(.h1)
                    .accessibilityIdentifier("devicePickerTitle")
                Text("Pick the device you want to learn VoiceOver on. Each one has its own lesson path: basics, controls, navigation, the rotor, typing, settings, and troubleshooting. You can learn any device from here, and change your choice later in Browse.")
                    .font(.body)
                ForEach(DevicePaths.all) { device in
                    Button {
                        progress.chooseDevice(device.id)
                        if !isGate { dismiss() }
                    } label: {
                        DeviceChoiceLabel(device: device, selected: progress.deviceID == device.id)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel(device.name)
                    .accessibilityValue(progress.deviceID == device.id ? "Current choice" : "")
                    .accessibilityHint(device.summary)
                    .accessibilityAddTraits(progress.deviceID == device.id ? .isSelected : [])
                    .accessibilityIdentifier("device-\(device.id)")
                }
            }
            .readableWidth()
            .padding()
        }
        .clipped()
        .navigationTitle("Devices")
        .inlineNavigationBar()
    }
}

private struct DeviceChoiceLabel: View {
    let device: DevicePath
    let selected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(selected ? "\(device.name), current choice" : device.name)
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.primary)
            Text(device.summary)
                .font(.subheadline)
                .foregroundStyle(Color.primary)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
    }
}

/// The chosen device at the top of Browse, with a way to change it.
struct YourDeviceSection: View {
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        Section {
            SectionHeader("Your lesson path")
            if let id = progress.deviceID, let device = DevicePaths.path(id) {
                NavigationLink(value: LessonRoute.path(device.id)) {
                    PathRowLabel(device: device)
                }
                .accessibilityIdentifier("yourPath")
            }
            NavigationLink(value: LessonRoute.picker) {
                Text("Choose a different device")
                    .font(.body)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .accessibilityHint("Lists iPhone, iPad, Mac, Apple Vision Pro, Apple Watch, Apple TV, and HomePod.")
            .accessibilityIdentifier("changeDevice")
        }
    }
}

struct PathRowLabel: View {
    let device: DevicePath
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        let (done, total) = progressCount
        VStack(alignment: .leading, spacing: 2) {
            Text("\(device.name) lesson path")
                .font(.body.weight(.semibold))
            Text("\(device.steps.count) steps. \(done) of \(total) chapters complete.")
                .font(.subheadline)
                .supportingStyle()
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(device.name) lesson path, \(device.steps.count) steps, \(done) of \(total) chapters complete")
    }

    private var progressCount: (Int, Int) {
        let ids = Set(device.steps.flatMap(\.lessons).map(\.chapterID))
        return (ids.filter { progress.isComplete($0) }.count, ids.count)
    }
}

/// Navigation destinations for LessonRoute, shared by Browse on iPhone and Mac.
struct LessonRouteDestination: View {
    let route: LessonRoute
    @EnvironmentObject private var library: Library

    var body: some View {
        switch route {
        case .picker:
            DevicePickerView(isGate: false)
        case .path(let id):
            if let device = DevicePaths.path(id) {
                LessonPathView(device: device)
            } else {
                MissingView()
            }
        case .lesson(let chapterID, let sectionID):
            if let chapter = library.book.chapter(chapterID) {
                ChapterReaderView(chapter: chapter, startSectionID: sectionID)
            } else {
                MissingView()
            }
        }
    }
}

/// One device's structured path. Each step is a heading; each lesson opens a chapter or a section.
struct LessonPathView: View {
    let device: DevicePath
    /// Set on iPad's split view so a lesson opens in the detail column.
    var selection: Binding<LessonRef?>? = nil
    @EnvironmentObject private var library: Library

    var body: some View {
        List {
            Section {
                Text(intro)
                    .font(.body)
                    .accessibilityIdentifier("pathIntro")
            }
            ForEach(device.steps) { step in
                Section {
                    SectionHeader("Step \(step.stage.number). \(step.title)")
                    if let note = step.note {
                        Text(note)
                            .font(.body)
                            .accessibilityIdentifier("note-\(step.id)")
                    }
                    ForEach(step.lessons) { lesson in
                        row(lesson)
                    }
                }
            }
        }
        .navigationTitle(device.name)
    }

    private var intro: String {
        var text = "\(device.steps.count) steps for VoiceOver on \(device.name). Each lesson opens a chapter or a section of the guide."
        if device.lessonsOnly {
            text += " \(device.name) does not run apps, so you learn it here and practice on the device itself."
        }
        return text
    }

    @ViewBuilder
    private func row(_ lesson: LessonRef) -> some View {
        if let selection {
            Button {
                selection.wrappedValue = lesson
            } label: {
                LessonLabel(lesson: lesson)
            }
            .accessibilityIdentifier("lesson-\(lesson.id)")
        } else {
            NavigationLink(value: LessonRoute.lesson(chapterID: lesson.chapterID, sectionID: lesson.sectionID)) {
                LessonLabel(lesson: lesson)
            }
            .accessibilityIdentifier("lesson-\(lesson.id)")
        }
    }
}

struct LessonLabel: View {
    let lesson: LessonRef
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        let chapter = library.book.chapter(lesson.chapterID)
        let platform = chapter.flatMap { library.book.part($0.partID)?.platform } ?? ""
        let section = lesson.sectionID.flatMap { id in chapter?.sections.first { $0.id == id }?.heading }
        let status = progress.isComplete(lesson.chapterID) ? "Chapter complete" : "Not complete"
        let title = "\(lesson.chapterID). \(chapter?.title ?? "")"
        VStack(alignment: .leading, spacing: 2) {
            Text(section ?? title)
                .font(.body.weight(.semibold))
            Text(section == nil ? "\(platform). \(status)." : "In \(title), \(platform). \(status).")
                .font(.subheadline)
                .supportingStyle()
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(section.map { "\($0), in chapter \(title), \(platform), \(status)" } ?? "Chapter \(title), \(platform), \(status)")
    }
}
