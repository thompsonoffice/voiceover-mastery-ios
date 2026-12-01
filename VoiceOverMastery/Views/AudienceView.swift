import SwiftUI

struct AudienceView: View {
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Access Mastery")
                        .font(.largeTitle.weight(.bold))
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityHeading(.h1)
                    Text("An offline guide to VoiceOver on iPhone, iPad, Mac, Apple Vision Pro, Apple Watch, Apple TV, and HomePod. Choose the introduction that fits you. You can change this later in More.")
                        .font(.body)
                    VStack(alignment: .leading, spacing: 12) {
                        Button("I use VoiceOver") {
                            progress.choose(.voiceOver)
                        }
                        .buttonStyle(.borderedProminent)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .accessibilityIdentifier("audienceVoiceOver")
                        .accessibilityHint("Opens the guide. Skips the sighted orientation.")

                        Button("I'm sighted and learning VoiceOver") {
                            progress.choose(.sighted)
                        }
                        .buttonStyle(.bordered)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .accessibilityIdentifier("audienceSighted")
                        .accessibilityHint("Shows a short orientation about turning VoiceOver on and off, then opens the guide.")
                    }
                }
                .readableWidth()
                .padding()
            }
            .navigationTitle("Welcome")
            .inlineNavigationBar()
        }
    }
}

struct OrientationView: View {
    var isGate: Bool
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        if isGate {
            NavigationStack { orientationContent }
        } else {
            orientationContent
        }
    }

    private var orientationContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Orientation for sighted learners")
                    .font(.largeTitle.weight(.bold))
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityHeading(.h1)
                    .accessibilityIdentifier("orientationTitle")
                CopySections(sections: OrientationCopy.currentSections)
                if isGate {
                    Button("Continue to the guide") {
                        progress.completeOrientation()
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .accessibilityIdentifier("orientationContinue")
                    .accessibilityHint("Opens the guide. You can read this orientation again from More.")
                }
            }
            .readableWidth()
            .padding()
        }
        .clipped()
        .navigationTitle("Orientation")
        .inlineNavigationBar()
    }
}
