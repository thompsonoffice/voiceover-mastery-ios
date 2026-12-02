"""App Store copy for Access Mastery 1.1 (iPhone/iPad/Watch, Mac) and 1.0 (Apple TV, Apple Vision Pro).
Every claim matches the app: 56 chapters (CONTENTS.txt), the Choose Your Device picker and
seven-step lesson paths (LessonPath.swift), and the per-platform views."""

INTRO = ("Access Mastery is an offline guide to VoiceOver, the screen reader built into Apple devices. "
         "It takes you from turning VoiceOver on for the first time to working like a power user, on iPhone, "
         "iPad, Mac, Apple Watch, Apple TV, Apple Vision Pro, and HomePod. It is written for blind and low-vision "
         "people, and for sighted people learning VoiceOver to teach or support someone.")

INSIDE = """WHAT'S INSIDE
56 chapters, about 50,000 words, all built into the app:
- About This Guide: 2 chapters on how to use the book and how VoiceOver fits together
- iPhone: 25 chapters, from first steps and core gestures through the rotor, typing, braille screen input, text editing, speech and verbosity, Safari, Mail, Maps, Camera, Live Recognition, Bluetooth keyboards, braille displays, and troubleshooting
- iPad: 5 chapters on what is the same, iPad gestures, external keyboards, multitasking, and troubleshooting
- Mac: 9 chapters on getting started, the VO keys, navigating, the rotor, VoiceOver Utility, trackpad gestures, essential keyboard commands, the web, and troubleshooting
- Apple Watch: 4 chapters
- Apple TV: 3 chapters
- Apple Vision Pro: 3 chapters
- HomePod: 2 chapters on VoiceOver settings and the touch controls, from Apple's HomePod guide
- Apps, Practice, and Sources: helpful accessible apps, a practice plan, and accuracy notes"""

PATHS = ("CHOOSE YOUR DEVICE\n"
         "Pick iPhone, iPad, Mac, Apple Vision Pro, Apple Watch, Apple TV, or HomePod, and follow a lesson path "
         "in the same seven steps: the basics; gestures, keys, or controls; navigation; the rotor or its "
         "equivalent; typing and input; settings; and troubleshooting. Each step opens the chapters or sections "
         "that teach it. Where Apple's guides do not cover a step for a device, the path says so instead of "
         "guessing. HomePod has no apps, so its path is lessons only.")

LAYOUT = ("Every chapter follows the same layout: Overview, What you'll learn, numbered steps with one action each, "
          "a practice exercise, a quick reference summary, and sources. Gestures and key commands are written in "
          "words, such as \"two-finger double tap,\" so they read cleanly with speech or braille.")

PRIVATE = ("PRIVATE AND OFFLINE\nNo account, no sign-in, no ads, no tracking, and no in-app purchases. "
           "The app collects no data. Your progress stays on your device.")

HONEST = ("HONEST NOTES\nThis guide is not an Apple manual and is not affiliated with or endorsed by Apple. "
          "It was written in November 2026, with the HomePod part added in December 2026, with AI assistance from "
          "Apple's own user guides and support articles, and each chapter lists its sources. It targets iOS 26, "
          "iPadOS 26, and Apple's current guides for the other devices. Apple can change gestures and settings in "
          "later updates; a chapter on accuracy explains where the book is less certain, and your device and "
          "Apple's current guide always win. VoiceOver, iPhone, iPad, Mac, Apple Watch, Apple TV, Apple Vision Pro, "
          "and HomePod are trademarks of Apple Inc.")

ONE_PURCHASE = ("One purchase includes the iPhone and iPad app with its Apple Watch app, the Mac app, the Apple TV "
                "app, and the Apple Vision Pro app.")

IOS_FEATURES = """FEATURES
- Choose Your Device: a lesson path for each device, and you can change devices at any time
- Two ways to start: "I use VoiceOver," or "I'm sighted and learning VoiceOver," which adds a short orientation on turning VoiceOver on and off safely
- Browse by device, with chapter pages that use real headings for the VoiceOver headings rotor
- Full-text search across every chapter, with the number of results spoken
- Quick Reference: each device's quick reference summaries in one place
- Practice: a real button, slider, and list to try gestures on
- Bookmarks, reading progress, mark-as-complete, and Resume where you left off
- Text size up to the largest accessibility sizes, a stronger contrast option, and support for Reduce Motion, Dark Mode, and iPad multitasking
- An Apple Watch app with the lesson paths and every chapter, to read on your wrist"""

