# Application name

Awareva (Legal Awareness App)

# Application ID

`com.example.awareva_app`

This is the actual `applicationId` configured in `android/app/build.gradle.kts`.

# Application features

- **6 legal topics** covering workplace safety, online rights, consumer protection, traffic rules, right to information, and harassment reporting.
- **Search** across topic titles, summaries, and categories.
- **Category filter** chips, combined with status filters.
- **Topic detail** view with explanation, examples, key points, and law references.
- **Quiz** for each topic with instant answer feedback, explanations, score, percentage, and best score.
- **Quick Reference** screen with compact key points and law references.
- **Bookmarks** with a star toggle that stays in sync between the topic list and topic detail.
- **Progress badges** for `No Quiz`, `Not Started`, `In Progress`, and `Completed`.
- **Grouped sections** for `Continue Learning`, `Not Started`, and `Completed`.
- **Summary counts** for total, bookmarked, in-progress, and completed topics, with a completion progress bar.
- **Local persistence** of bookmarks and best scores via `shared_preferences`.
- **Localhost APK download button** for downloading the Android APK from the local host.

# End Users

- Students
- Young adults
- Citizens seeking accessible legal and safety awareness

# Technical Flow

```text
Flutter UI
  -> AppState (ChangeNotifier)
  -> sample data (topics / quizzes)
  -> shared_preferences persistence
  -> navigation (Welcome -> TopicList -> TopicDetail -> Quiz / Reference)
```

1. **Flutter UI** renders the screens using the shared Material theme.
2. **AppState (`ChangeNotifier`)** holds bookmarks and best scores, notifies listeners on change, and loads saved data before the UI is shown.
3. **Sample data** provides the built-in topics and quiz questions.
4. **`shared_preferences` persistence** stores bookmarks and best scores locally and restores them on startup.
5. **Navigation** moves through `Welcome -> TopicList -> TopicDetail -> Quiz / Reference`, with bookmarks and progress reflected everywhere through the shared `AppState`.
