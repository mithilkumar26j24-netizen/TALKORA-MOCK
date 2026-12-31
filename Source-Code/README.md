# Talkora (`Source-Code/`)

Talkora is an offline-first Flutter mobile application that helps learners build confident, natural communication skills through structured lessons, example conversations, interactive practice, an offline AI conversation partner, daily/weekly challenges, and full progress tracking.

## Features

- **Onboarding & Profile:** Welcome screen, local email/password/Google/guest authentication, personalized profile setup (level, interests, communication goals), System/Light/Dark Material 3 themes, and customizable daily activity goals.
- **Home Dashboard:** Greeting, notification bell with live unread badge, streak counter, quick global search bar, daily learning goal ring, **Daily conversation** topic (rotating every day across 21 prompts), **Speaking challenges** preview, continue-lesson hero card with **AI partner** shortcut, learning progress overview, recommended topics, and a 6-category grid.
- **6 Conversation Categories:** *Daily Life*, *Education*, *Workplace*, *Interviews*, *Social Situations*, and *Public Speaking* — each with a dedicated `CategoryDetailScreen` hub combining lessons, roleplays, drills, and daily prompts.
- **Structured Learn Section (24 Lessons · 3 Tracks · 3 Levels):**
  - **Tracks:** *Communication Skills* (8), *Conversation Techniques* (9), and *Speaking Confidently* (7).
  - **Levels:** *Beginner essentials* (greetings, self-introduction, asking questions, everyday conversation), *Intermediate builders* (opinions, maintaining flow, storytelling, topic range), and *Advanced mastery* (professional communication, presentations, debates, group discussions).
  - **Example Conversations:** Every single one of the 24 lessons includes a realistic two-person sample conversation (96 lines with toggleable coaching notes and 72 bookmarkable useful phrases).
- **Interactive Practice:**
  - **AI Conversation Partner** (`AiPartnerEngine`): Offline smart partner supporting 6 curated topics + custom topics, 3 partner styles, per-turn Clarity/Empathy/Confidence scores, filler word detection, and *"Try saying instead"* rewrites.
  - **11 Real-Life Roleplay Scenarios** across everyday life, education/teachers, interviews, workplace/colleagues, social empathy, and public speaking.
  - **6 Guided Q&A Practices** with step-by-step hints, sentence starters, and sample responses.
  - **8 Open-Ended Q&A Feedback Activities** + **14 Quick Choice Drills**.
- **Speaking Challenges:** 7 rotating daily challenges and 4 multi-step weekly challenges with countdowns, tips, XP rewards, and streak tracking.
- **Progress Dashboard, Learning History & Achievements:**
  - Completed lessons, completed activities, practice sessions, activity breakdown, skill mastery across all 6 categories, and saved phrasebook.
  - **Learning History & Notes:** Automatic chronological log of lessons, practices, activities, and challenges + searchable, pinnable personal conversation notes.
  - **14 Tiered Achievement Badges** (Bronze / Silver / Gold) across *Lessons*, *Streaks*, *Challenges*, and *Practice*.
- **Notifications & Reminders:** Live in-app reminders for daily practice, unfinished lessons, new conversation topics, and daily challenges, with persistent toggles and preferred reminder time.
- **Unified Search:** Instant multi-word, category-filterable search across all lessons, daily conversation topics, and roleplay scenarios.
- **Offline-First Persistence:** All user progress, notes, challenges, reminders, and history persist locally with `shared_preferences`.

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
