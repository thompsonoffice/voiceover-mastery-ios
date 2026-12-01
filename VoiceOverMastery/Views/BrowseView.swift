import SwiftUI

enum Route: Hashable {
    case part(String)
    case chapter(String)
}

struct BrowseView: View {
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        #if os(macOS)
        // A single NavigationStack in the window detail. Nesting another
        // three-column split inside the Mac sidebar is cramped for VoiceOver.
        CompactBrowseView()
        #else
        if sizeClass == .regular {
            RegularBrowseView()
        } else {
            CompactBrowseView()
        }
        #endif
    }
}

struct CompactBrowseView: View {
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        NavigationStack {
            List {
                YourDeviceSection()
                progressSection
                partSection(title: "Devices", parts: library.book.devices)
                partSection(title: "Also in this guide", parts: library.book.parts.filter { !$0.isDevice })
            }
            .modifier(SolidScrollEdges())
            .navigationTitle("Access Mastery")
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .part(let id):
                    if let part = library.book.part(id) {
                        ChapterListView(part: part)
                    } else {
                        MissingView()
                    }
                case .chapter(let id):
                    if let chapter = library.book.chapter(id) {
                        ChapterReaderView(chapter: chapter)
                    } else {
                        MissingView()
                    }
                }
            }
            .navigationDestination(for: LessonRoute.self) { route in
                LessonRouteDestination(route: route)
            }
        }
    }

    @ViewBuilder
    private var progressSection: some View {
        Section {
            SectionHeader("Continue")
            Text(summary)
                .font(.body)
                .accessibilityIdentifier("progressSummary")
            if let chapter = progress.resumeChapter(in: library.book) {
                NavigationLink(value: Route.chapter(chapter.id)) {
                    ResumeLabel(chapter: chapter, sectionTitle: progress.resumeSectionTitle(in: library.book))
                }
                .accessibilityIdentifier("resume")
            }
        }
    }

    private var summary: String {
        let done = progress.completedIDs.count
        let total = library.book.chapters.count
        return "\(done) of \(total) chapters complete."
    }

    private func partSection(title: String, parts: [Part]) -> some View {
        Section {
            SectionHeader(title)
            ForEach(parts) { part in
                NavigationLink(value: Route.part(part.id)) {
                    PartLabel(part: part)
                }
                .accessibilityIdentifier("part-\(part.id)")
            }
        }
    }
}

struct RegularBrowseView: View {
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var progress: ProgressStore
    @State private var partID: String?
    @State private var chapterID: String?
    @State private var lesson: LessonRef?
    @State private var showingPicker = false

    var body: some View {
        NavigationSplitView {
            List(selection: $partID) {
                Section {
                    SectionHeader("Your lesson path")
                    if let id = progress.deviceID, let device = DevicePaths.path(id) {
                        PathRowLabel(device: device)
                            .tag(Self.pathTag(device.id) as String?)
                            .accessibilityIdentifier("yourPath")
                    }
                    Button {
                        showingPicker = true
                    } label: {
                        Text("Choose a different device")
                            .font(.body)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                    .accessibilityHint("Lists iPhone, iPad, Mac, Apple Vision Pro, Apple Watch, Apple TV, and HomePod.")
                    .accessibilityIdentifier("changeDevice")
                }
                Section {
                    SectionHeader("Continue")
                    Text(summary)
                        .font(.body)
                        .accessibilityIdentifier("progressSummary")
                    if let chapter = progress.resumeChapter(in: library.book) {
                        Button {
                            partID = chapter.partID
                            lesson = nil
                            chapterID = chapter.id
                        } label: {
                            ResumeLabel(chapter: chapter, sectionTitle: progress.resumeSectionTitle(in: library.book))
                        }
                        .accessibilityIdentifier("resume")
                    }
                }
                Section {
                    SectionHeader("Devices")
                    ForEach(library.book.devices) { part in
                        PartLabel(part: part)
                            .tag(part.id as String?)
                            .accessibilityIdentifier("part-\(part.id)")
                    }
                }
                Section {
                    SectionHeader("Also in this guide")
                    ForEach(library.book.parts.filter { !$0.isDevice }) { part in
                        PartLabel(part: part)
                            .tag(part.id as String?)
                            .accessibilityIdentifier("part-\(part.id)")
                    }
                }
            }
            .modifier(SolidScrollEdges())
            .navigationTitle("Access Mastery")
        } content: {
            if let partID, let device = Self.device(forTag: partID) {
                LessonPathView(device: device, selection: $lesson)
            } else if let partID, let part = library.book.part(partID) {
                ChapterSelectableList(part: part, selection: $chapterID)
            } else {
                Text("Choose a device or a part of the guide.")
                    .font(.body)
                    .padding()
            }
        } detail: {
            if let lesson, let chapter = library.book.chapter(lesson.chapterID) {
                ChapterReaderView(chapter: chapter, startSectionID: lesson.sectionID)
                    .id(lesson.id)
            } else if let chapterID, let chapter = library.book.chapter(chapterID) {
                ChapterReaderView(chapter: chapter)
            } else {
                Text("Choose a chapter to read it.")
                    .font(.body)
                    .padding()
            }
        }
        .onAppear {
            if partID == nil {
                partID = progress.deviceID.map(Self.pathTag) ?? "iphone"
            }
        }
        .onChange(of: partID) {
            lesson = nil
        }
        .onChange(of: chapterID) {
            if chapterID != nil { lesson = nil }
        }
        .onChange(of: progress.deviceID) {
            if let id = progress.deviceID { partID = Self.pathTag(id) }
        }
        .sheet(isPresented: $showingPicker) {
            NavigationStack {
                DevicePickerView(isGate: false)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Close") { showingPicker = false }
                        }
                    }
            }
        }
    }

    private static func pathTag(_ deviceID: String) -> String { "path:\(deviceID)" }

    private static func device(forTag tag: String) -> DevicePath? {
        guard tag.hasPrefix("path:") else { return nil }
        return DevicePaths.path(String(tag.dropFirst(5)))
    }

    private var summary: String {
        "\(progress.completedIDs.count) of \(library.book.chapters.count) chapters complete."
    }
}

struct ResumeLabel: View {
    let chapter: Chapter
    let sectionTitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Resume \(chapter.id). \(chapter.title)")
                .font(.body.weight(.semibold))
            if let sectionTitle {
                Text(sectionTitle)
                    .font(.subheadline)
                    .supportingStyle()
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(label)
        .accessibilityHint("Opens the chapter you were reading.")
    }

    private var label: String {
        if let sectionTitle {
            return "Resume \(chapter.id). \(chapter.title), \(sectionTitle)"
        }
        return "Resume \(chapter.id). \(chapter.title)"
    }
}

struct ChapterListView: View {
    let part: Part

    var body: some View {
        List {
            Section {
                SectionHeader("\(part.chapters.count) chapters. \(part.title).")
                ForEach(part.chapters) { chapter in
                    NavigationLink(value: Route.chapter(chapter.id)) {
                        ChapterLabel(chapter: chapter, platform: part.platform)
                    }
                    .accessibilityIdentifier("chapter-\(chapter.id)")
                }
            }
        }
        .navigationTitle(part.platform)
    }
}

struct ChapterSelectableList: View {
    let part: Part
    @Binding var selection: String?

    var body: some View {
        List(selection: $selection) {
            ForEach(part.chapters) { chapter in
                ChapterLabel(chapter: chapter, platform: part.platform)
                    .tag(chapter.id as String?)
                    .accessibilityIdentifier("chapter-\(chapter.id)")
            }
        }
        .navigationTitle(part.platform)
    }
}
