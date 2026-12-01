import SwiftUI

enum WatchRoute: Hashable {
    case path(String)
    case part(String)
    case chapter(String, String?)
}

struct WatchRootView: View {
    var scene: String?
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var progress: ProgressStore
    @State private var stack: [WatchRoute] = []

    var body: some View {
        NavigationStack(path: $stack) {
            List {
                if let id = progress.deviceID, let device = DevicePaths.path(id) {
                    Section {
                        NavigationLink(value: WatchRoute.path(device.id)) {
                            Text("\(device.name) lessons")
                        }
                        .accessibilityIdentifier("yourPath")
                    } header: {
                        Text("Your lesson path").accessibilityAddTraits(.isHeader)
                    }
                }
                Section {
                    ForEach(DevicePaths.all) { device in
                        NavigationLink(value: WatchRoute.path(device.id)) {
                            Text(device.name)
                        }
                        .accessibilityIdentifier("device-\(device.id)")
                    }
                } header: {
                    Text("Choose your device").accessibilityAddTraits(.isHeader)
                }
                Section {
                    ForEach(library.book.parts) { part in
                        NavigationLink(value: WatchRoute.part(part.id)) {
                            Text(part.platform)
                        }
                    }
                } header: {
                    Text("All chapters").accessibilityAddTraits(.isHeader)
                }
                Section {
                    Text("Access Mastery collects no data. Progress stays on this watch. Not affiliated with Apple.")
                        .font(.footnote)
                }
            }
            .navigationTitle("Access Mastery")
            .navigationDestination(for: WatchRoute.self) { route in
                WatchDestination(route: route)
            }
        }
        .onAppear {
            switch scene {
            case "path": stack = [.path("watch")]
            case "chapter": stack = [.path("watch"), .chapter("4.2", "the-rotor")]
            default: break
            }
        }
    }
}

struct WatchDestination: View {
    let route: WatchRoute
    @EnvironmentObject private var library: Library

    var body: some View {
        switch route {
        case .path(let id):
            if let device = DevicePaths.path(id) { WatchPathView(device: device) } else { Text("Not available.") }
        case .part(let id):
            if let part = library.book.part(id) { WatchChapterList(part: part) } else { Text("Not available.") }
        case .chapter(let id, let section):
            if let chapter = library.book.chapter(id) {
                WatchReaderView(chapter: chapter, startSectionID: section)
            } else {
                Text("Not available.")
            }
        }
    }
}

struct WatchPathView: View {
    let device: DevicePath
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        List {
            Section {
                Button(progress.deviceID == device.id ? "This is your device" : "Make this my device") {
                    progress.chooseDevice(device.id)
                }
            }
            ForEach(device.steps) { step in
                Section {
                    if let note = step.note {
                        Text(note).font(.footnote)
                    }
                    ForEach(step.lessons) { lesson in
                        NavigationLink(value: WatchRoute.chapter(lesson.chapterID, lesson.sectionID)) {
                            Text(label(lesson))
                        }
                    }
                } header: {
                    Text("Step \(step.stage.number). \(step.title)").accessibilityAddTraits(.isHeader)
                }
            }
        }
        .navigationTitle(device.name)
    }

    private func label(_ lesson: LessonRef) -> String {
        let chapter = library.book.chapter(lesson.chapterID)
        let done = progress.isComplete(lesson.chapterID) ? ", complete" : ""
        if let id = lesson.sectionID, let heading = chapter?.sections.first(where: { $0.id == id })?.heading {
            return "\(heading) (\(lesson.chapterID))\(done)"
        }
        return "\(lesson.chapterID). \(chapter?.title ?? "")\(done)"
    }
}

struct WatchChapterList: View {
    let part: Part
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        List(part.chapters) { chapter in
            NavigationLink(value: WatchRoute.chapter(chapter.id, nil)) {
                Text("\(chapter.id). \(chapter.title)\(progress.isComplete(chapter.id) ? ", complete" : "")")
            }
        }
        .navigationTitle(part.platform)
    }
}

/// One chapter, read with the Digital Crown. Section headings are VoiceOver headings.
struct WatchReaderView: View {
    let chapter: Chapter
    var startSectionID: String?
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(chapter.id). \(chapter.title)")
                        .font(.headline)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(chapter.sections) { section in
                        Text(section.heading)
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)
                            .padding(.top, 6)
                            .id(section.id)
                        ForEach(Array(SectionBlocks.parse(section.text).enumerated()), id: \.offset) { item in
                            Text(item.element.text)
                                .font(.body)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    Button(progress.isComplete(chapter.id) ? "Complete. Undo" : "Mark complete") {
                        progress.toggleComplete(chapter.id)
                    }
                    .padding(.top, 8)
                }
            }
            .onAppear {
                progress.noteOpened(chapter.id)
                if let startSectionID {
                    progress.noteSection(chapter.id, startSectionID)
                    DispatchQueue.main.async { proxy.scrollTo(startSectionID, anchor: .top) }
                }
            }
        }
        .navigationTitle(chapter.id)
    }
}
