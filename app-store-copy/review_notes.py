"""App Review notes for Access Mastery 1.1 (iOS with Watch, Mac) and 1.0 (Apple TV, Apple Vision Pro)."""

COMMON_TOP = ("Access Mastery is a paid ($3.99), fully offline guide to Apple's built-in VoiceOver screen reader, for blind "
              "and low-vision users and for sighted people learning VoiceOver (family, teachers, support staff). It contains "
              "56 chapters covering iPhone, iPad, Mac, Apple Watch, Apple TV, Apple Vision Pro, and HomePod, all bundled in "
              "the app as text. One universal purchase (bundle ID com.thompsonoffice.voiceovermastery) covers the iPhone and "
              "iPad app with its embedded Apple Watch app, the Mac app, the Apple TV app, and the Apple Vision Pro app.")

COMMON_MID = """Sign-in: none. There are no accounts, no demo account, no in-app purchases, no ads, and no links to buy anything.

External services: none. The app makes no network requests of its own and includes no third-party SDKs, analytics, or servers. Some chapters cite Apple documentation as sources; opening one of those links leaves the app.

Regions: the app works the same way in every country and region. All content is in English.

Regulated areas: none. This is an educational how-to guide about using an accessibility feature. It does not give medical advice.

Name: the app name avoids using the Apple trademark "VoiceOver" as a product name. VoiceOver is mentioned only to describe what the guide teaches, and the app states it is not affiliated with or endorsed by Apple.

HomePod: HomePod has no third-party apps. The guide only teaches VoiceOver on HomePod (chapters 8.1 and 8.2, from Apple's HomePod user guide); there is no HomePod app."""

COMMON_END = """Privacy: Data Not Collected. Audience choice, chosen device, reading progress, bookmarks, and display settings are stored only on the device.

Export compliance: standard platform encryption only (ITSAppUsesNonExemptEncryption is NO)."""

PATH_IOS = """New in 1.1: a Choose Your Device screen with a seven-step VoiceOver lesson path for each device, the HomePod part (2 chapters), and an embedded Apple Watch app.

Suggested path for review (iPhone or iPad):
1. On first launch, choose "I use VoiceOver" (or "I'm sighted and learning VoiceOver" to see a short orientation first).
2. Choose your device: pick a device, for example HomePod, and open its lesson path. Each step opens a chapter or section. Change the device later from Browse.
3. Browse tab: open iPhone (iOS), then chapter 1.1. Try Mark complete and Bookmark.
4. Search tab: type Screen Curtain and open a result.
5. Reference and Practice tabs: quick references, and a real button, slider, and list for trying gestures.
6. More tab: Bookmarks, Settings (text size and contrast), About (not-affiliated note), and Privacy Policy.

Apple Watch app (embedded in this build, watchOS 10 or later): the lesson paths for every device, every chapter split into short readable sections, and Mark complete.

VoiceOver: section titles have the heading trait, every control has a text label, and the project's UI tests run accessibility audits, including on the device picker.

iPhone and iPad app, iOS/iPadOS 17 or later."""

PATH_MAC = """New in 1.1: a Choose Your Device screen with a seven-step VoiceOver lesson path for each device, and the HomePod part (2 chapters).

Suggested path for review:
1. On first launch, choose "I use VoiceOver" (or "I'm sighted and learning VoiceOver" for a short orientation on Command-F5, the VO modifier, and the screen curtain).
2. Choose your device: pick Mac, or any other device, and open its lesson path. Change the device later from Browse.
3. Browse: open Mac, then chapter 3.1. Try Mark complete and Bookmark.
4. Search: type Screen Curtain and open a result. Command-F also opens Search.
5. Reference, Practice, and More: quick references; a real button, slider, and list to use with VoiceOver; Settings, About, and Privacy Policy.

Mac app, macOS 14 or later, App Sandbox enabled."""

PATH_TV = """This is the first Apple TV version (tvOS 17 or later), part of the same universal purchase as the iPhone, iPad, and Mac app.

Suggested path for review with the Siri Remote:
1. Lessons tab: Apple TV is chosen by default; open its lesson path, then choose a step, then a lesson; chapters are split into paragraphs that the remote can move through one at a time.
2. Lessons tab: choose a different device, for example HomePod, to see its path.
3. Browse tab: every part of the guide; open a chapter and use Mark complete.
4. Search tab: type Rotor and open a result.
5. About tab: what the app is, the not-affiliated note, and the privacy statement.

VoiceOver: every row and paragraph is a focusable element with a text label, and section titles have the heading trait."""

PATH_VISION = """This is the first Apple Vision Pro version (visionOS 1 or later), part of the same universal purchase as the iPhone, iPad, and Mac app. It shares the iPad interface in a window.

Suggested path for review:
1. On first launch, choose "I use VoiceOver" (or "I'm sighted and learning VoiceOver"; the orientation points to chapters 6.1 and 6.2 on Apple Vision Pro).
2. Choose your device: pick Apple Vision Pro and open its lesson path.
3. Browse: open Apple Vision Pro (visionOS), then chapter 6.1. Try Mark complete and Bookmark.
4. Search: type Rotor and open a result.
5. Reference, Practice, and More: quick references; a real button, slider, and list; Settings, About, and Privacy Policy.

VoiceOver: section titles have the heading trait and every control has a text label."""


def notes(platform):
    path = {"IOS": PATH_IOS, "MAC_OS": PATH_MAC, "TV_OS": PATH_TV, "VISION_OS": PATH_VISION}[platform]
    return "\n\n".join([COMMON_TOP, COMMON_MID, path, COMMON_END])
