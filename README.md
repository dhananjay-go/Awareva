# Awareva

## 1. Application Name
**Awareva** — *Know your rights. Learn Safety.*

## 2. Application ID
`com.example.rainwater_calculator` *(from `android/app/build.gradle.kts`)*

## 3. Application Features
- **Local Sample Authentication**: Welcome screen and login screen with email/password validation, password visibility toggle, and local session persistence via `shared_preferences` (no external backend required).
- **Legal Topics Library**: 6 curated topics — *Workplace Safety*, *Online Rights*, *Consumer Protection*, *Traffic Rules*, *Harassment & Reporting*, and *Right to Information* — each with a summary, explanation, examples, key points, and law references.
- **Topic Discovery & Filtering**: Real-time search bar, category chips, `Bookmarked` filter chip, summary count chips, and grouped sections (`Continue Learning`, `Not Started`, `Completed`) with hidden empty sections.
- **Bookmarks & Progress Tracking**: Star toggle across list and detail views, status badges (`Not Started`, `In Progress`, `Completed`), and persistent best quiz scores stored as JSON in `shared_preferences`.
- **Interactive Quizzes**: One-question-at-a-time MCQ quizzes with `"Question X of Y"` progress bar, immediate green/red answer feedback, explanations, scoring, and a results screen with retry.
- **Quick Reference**: Compact key points and law references view for rapid review.
- **Theme & Polish**: Navy/cream/gold Material 3 theme with status colors, pull-to-refresh, `AnimatedSwitcher` transitions, empty states, portrait orientation lock, and no debug banner.
- **Reliability & Tests**: Double-tap submission guard, text overflow protection, resilient `try/catch` local storage handling, and unit tests for `ProgressUtils`.

## 4. End Users
- **Students and Young Adults** learning everyday legal rights and personal safety essentials.
- **Employees and Workers** looking for clear guidance on workplace safety, harassment reporting, and compensation rights.
- **Everyday Citizens and Consumers** who want quick access to consumer protection, traffic rules, online privacy rights, and Right to Information (RTI) procedures.

## 5. Technical Flow
```text
main()
  └─ Locks portrait orientation & launches AwarevaApp
       └─ AppState (ChangeNotifier) initializes LocalStorageService (shared_preferences JSON)
            └─ WelcomeScreen
                 ├─ Login -> LoginScreen (local validation) -> TopicListScreen
                 └─ Explore -> TopicListScreen
                      ├─ Search / Category & Bookmark Filters / Summary Chips
                      ├─ Bookmark Toggle & Logout -> WelcomeScreen
                      └─ Select Topic -> TopicDetailScreen
                           ├─ Bookmark Toggle & Progress StatusBadge
                           └─ Test Knowledge -> QuizScreen
                                ├─ Question X of Y + Green/Red Feedback + Explanation
                                ├─ Saves Best Score & Progress via AppState -> LocalStorageService
                                └─ Results Screen -> Retry Quiz / Back to Topic
```
