import SwiftUI

enum TVRoute: Hashable {
    case path(String)
    case part(String)
    case chapter(String, String?)
}

struct TVRootView: View {
    @State private var tab: String

    init(initialTab: String) {
        _tab = State(initialValue: ["browse", "search", "about"].contains(initialTab) ? initialTab : "lessons")
    }

    var body: some View {
        TabView(selection: $tab) {
            TVLessonsTab(scene: SharedLaunch.screenshotScene)
                .tabItem { Text("Lessons") }
                .tag("lessons")
            TVBrowseTab()
                .tabItem { Text("Browse") }
                .tag("browse")
            TVSearchTab()
                .tabItem { Text("Search") }
                .tag("search")
            TVAboutTab()
                .tabItem { Text("About") }
                .tag("about")
        }
    }
}

/// Shared destinations for every tab's NavigationStack.
struct TVDestination: View {
    let route: TVRoute
    @EnvironmentObject private var library: Library

    var body: some View {
        switch route {
        case .path(let id):
            if let device = DevicePaths.path(id) {
                TVPathView(device: device)
            } else {
                Text("This part of the guide is not available.")
            }
        case .part(let id):
            if let part = library.book.part(id) {
                TVChapterList(part: part)
            } else {
                Text("This part of the guide is not available.")
            }
        case .chapter(let id, let section):
            if let chapter = library.book.chapter(id) {
                TVReaderView(chapter: chapter, startSectionID: section)
            } else {
                Text("This chapter is not available.")
            }
        }
    }
}

/// "Choose your device": every device's lesson path, starting with the one chosen last.
struct TVLessonsTab: View {
    @EnvironmentObject private var progress: ProgressStore
    @State private var stack: [TVRoute]

    init(scene: String?) {
        switch scene {
        case "path": _stack = State(initialValue: [.path("tv")])
        case "chapter": _stack = State(initialValue: [.path("tv"), .chapter("5.2", "use-the-rotor")])
        default: _stack = State(initialValue: [])
        }
    }

    var body: some View {
        NavigationStack(path: $stack) {
            List {
                Section {
                    ForEach(DevicePaths.all) { device in
                        NavigationLink(value: TVRoute.path(device.id)) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(progress.deviceID == device.id ? "\(device.name), current choice" : device.name)
                                    .font(.headline)
                                Text(device.summary)
                                    .font(.callout)
                            }
                            .padding(.vertical, 6)
                        }
                        .accessibilityIdentifier("device-\(device.id)")
                    }
                } header: {
                    Text("Choose your device")
                        .accessibilityAddTraits(.isHeader)
                }
            }
            .navigationTitle("Access Mastery")
            .navigationDestination(for: TVRoute.self) { TVDestination(route: $0) }
        }
    }
}

struct TVPathView: View {
    let device: DevicePath
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        List {
            Section {
                Button(progress.deviceID == device.id ? "\(device.name) is your device" : "Make \(device.name) my device") {
                    progress.chooseDevice(device.id)
                }
                .accessibilityIdentifier("chooseDevice")
            } header: {
                Text("\(device.steps.count) steps for VoiceOver on \(device.name)")
                    .accessibilityAddTraits(.isHeader)
            }
            ForEach(device.steps) { step in
                Section {
                    if let note = step.note {
                        // A focusable row, so the note can be reached with the remote.
                        Button {} label: { Text(note).font(.callout) }
                            .accessibilityLabel(note)
                    }
                    ForEach(step.lessons) { lesson in
                        NavigationLink(value: TVRoute.chapter(lesson.chapterID, lesson.sectionID)) {
                            Text(label(lesson))
                        }
                    }
                } header: {
                    Text("Step \(step.stage.number). \(step.title)")
                        .accessibilityAddTraits(.isHeader)
                }
            }
        }
        .navigationTitle(device.name)
    }

    private func label(_ lesson: LessonRef) -> String {
        let chapter = library.book.chapter(lesson.chapterID)
        let title = "\(lesson.chapterID). \(chapter?.title ?? "")"
        let status = progress.isComplete(lesson.chapterID) ? "Complete" : "Not complete"
        if let id = lesson.sectionID, let heading = chapter?.sections.first(where: { $0.id == id })?.heading {
            return "\(heading), in \(title). \(status)."
        }
        return "\(title). \(status)."
    }
}

