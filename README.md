# NET-Tutos Mobile (Flutter / Dart)

[![Flutter CI](https://github.com/KaitoDeus/NET-Tutos-Mobile/actions/workflows/flutter-ci.yml/badge.svg)](https://github.com/KaitoDeus/NET-Tutos-Mobile/actions/workflows/flutter-ci.yml)
[![Release](https://img.shields.io/github/v/release/KaitoDeus/NET-Tutos-Mobile?color=10B981)](https://github.com/KaitoDeus/NET-Tutos-Mobile/releases/latest)
[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
[![Backend](https://img.shields.io/badge/Backend-NET--Tutos_(.NET_10)-512BD4?logo=dotnet&logoColor=white)](https://github.com/KaitoDeus/NET-Tutos)

Cross-platform **Flutter / Dart** mobile client for **[NET-Tutos](https://github.com/KaitoDeus/NET-Tutos)** — an enterprise .NET 10 & C# 14 distributed learning platform. This repository is split out from the main backend monorepo (preserving its Git history) and linked back into [`NET-Tutos`](https://github.com/KaitoDeus/NET-Tutos) as a Git submodule at `mobile-flutter/`.

> **Backend Companion Repository:** [github.com/KaitoDeus/NET-Tutos](https://github.com/KaitoDeus/NET-Tutos)  
> Android Package ID: `com.nettutos.mobile.flutter` — **sole mobile client** (legacy `.NET MAUI 10` client was retired in Phase 50).

---

## Screenshots

| Home (Light) | 101 Lessons (Light) | Roadmap (Dark) | Voice Lab (Dark) |
| :---: | :---: | :---: | :---: |
| <img src="docs/assets/home-light.png" width="190" alt="Home screen in light mode" /> | <img src="docs/assets/lessons-light.png" width="190" alt="Lessons catalog in light mode" /> | <img src="docs/assets/roadmap-dark.png" width="190" alt="Learning roadmap in dark mode" /> | <img src="docs/assets/voice-dark.png" width="190" alt="Voice interview lab in dark mode" /> |

*(Captured on Android 16 emulator. Later additions—C# Code Playground, Coding Challenges Judge, CheatSheet, Certificates, Study Planner, Timed Exams, Leaderboard/Badges, Coding Arena, Capstone Projects, Activity Feed, and TOTP MFA 2-step login—are included in the app and covered by `42` automated tests.)*

---

## Features

- **4-Tab Developer-Tool UI (`docs/DESIGN.md` tokens)**: `Home`, `Lessons`, `Roadmap`, `Account` with Light & Dark Zinc/Slate palettes, 1px hairline cards, and solid `#512BD4` accents.
- **Bilingual VI / EN (`AppStrings`)**: Live Vietnamese/English switching without restarting across tabs, cards, quizzes, badges, and practice tools.
- **101 Tutorials & Quizzes**: Markdown reader, offline atomic caching (`OfflineTutorialStore`), server-graded quizzes with idempotent `+10 XP` sync.
- **Atus AI Tutor & Voice Training**: Real-time SSE streaming chat with conversation history sync, `vi-VN`/`en-US` STT, and Neural TTS playback.
- **Offline Leitner Flashcards**: 5-box spaced-repetition scheduler with atomic outbox batch sync.
- **Interactive Practice Suite**:
  - **C# Code Playground** (`/code-playground`): Roslyn execution via `POST /Playground/Execute`, offline draft persistence, and inline guest-friendly **Ask Atus** error explanation & Big-O review.
  - **Coding Challenges Online Judge** (`/challenges`): 14 challenges (56 test cases, hidden tests redacted on server), offline list cache, live XP sync.
  - **1v1 Coding Arena** (`/arena`), **Capstone Projects** (`/projects`), **Activity Feed** (`/activity`), **SQL Sandbox** (`/sql-sandbox`), **CheatSheet** (`/cheatsheet`), **Certificates** (`/certificates`), **Study Planner** (`/planner`), **Timed Exams** (`/exams`), and **Leaderboard + 10 Badges** (`/leaderboard`, `/account`).
- **TOTP MFA Two-Step Sign-In**: Supports authenticator 6-digit codes and single-use recovery codes via `/api/mobile/auth/verify-2fa`.
- **Daily Streak Reminders**: Local notifications via `flutter_local_notifications`.

---

## Getting Started

1. Start the companion **[NET-Tutos](https://github.com/KaitoDeus/NET-Tutos)** backend (`localhost:5000` / Gateway or `localhost:5001` / Web BFF).
   - Android emulators connect via `http://10.0.2.2:5000/api/mobile` (configurable in **Settings**).
2. Run locally:
   ```powershell
   flutter pub get
   flutter analyze
   flutter test -j 1
   flutter run
   ```
3. Build Android debug APK locally:
   ```powershell
   flutter build apk --debug --target-platform android-x64
   ```
4. **Download Release APK:**
   - **Permanent Releases:** Grab `net-tutos-mobile-v1.0.1.apk` from [GitHub Releases (`v1.0.1`)](https://github.com/KaitoDeus/NET-Tutos-Mobile/releases/tag/v1.0.1) (auto-published on `v*.*.*` tags via `.github/workflows/release.yml`).
   - **Per-commit CI Artifact:** Every [Flutter Mobile CI](https://github.com/KaitoDeus/NET-Tutos-Mobile/actions/workflows/flutter-ci.yml) run also uploads `net-tutos-mobile-release-apk` (`app-release.apk`, retained for 14 days). *(Portfolio/local showcase build — signed with debug keys.)*

## License

MIT — see the companion repository [KaitoDeus/NET-Tutos](https://github.com/KaitoDeus/NET-Tutos/blob/main/LICENSE).
