# Architecture Overview

- `lib/models/`: Immutable data models (`Topic`, `QuizQuestion`, `UserProfile`).
- `lib/data/`: Static sample legal topics and MCQ quiz questions.
- `lib/services/`: `AuthService` (local sample login) and `LocalStorageService` (`shared_preferences` JSON persistence).
- `lib/providers/`: `AppState` (`ChangeNotifier`) managing bookmarks, scores, and session.
- `lib/theme/`: Navy/cream/gold Material 3 theme, status colors, and spacing constants.
- `lib/widgets/`: Shared UI components (`AppTextInput`, `AppButton`, `StatusBadge`).
- `lib/screens/`: Welcome, Login, TopicList, TopicDetail, Quiz, and QuickReference screens.
