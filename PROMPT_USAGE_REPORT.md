# Prompt Usage Report

## Overview

This report tracks the prompts used to build and refine the Awareva Flutter application and records which tool handled each stage.

- **Prompts 1–18:** Completed using Antigravity.
- **Antigravity quota status:** Quota reached at **Prompt 18**.
- **Prompts 19–24:** Completed using **OpenCode**.

## Completed Prompts

### Antigravity (Prompts 1–18)

| Prompt | Status | Notes |
| --- | --- | --- |
| 1–18 | Completed | Initial project setup, Flutter app scaffold, theme, models, sample data, state management, persistence utilities, and core screens (Welcome, Topic List, Topic Detail, Quiz, Reference). Antigravity quota reached at Prompt 18. |

### OpenCode (Prompts 19–24)

| Prompt | Status | Summary |
| --- | --- | --- |
| 19 | Completed | Reviewed `lib/` files and ran `flutter analyze` for a baseline summary of the existing project. |
| 20 | Completed | Added dynamic summary row (Total, Bookmarked, In Progress, Completed counts and "X of Y topics completed") plus All / Bookmarked / In Progress / Completed filter chips. |
| 21 | Completed | Added friendly empty states, pull-to-refresh, smooth bookmark/status/count transitions, and consistent theme spacing/fonts. |
| 22 | Completed | Performed code review and fixed top issues: quiz double-tap guards, stale quiz state hardening, serialized/safe SharedPreferences persistence, and long-title overflow handling. |
| 23 | Completed | Created/expanded `test/progress_test.dart` with mock quiz data and a fake `AppState` covering `getQuizPercentage`, `formatScore`, `countTopicQuestions`, and `getTopicStatus`. |
| 24 | Completed | Ensured `lib/main.dart` initializes `AppState`, loads saved bookmarks and scores before showing the UI, provides `AppState` through `AppStateScope`, and supports the full app flow. |

## Verification

- `flutter analyze`: no issues found.
- `flutter test`: all 22 tests passed.