struct TVBrowseTab: View {
    @EnvironmentObject private var library: Library

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(library.book.parts) { part in
                        NavigationLink(value: TVRoute.part(part.id)) {
                            Text("\(part.platform), \(part.chapters.count) chapters")
                        }
                    }
                } header: {
                    Text("All parts of the guide").accessibilityAddTraits(.isHeader)
                }
            }
            .navigationTitle("Browse")
            .navigationDestination(for: TVRoute.self) { TVDestination(route: $0) }
        }
    }
}

struct TVChapterList: View {
    let part: Part
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        List {
            ForEach(part.chapters) { chapter in
                NavigationLink(value: TVRoute.chapter(chapter.id, nil)) {
                    Text("\(chapter.id). \(chapter.title). \(progress.isComplete(chapter.id) ? "Complete" : "Not complete").")
                }
            }
        }
        .navigationTitle(part.platform)
    }
}

struct TVSearchTab: View {
    @EnvironmentObject private var library: Library
    @State private var query = ""

    var body: some View {
        NavigationStack {
            List {
                let hits = library.search(query)
                if query.trimmingCharacters(in: .whitespaces).isEmpty {
                    Text("Search the chapters and the index. Every word must match.")
                } else if hits.isEmpty {
                    Text("No matches.")
                } else {
                    ForEach(hits.prefix(50)) { hit in
                        NavigationLink(value: TVRoute.chapter(hit.chapterID, hit.sectionID)) {
                            VStack(alignment: .leading) {
                                Text(hit.title)
                                Text(hit.subtitle).font(.callout)
                            }
                        }
                    }
                }
            }
            .searchable(text: $query, prompt: "Search the guide")
            .navigationTitle("Search")
            .navigationDestination(for: TVRoute.self) { TVDestination(route: $0) }
        }
    }
}

struct TVAboutTab: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    TVBlock(text: "About Access Mastery", isHeading: true)
                    TVBlock(text: "An offline guide to VoiceOver on iPhone, iPad, Mac, Apple Vision Pro, Apple Watch, Apple TV, and HomePod, by Hunter Thompson.")
                    TVBlock(text: "This app is not an Apple manual, and it is not affiliated with, endorsed by, or published by Apple. Apple's user guides remain the authority when a setting or gesture changes.")
                    TVBlock(text: "Privacy: Access Mastery collects no data. Progress and bookmarks stay on this Apple TV. There are no accounts, ads, or tracking.")
                }
                .padding(60)
            }
            .navigationTitle("About")
        }
    }
}

/// A paragraph the Siri Remote can focus, so long chapters scroll one block at a time.
struct TVBlock: View {
    let text: String
    var isHeading = false
    @FocusState private var focused: Bool

    var body: some View {
        Text(text)
            .font(isHeading ? .title2.weight(.bold) : .body)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(focused ? Color.white.opacity(0.18) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(focused ? Color.white : Color.clear, lineWidth: 3)
            )
            .focusable()
            .focused($focused)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(isHeading ? .isHeader : [])
    }
}

struct TVReaderView: View {
    let chapter: Chapter
    var startSectionID: String?
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    TVBlock(text: "\(chapter.id). \(chapter.title)", isHeading: true)
                        .id("top")
                    Button(progress.isComplete(chapter.id) ? "Complete. Mark as not complete" : "Mark chapter complete") {
                        progress.toggleComplete(chapter.id)
                    }
                    .accessibilityIdentifier("markComplete")
                    ForEach(chapter.sections) { section in
                        TVBlock(text: section.heading, isHeading: true)
                            .id(section.id)
                        ForEach(Array(SectionBlocks.parse(section.text).enumerated()), id: \.offset) { item in
                            TVBlock(text: item.element.text)
                        }
                    }
                    TVBlock(text: "End of chapter \(chapter.id)", isHeading: true)
                }
                .padding(.horizontal, 80)
                .padding(.vertical, 40)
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
