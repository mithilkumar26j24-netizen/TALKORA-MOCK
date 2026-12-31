# Talkora (`Source-Code/`)

Talkora is an offline-first Flutter mobile application that helps learners improve their conversation and communication skills through guided lessons, branching roleplay scenarios, quick phrasing drills, and a personal phrasebook.

## Features

- **Home Dashboard:** Daily activity goal ring, streak badge, XP level progress, next recommended lesson, spotlight roleplay, and focus-area mastery chips.
- **Guided Lessons (8 lessons across 5 skill areas):** Everyday small talk, Workplace clarity & feedback, Active Listening, Conflict & Empathy, and Public Speaking — each with multi-step frameworks, "Instead of / Try saying" phrasing shifts, bookmarkable phrases, and an interactive quick check.
- **Interactive Practice:**
  - **6 Branching Roleplay Scenarios** with chat-style turns, coach feedback after every choice, and a **"Write mine"** mode powered by a local rule-based communication analyzer (`FeedbackAnalyzer`) scoring clarity, empathy, confidence, open questions, and filler words offline.
  - **12 Quick Drills** across Reframe It, Filler Buster, Open Questions, and Tone Check.
- **Progress & Phrasebook:** Skill mastery bars, saved and custom phrases with clipboard copy, session history with score breakdown, customizable display name, daily goal selector, System/Light/Dark Material 3 themes, and local progress reset.
- **Offline-First Storage:** Persists all progress locally with `shared_preferences`.

## Run & Test

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter build apk --release
```
