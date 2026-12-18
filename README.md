# Awareva

Awareva is a Flutter legal-awareness app that helps users understand everyday legal rights through short, practical topics, quizzes, and quick reference cards.

## Features

- **Welcome screen** introducing Awareva with a single entry point into the topic library.
- **Topic library** with six legal-awareness topics: Workplace Safety, Online Rights, Consumer Protection, Traffic Rules, Harassment & Reporting, and Right to Information.
- **Search and category filtering** across topic titles, summaries, and categories.
- **Progress summary** showing Total, Bookmarked, In Progress, and Completed counts, plus "X of Y topics completed".
- **Status filters** for All, Bookmarked, In Progress, and Completed, combined with search and category chips.
- **Bookmarks** managed centrally in `AppState` so star state stays in sync between the topic list and topic detail screens.
- **Topic detail screen** with an overview, examples, key points, and law references.
- **Quick Reference screen** for fast lookup of key points and law references.
- **Multiple-choice quizzes** with instant answer feedback, explanations, retry support, and best-score tracking. A topic is marked Completed at 70% or higher.
- **Friendly empty states** with contextual guidance for search, bookmark, progress, and category filters.
- **Pull-to-refresh** on the topic list to reload persisted data.
- **Persistence** of bookmarks and quiz best scores using `shared_preferences`, with serialized writes and safe handling of missing or corrupt data.
- **Theme system** (`AppColors`, `AppSpacing`, `AppRadius`, `AppTextStyles`) providing a consistent navy, gold, and cream visual style.

## Project Structure

```text
lib/
  main.dart                  App entry point, AppState loading, AppStateScope
  theme/app_theme.dart       Colors, spacing, radius, typography, and theme
  models/                    Topic and QuizQuestion models
  data/                      Sample topics and quiz questions
  state/app_state.dart       ChangeNotifier for bookmarks, best scores, current topic
  utils/storage.dart         SharedPreferences persistence helpers
  utils/progress.dart        Score, question count, and topic status helpers
  screens/                   Welcome, topic list, topic detail, quiz, reference
test/
  widget_test.dart           End-to-end widget flow tests
  storage_test.dart          Persistence and corruption handling tests
  progress_test.dart         Progress utility tests with mock quiz data
```

## Requirements

- Flutter SDK compatible with the project's Dart SDK constraint (`^3.14.3`)
- A configured Flutter device or emulator (or a desktop/web target)

## How to Run

```bash
flutter pub get
flutter run
```

To verify code quality and tests:

```bash
flutter analyze
flutter test
```

## Notes

- Sample quiz questions are available for the first four topics; the remaining topics show "Quiz coming soon" until questions are added.
- Bookmarks and quiz best scores are stored locally on the device under the keys `awareva_bookmarks` and `awareva_scores`.