MAC_FEATURES = """FEATURES
- Choose Your Device: a lesson path for each device, and you can change devices at any time
- Two ways to start: "I use VoiceOver," or "I'm sighted and learning VoiceOver," which adds a short Mac orientation from the Mac chapters
- Browse by device, with chapter pages that use real headings for the VoiceOver headings rotor
- A sidebar with Browse, Search, Reference, Practice, and More, plus Command-1 through Command-5 and Command-F for Search
- Full-text search across every chapter
- Quick Reference: each device's quick reference summaries in one place
- Practice: a real button, slider, and list to try with VoiceOver
- Bookmarks, reading progress, mark-as-complete, and Resume where you left off
- Text size up to the largest accessibility sizes, a stronger contrast option, and support for Reduce Motion and Dark Mode"""

TV_FEATURES = """FEATURES ON APPLE TV
- Lessons: choose your device and follow its seven-step lesson path
- Browse: every part of the guide, with each chapter marked complete or not complete
- Search: find words across the chapters and the index
- Chapters split into paragraphs the Siri Remote can move through one at a time, so long chapters read cleanly with VoiceOver
- Mark a chapter complete; your progress stays on this Apple TV"""

VISION_FEATURES = """FEATURES ON APPLE VISION PRO
- Choose Your Device: a lesson path for each device, and you can change devices at any time
- Browse by device, with chapter pages that use real headings for the VoiceOver headings rotor
- Full-text search across every chapter
- Quick Reference: each device's quick reference summaries in one place
- Practice: a real button, slider, and list to try VoiceOver on Apple Vision Pro, with chapters 6.1 and 6.2 explaining Apple's steps
- Bookmarks, reading progress, mark-as-complete, and Resume where you left off
- Text size up to the largest accessibility sizes and a stronger contrast option"""


def description(platform):
    if platform == "IOS":
        body = [INTRO, ONE_PURCHASE, PATHS, INSIDE, LAYOUT, IOS_FEATURES, PRIVATE, HONEST]
    elif platform == "MAC_OS":
        body = [INTRO, "This is the Mac app, with nine chapters on VoiceOver on Mac. " + ONE_PURCHASE,
                PATHS, INSIDE, LAYOUT, MAC_FEATURES,
                PRIVATE + " The Mac App Store build runs in the App Sandbox.", HONEST]
    elif platform == "TV_OS":
        body = [INTRO, "This is the Apple TV app, with the full guide, including three chapters on VoiceOver on Apple TV and the Siri Remote. " + ONE_PURCHASE,
                PATHS, INSIDE, LAYOUT, TV_FEATURES, PRIVATE, HONEST]
    else:
        body = [INTRO, "This is the Apple Vision Pro app, with the full guide, including three chapters on VoiceOver on Apple Vision Pro. " + ONE_PURCHASE,
                PATHS, INSIDE, LAYOUT, VISION_FEATURES, PRIVATE, HONEST]
    return "\n\n".join(body)


PROMO = ("56 chapters on VoiceOver for iPhone, iPad, Mac, Apple Watch, Apple TV, Vision Pro, and HomePod, "
         "with a lesson path for each device. Offline, no account, no ads.")

WHATS_NEW_IOS = """New in 1.1:
- Choose Your Device: pick iPhone, iPad, Mac, Apple Vision Pro, Apple Watch, Apple TV, or HomePod and follow a structured VoiceOver lesson path in seven steps, from the basics to troubleshooting. Every step links to chapters based on Apple's official guides, and steps Apple doesn't cover yet are marked.
- New HomePod part: 2 chapters on VoiceOver settings and the touch controls, from Apple's HomePod guide. The guide now has 56 chapters.
- New Apple Watch app: the lesson paths and every chapter on your wrist.
- Native Apple TV and Apple Vision Pro apps, included with your purchase."""

WHATS_NEW_MAC = """New in 1.1:
- Choose Your Device: pick iPhone, iPad, Mac, Apple Vision Pro, Apple Watch, Apple TV, or HomePod and follow a structured VoiceOver lesson path in seven steps, from the basics to troubleshooting. Every step links to chapters based on Apple's official guides, and steps Apple doesn't cover yet are marked.
- New HomePod part: 2 chapters on VoiceOver settings and the touch controls, from Apple's HomePod guide. The guide now has 56 chapters.
- Access Mastery is now also on Apple TV and Apple Vision Pro, and the iPhone app includes an Apple Watch app, all with one purchase."""
